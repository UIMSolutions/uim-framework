// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.graphql.lexer;

import uim.graphql.ast : GraphQLParseException, GraphQLParseLimits;
import uim.foundation.json : parseDocument, JSONType;
import std.utf : validate, UTFException;
import std.algorithm : canFind;

package enum TokenKind {
    eof, name, integer, floating, string_, lbrace, rbrace, lparen, rparen,
    lbracket, rbracket, colon, dollar, bang, equals
}

package struct Token {
    TokenKind kind;
    string text;
    size_t offset;
}

private bool digit(char c) { return c >= '0' && c <= '9'; }
private bool nameStart(char c) {
    return c == '_' || c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z';
}
private bool nameChar(char c) { return nameStart(c) || digit(c); }

/// Internal scanner. Literal strings reuse the existing Foundation JSON codec;
/// no second escape decoder and no I/O. GraphQL block strings are not supported.
package struct Lexer {
    private string source;
    private size_t pos, remaining;

    this(string source, GraphQLParseLimits limits) {
        this.source = source;
        remaining = limits.maxTokens;
        if (source.length > limits.maxBytes)
            fail("GraphQL input byte limit");
        if (limits.maxDepth == 0 || limits.maxDepth > 128 ||
            limits.maxTokens == 0 || limits.maxNodes == 0)
            fail("Invalid GraphQL parsing limits");
        if (source.canFind('\0')) fail("NUL in GraphQL input");
        try validate(source);
        catch (UTFException) fail("Invalid UTF-8");
    }

    private bool eof() const { return pos >= source.length; }
    private char peek() const { return eof ? '\0' : source[pos]; }
    private void fail(string message) const { throw new GraphQLParseException(message, pos); }

    private void skipIgnored() {
        while (!eof) {
            char c = peek;
            if (c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == ',') ++pos;
            else if (c == '#') {
                while (!eof && peek != '\r' && peek != '\n') ++pos;
            } else if (source.length - pos >= 3 && source[pos .. pos+3] == "\xEF\xBB\xBF") {
                pos += 3;
            } else break;
        }
    }

    Token next() {
        skipIgnored();
        if (eof) return Token(TokenKind.eof, "", pos);
        if (remaining == 0) fail("GraphQL token limit");
        --remaining;
        size_t start = pos;
        char c = peek;
        switch (c) {
            case '{': ++pos; return Token(TokenKind.lbrace, "{", start);
            case '}': ++pos; return Token(TokenKind.rbrace, "}", start);
            case '(': ++pos; return Token(TokenKind.lparen, "(", start);
            case ')': ++pos; return Token(TokenKind.rparen, ")", start);
            case '[': ++pos; return Token(TokenKind.lbracket, "[", start);
            case ']': ++pos; return Token(TokenKind.rbracket, "]", start);
            case ':': ++pos; return Token(TokenKind.colon, ":", start);
            case '$': ++pos; return Token(TokenKind.dollar, "$", start);
            case '!': ++pos; return Token(TokenKind.bang, "!", start);
            case '=': ++pos; return Token(TokenKind.equals, "=", start);
            case '"': return readString();
            case '@': fail("Directives are not supported"); break;
            case '.': fail("Fragments and spread are not supported"); break;
            default: break;
        }
        if (nameStart(c)) {
            ++pos;
            while (!eof && nameChar(peek)) ++pos;
            return Token(TokenKind.name, source[start .. pos], start);
        }
        if (digit(c) || c == '-') return readNumber();
        fail("Unexpected GraphQL character");
        return Token.init; // fail always throws
    }

    private Token readNumber() {
        size_t start = pos;
        if (peek == '-') ++pos;
        if (!digit(peek)) fail("Expected digit");
        if (peek == '0') {
            ++pos;
            if (digit(peek)) fail("Leading zero in number");
        } else while (digit(peek)) ++pos;
        bool floating;
        if (peek == '.') {
            floating = true;
            ++pos;
            if (!digit(peek)) fail("Expected fractional digit");
            while (digit(peek)) ++pos;
        }
        if (peek == 'e' || peek == 'E') {
            floating = true;
            ++pos;
            if (peek == '+' || peek == '-') ++pos;
            if (!digit(peek)) fail("Expected exponent digit");
            while (digit(peek)) ++pos;
        }
        if (nameChar(peek) || peek == '.') fail("Invalid number boundary");
        return Token(floating ? TokenKind.floating : TokenKind.integer, source[start .. pos], start);
    }

    private Token readString() {
        size_t start = pos;
        if (source.length - pos >= 3 && source[pos .. pos+3] == "\"\"\"")
            fail("Block strings are not supported");
        ++pos;
        while (!eof) {
            char c = peek;
            if (c == '"') {
                ++pos;
                string decoded;
                try {
                    auto literal = parseDocument(source[start .. pos], pos - start, 1);
                    if (literal.type != JSONType.string) fail("Expected string literal");
                    decoded = literal.str;
                    validate(decoded);
                } catch (Exception) {
                    throw new GraphQLParseException("Invalid string literal", start);
                }
                return Token(TokenKind.string_, decoded, start);
            }
            if (cast(ubyte)c < 0x20) fail("Control character in string");
            ++pos;
            if (c == '\\') {
                if (eof) fail("Dangling string escape");
                // Foundation checks JSON-compatible escape grammar and Unicode.
                ++pos;
            }
        }
        fail("Unterminated string");
        return Token.init;
    }
}

unittest {
    auto lexer = Lexer("# q\rquery X($x: ID!) { field(id: $x, msg: \"Müller\\n\\\"\", n: -1.25e+2) }",
        GraphQLParseLimits.init);
    assert(lexer.next().text == "query");
    assert(lexer.next().text == "X");
    bool sawNumber, sawString;
    while (true) {
        auto token = lexer.next();
        if (token.kind == TokenKind.eof) break;
        if (token.kind == TokenKind.floating) {
            assert(token.text == "-1.25e+2"); sawNumber = true;
        }
        if (token.kind == TokenKind.string_) {
            assert(token.text == "Müller\n\""); sawString = true;
        }
    }
    assert(sawNumber && sawString);
}
