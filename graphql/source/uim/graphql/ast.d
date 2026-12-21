// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.graphql.ast;

/// Syntax-only data structures, not a validated schema or execution plan.
/// Arrays are mutable; an application must not treat a modified AST as trusted.
enum OperationKind { query, mutation }
enum ValueKind { null_, boolean, integer, floating, string_, enum_, variable, list, object }

/// Numeric literals keep their exact spelling until schema-specific coercion.
/// A string beginning with '$' is never a variable unless kind == variable.
struct InputValue {
    ValueKind kind;
    string text;
    bool boolean;
    InputValue[] items;
    InputField[] fields;
    size_t offset;
}

struct InputField {
    string name;
    InputValue value;
}

struct Argument {
    string name;
    InputValue value;
}

/// Named type and list wrappers (inner to outer). Each flag records the
/// non-null marker on that list; namedNonNull applies to the element type.
/// Example: [[ID!]!] -> name ID, namedNonNull true, listNonNull [true, false].
struct TypeReference {
    string name;
    bool namedNonNull;
    bool[] listNonNull;
}

struct VariableDefinition {
    string name;
    TypeReference type;
    bool hasDefault;
    InputValue defaultValue;
}

struct FieldNode {
    string name;
    string aliasName;
    Argument[] arguments;
    FieldNode[] selections;
    size_t offset;

    string responseKey() const { return aliasName.length == 0 ? name : aliasName; }
}

struct OperationNode {
    OperationKind kind;
    string name;
    VariableDefinition[] variables;
    FieldNode[] selections;
    size_t offset;
}

struct DocumentNode {
    OperationNode[] operations;
}

/// All costs are counted before a document is returned. The parser caps
/// recursion at 128 even when a caller asks for a greater depth.
struct GraphQLParseLimits {
    size_t maxBytes = 1_048_576;
    size_t maxDepth = 32;
    size_t maxTokens = 20_000;
    size_t maxNodes = 10_000;
}

/// A syntax, policy or input-limit failure; byte offset, not a source dump.
class GraphQLParseException : Exception {
    size_t offset;
    this(string message, size_t offset, string file = __FILE__, size_t line = __LINE__) {
        import std.conv : to;
        super(message ~ " at byte " ~ offset.to!string, file, line);
        this.offset = offset;
    }
}
