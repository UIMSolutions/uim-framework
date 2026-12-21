// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.graphql.parser;

import uim.graphql.ast;
import uim.graphql.lexer : Lexer, Token, TokenKind;
import uim.graphql.selection : validateOperationNames;

/// Parse a bounded subset of GraphQL executable documents. No schema, resolver,
/// authorization or transport is invoked. Directives, fragments, subscriptions,
/// block strings and SDL are deliberately not accepted in this first stage.
DocumentNode parseGraphQL(string source, GraphQLParseLimits limits = GraphQLParseLimits.init) {
    auto parser = new Parser(source, limits);
    return parser.document();
}

private final class Parser {
    Lexer lexer;
    Token current;
    size_t maxDepth, remainingNodes;
    size_t[string] usedVariables;
    bool[string] declaredVariables;

    this(string source, GraphQLParseLimits limits) {
        lexer = Lexer(source, limits);
        current = lexer.next();
        maxDepth = limits.maxDepth;
        remainingNodes = limits.maxNodes;
    }

    private void fail(string message) const {
        throw new GraphQLParseException(message, current.offset);
    }

    private void countNode() {
        if (remainingNodes == 0) fail("GraphQL AST node limit");
        --remainingNodes;
    }

    private void checkDepth(size_t depth) const {
        if (depth == 0) fail("GraphQL nesting limit");
    }

    private bool accept(TokenKind kind) {
        if (current.kind != kind) return false;
        current = lexer.next();
        return true;
    }

    private Token expect(TokenKind kind) {
        auto token = current;
        if (!accept(kind)) fail("Unexpected GraphQL token");
        return token;
    }

    private string name() { return expect(TokenKind.name).text; }

    DocumentNode document() {
        DocumentNode doc;
        while (current.kind != TokenKind.eof)
            doc.operations ~= operation();
        validateOperationNames(doc);
        return doc;
    }

    private OperationNode operation() {
        countNode();
        OperationNode op;
        op.offset = current.offset;
        usedVariables = null;
        declaredVariables = null;
        if (current.kind != TokenKind.lbrace) {
            auto keyword = name();
            switch (keyword) {
                case "query": op.kind = OperationKind.query; break;
                case "mutation": op.kind = OperationKind.mutation; break;
                default: fail("Unsupported GraphQL operation"); break;
            }
            if (current.kind == TokenKind.name) op.name = name();
            if (accept(TokenKind.lparen)) {
                if (current.kind == TokenKind.rparen) fail("Empty variable definitions");
                do {
                    auto definition = variableDefinition(maxDepth);
                    if (definition.name in declaredVariables) fail("Duplicate variable definition");
                    declaredVariables[definition.name] = true;
                    op.variables ~= definition;
                } while (!accept(TokenKind.rparen));
            }
        }
        op.selections = selectionSet(maxDepth);
        foreach (varName, offset; usedVariables) {
            if (varName !in declaredVariables)
                throw new GraphQLParseException("Undefined variable reference", offset);
        }
        // Unused-variable and schema-dependent validation are deferred.
        return op;
    }

    private VariableDefinition variableDefinition(size_t depth) {
        checkDepth(depth);
        countNode();
        VariableDefinition definition;
        expect(TokenKind.dollar);
        definition.name = name();
        expect(TokenKind.colon);
        definition.type = typeReference(depth);
        definition.hasDefault = accept(TokenKind.equals);
        if (definition.hasDefault)
            definition.defaultValue = value(depth, false);
        return definition;
    }

    private TypeReference typeReference(size_t depth) {
        checkDepth(depth);
        countNode();
        TypeReference typeRef;
        if (accept(TokenKind.lbracket)) {
            typeRef = typeReference(depth - 1);
            expect(TokenKind.rbracket);
            typeRef.listNonNull ~= accept(TokenKind.bang);
        } else {
            typeRef.name = name();
            typeRef.namedNonNull = accept(TokenKind.bang);
        }
        return typeRef;
    }

    private FieldNode[] selectionSet(size_t depth) {
        checkDepth(depth);
        expect(TokenKind.lbrace);
        if (current.kind == TokenKind.rbrace) fail("Empty selection set");
        FieldNode[] selections;
        bool[string] responseKeys;
        do {
            auto field = fieldNode(depth);
            auto key = field.responseKey();
            // The complete GraphQL merge-fields algorithm needs schema and
            // fragment validation; this subset rejects duplicate response keys.
            if (key in responseKeys) fail("Duplicate response key not supported");
            responseKeys[key] = true;
            selections ~= field;
        } while (!accept(TokenKind.rbrace));
        return selections;
    }

    private FieldNode fieldNode(size_t depth) {
        checkDepth(depth);
        countNode();
        FieldNode field;
        field.offset = current.offset;
        field.name = name();
        if (accept(TokenKind.colon)) {
            field.aliasName = field.name;
            field.name = name();
        }
        if (accept(TokenKind.lparen)) {
            if (current.kind == TokenKind.rparen) fail("Empty arguments");
            bool[string] argumentNames;
            do {
                countNode();
                auto argumentName = name();
                if (argumentName in argumentNames) fail("Duplicate argument name");
                argumentNames[argumentName] = true;
                expect(TokenKind.colon);
                field.arguments ~= Argument(argumentName, value(depth, true));
            } while (!accept(TokenKind.rparen));
        }
        if (current.kind == TokenKind.lbrace)
            field.selections = selectionSet(depth - 1);
        return field;
    }

    private InputValue value(size_t depth, bool allowVariables) {
        checkDepth(depth);
        countNode();
        InputValue result;
        result.offset = current.offset;
        switch (current.kind) {
            case TokenKind.dollar:
                if (!allowVariables) fail("Variable not allowed in default value");
                expect(TokenKind.dollar);
                result.kind = ValueKind.variable;
                result.text = name();
                usedVariables[result.text] = result.offset;
                return result;
            case TokenKind.integer:
                result.kind = ValueKind.integer;
                result.text = expect(TokenKind.integer).text;
                return result;
            case TokenKind.floating:
                result.kind = ValueKind.floating;
                result.text = expect(TokenKind.floating).text;
                return result;
            case TokenKind.string_:
                result.kind = ValueKind.string_;
                result.text = expect(TokenKind.string_).text;
                return result;
            case TokenKind.name:
                auto literal = name();
                if (literal == "null") result.kind = ValueKind.null_;
                else if (literal == "true" || literal == "false") {
                    result.kind = ValueKind.boolean;
                    result.boolean = literal == "true";
                } else {
                    result.kind = ValueKind.enum_;
                    result.text = literal;
                }
                return result;
            case TokenKind.lbracket:
                expect(TokenKind.lbracket);
                result.kind = ValueKind.list;
                while (!accept(TokenKind.rbracket))
                    result.items ~= value(depth - 1, allowVariables);
                return result;
            case TokenKind.lbrace:
                expect(TokenKind.lbrace);
                result.kind = ValueKind.object;
                bool[string] fieldNames;
                while (!accept(TokenKind.rbrace)) {
                    countNode();
                    auto fieldName = name();
                    if (fieldName in fieldNames) fail("Duplicate input object field");
                    fieldNames[fieldName] = true;
                    expect(TokenKind.colon);
                    result.fields ~= InputField(fieldName, value(depth - 1, allowVariables));
                }
                return result;
            default:
                fail("Expected GraphQL input value");
                return result;
        }
    }
}

unittest {
    import uim.graphql.selection : selectOperation, selectQueryOperation;
    auto doc = parseGraphQL(
        "query Read($id: ID!, $filter: Filter = { enabled: true }) { " ~
        "  record: get(id: $id, filter: $filter, text: \"$id\", count: 0, " ~
        "  amount: -1.25e+2, state: ACTIVE, list: [null, \"001\", false]) { id name } } " ~
        "mutation Write($id: ID!) { change(id: $id) { id } }");
    assert(doc.operations.length == 2);
    auto op = selectQueryOperation(doc, "Read");
    assert(op.kind == OperationKind.query && op.name == "Read");
    assert(op.variables[0].type.name == "ID" && op.variables[0].type.namedNonNull);
    assert(op.variables[1].hasDefault);
    assert(op.variables[1].defaultValue.fields[0].value.boolean);
    auto field = op.selections[0];
    assert(field.name == "get" && field.responseKey == "record");
    assert(field.arguments[0].value.kind == ValueKind.variable &&
        field.arguments[0].value.text == "id");
    assert(field.arguments[2].value.kind == ValueKind.string_ &&
        field.arguments[2].value.text == "$id");
    assert(field.arguments[3].value.text == "0");
    assert(field.arguments[4].value.text == "-1.25e+2");
    assert(field.arguments[5].value.kind == ValueKind.enum_);
    assert(field.arguments[6].value.items[0].kind == ValueKind.null_);
    assert(field.arguments[6].value.items[1].text == "001");
    assert(field.arguments[6].value.items[2].kind == ValueKind.boolean &&
        !field.arguments[6].value.items[2].boolean);
    assert(field.selections.length == 2);
    assert(selectOperation(doc, "Write").kind == OperationKind.mutation);
}

unittest {
    import uim.graphql.selection : selectOperation, selectQueryOperation;
    import std.exception : assertThrown;
    auto anonymous = parseGraphQL("\xEF\xBB\xBF # comment\r { a, b(x: \"Müller\\u0020\\\"x\\\"\") }");
    assert(selectQueryOperation(anonymous).selections[1].arguments[0].value.text == "Müller \"x\"");
    auto nested = parseGraphQL("query Q($items: [[ID!]!] = [[\"001\"]]) { find(items: $items) }");
    auto typeRef = nested.operations[0].variables[0].type;
    assert(typeRef.namedNonNull && typeRef.name == "ID");
    assert(typeRef.listNonNull == [true, false]);
    auto noDefault = parseGraphQL("query Q($x: ID) { get(id: $x) }");
    assert(!noDefault.operations[0].variables[0].hasDefault);
    auto explicitNull = parseGraphQL("query Q($x: ID = null) { get(id: $x) }");
    assert(explicitNull.operations[0].variables[0].hasDefault);
    assert(explicitNull.operations[0].variables[0].defaultValue.kind == ValueKind.null_);
    auto operations = parseGraphQL("query Read { a } mutation Write { b }");
    assertThrown!GraphQLParseException(selectOperation(operations));
    assertThrown!GraphQLParseException(selectOperation(operations, "Missing"));
    assertThrown!GraphQLParseException(selectQueryOperation(operations, "Write"));
    assertThrown!GraphQLParseException(selectQueryOperation(parseGraphQL("mutation W { b }")));
    assertThrown!GraphQLParseException(selectOperation(DocumentNode.init));
}

unittest {
    import std.exception : assertThrown;
    foreach (invalid; ["", "{}", "{a", "{a()}",
        "{a(x: -)}", "{a(x: 01)}", "{a(x: 1.)}", "{a(x: 1e+)}", "{a(x: 2foo)}",
        "{a(x: \"bad\\q\")}", "{a(x: \"unclosed)}", "{a(x: \"\"\"block\"\"\")}",
        "{a(x: $missing)}", "query Q($v: ID = $other) { a }",
        "query Q($v: ID, $v: ID) { a }", "query Q($v: ID) { a(x: $w) }",
        "{a(x: 1, x: 2)}", "{a(x: {a: 1, a: 2})}", "{x: a x: b}",
        "query Q { a } query Q { b }", "{a} query Q { b }",
        "subscription S { a }", "fragment F on T { a }", "{...F}", "{a @skip(if: true)}"])
        assertThrown!GraphQLParseException(parseGraphQL(invalid));

    auto limits = GraphQLParseLimits.init;
    limits.maxBytes = 2;
    assertThrown!GraphQLParseException(parseGraphQL("{a}", limits));
    limits = GraphQLParseLimits.init;
    limits.maxTokens = 2;
    assertThrown!GraphQLParseException(parseGraphQL("{a}", limits));
    limits = GraphQLParseLimits.init;
    limits.maxNodes = 1;
    assertThrown!GraphQLParseException(parseGraphQL("{a}", limits));
    limits = GraphQLParseLimits.init;
    limits.maxDepth = 1;
    assertThrown!GraphQLParseException(parseGraphQL("{a { b }}", limits));
    assertThrown!GraphQLParseException(parseGraphQL("{a(x: [[1]])}", limits));
    assertThrown!GraphQLParseException(parseGraphQL("query Q($x: [[ID]]) { a(x: $x) }", limits));
    limits.maxDepth = 129;
    assertThrown!GraphQLParseException(parseGraphQL("{a}", limits));
}
