// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.web.css.syntax;

import std.algorithm : canFind;
import std.conv : to;
import std.utf : validate, UTFException;

@safe:

/// A structural parsing error with the byte position in the input.
class CssParseException : Exception {
  size_t offset;
  this(string message, size_t offset, string file = __FILE__, size_t line = __LINE__) {
    super(message ~ " at byte " ~ offset.to!string, file, line);
    this.offset = offset;
  }
}

package bool cssSpace(char c) {
  return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f';
}

// CSS whitespace is ASCII, not arbitrary Unicode whitespace. Keep escaped
// trailing spaces intact (e.g. a selector ending in a literal escaped space).
package string trimCss(string text) {
  size_t first, last = text.length;
  while (first < last && cssSpace(text[first])) ++first;
  while (last > first && cssSpace(text[last - 1])) {
    size_t escapes, i = last - 1;
    while (i > first && text[i - 1] == '\\') { --i; ++escapes; }
    if (escapes % 2 != 0) break;
    --last;
  }
  return text[first .. last];
}

package struct CssSpan {
  string text;
  char delimiter;
  size_t bang = size_t.max; // last unescaped top-level '!', relative to text
}

package struct CssScanner {
  string source;
  size_t pos;
  size_t maxNesting;

  this(string source, size_t maxBytes, size_t maxNesting) {
    this.source = source;
    this.maxNesting = maxNesting;
    if (source.length > maxBytes || maxNesting == 0) fail("CSS input limit");
    if (source.canFind('\0')) fail("NUL in CSS");
    try validate(source);
    catch (UTFException) fail("Invalid UTF-8 in CSS");
    if (source.length >= 3 && source[0 .. 3] == "\xEF\xBB\xBF") pos = 3;
  }

  bool eof() const { return pos >= source.length; }
  char peek() const { return eof ? '\0' : source[pos]; }
  void fail(string message) const { throw new CssParseException(message, pos); }

  bool commentStart() const {
    return pos + 1 < source.length && source[pos] == '/' && source[pos + 1] == '*';
  }

  void skipComment() {
    pos += 2;
    while (pos + 1 < source.length) {
      if (source[pos] == '*' && source[pos + 1] == '/') { pos += 2; return; }
      ++pos;
    }
    fail("Unterminated CSS comment");
  }

  void skipTrivia() {
    while (!eof) {
      if (cssSpace(peek)) ++pos;
      else if (commentStart) skipComment();
      else break;
    }
  }

  void expect(char c) {
    if (peek != c || eof) fail("Expected CSS delimiter");
    ++pos;
  }

  // Read until a top-level delimiter without splitting strings, escaped
  // characters, comments, function arguments or attribute selectors.
  // Never consumes the delimiter; the caller owns the grammar.
  CssSpan readUntil(string stops) {
    size_t start = pos, bang = size_t.max;
    char[] closers;
    char quote = 0; // D char.init is 0xFF, not the no-quote sentinel.
    while (!eof) {
      char c = peek;
      if (c == '\\') {
        ++pos;
        if (eof) fail("Dangling CSS escape");
        if (peek == '\r' && pos + 1 < source.length && source[pos + 1] == '\n') ++pos;
        ++pos;
        continue;
      }
      if (quote != 0) {
        if (c == quote) quote = 0;
        else if (c == '\r' || c == '\n' || c == '\f') fail("Newline in CSS string");
        ++pos;
        continue;
      }
      if (commentStart) { skipComment(); continue; }
      if (c == '"' || c == '\'') { quote = c; ++pos; continue; }
      if (closers.length == 0 && stops.canFind(c))
        return CssSpan(source[start .. pos], c, bang);
      if (c == '(' || c == '[') {
        if (closers.length >= maxNesting) fail("CSS token nesting limit");
        closers ~= c == '(' ? ')' : ']';
      } else if (c == ')' || c == ']') {
        if (closers.length == 0 || closers[$ - 1] != c) fail("Unbalanced CSS group");
        closers.length = closers.length - 1;
      } else if (closers.length == 0 && (c == '{' || c == '}')) {
        fail("Unsupported nested CSS block");
      } else if (closers.length == 0 && c == '!') {
        bang = pos - start;
      }
      ++pos;
    }
    if (quote != 0 || closers.length != 0) fail("Unterminated CSS token");
    return CssSpan(source[start .. pos], '\0', bang);
  }
}

/// Compare ASCII CSS keywords without locale-specific case conversions.
package bool cssKeyword(string text, string lower) {
  if (text.length != lower.length) return false;
  foreach (i, c; text) {
    auto normalized = c >= 'A' && c <= 'Z' ? cast(char)(c + ('a' - 'A')) : c;
    if (normalized != lower[i]) return false;
  }
  return true;
}

package bool cssPropertyName(string name) {
  if (name.length == 0) return false;
  foreach (i, char c; name) {
    bool alphabetic = c >= 'a' && c <= 'z' || c >= 'A' && c <= 'Z';
    if (alphabetic || c == '-' || c == '_' || cast(ubyte)c >= 0x80) continue;
    if (i > 0 && c >= '0' && c <= '9') continue;
    return false;
  }
  return name != "-" && name != "--";
}

package bool importantSuffix(string suffix, size_t maxNesting) {
  auto scan = CssScanner(suffix, suffix.length, maxNesting);
  scan.skipTrivia();
  size_t start = scan.pos;
  while (!scan.eof && !cssSpace(scan.peek) && !scan.commentStart) ++scan.pos;
  if (!cssKeyword(suffix[start .. scan.pos], "important")) return false;
  scan.skipTrivia();
  return scan.eof;
}

// Strip surrounding trivia from property names, while rejecting comments
// inside a name (joining tokens would silently change their meaning).
package string declarationName(string raw, size_t maxNesting) {
  auto scan = CssScanner(raw, raw.length, maxNesting);
  scan.skipTrivia();
  size_t start = scan.pos;
  while (!scan.eof && !cssSpace(scan.peek) && !scan.commentStart) ++scan.pos;
  auto name = raw[start .. scan.pos];
  scan.skipTrivia();
  return scan.eof && cssPropertyName(name) ? name : null;
}

// Commas inside functional selectors, quoted attribute values and escaped
// identifiers are not selector-list separators. Comments are kept verbatim.
package string[] splitCssSelectors(string input, size_t maxNesting = 64) {
  auto scan = CssScanner(input, input.length, maxNesting);
  string[] parts;
  while (true) {
    scan.skipTrivia();
    if (scan.eof) scan.fail("Empty CSS selector");
    auto span = scan.readUntil(",;");
    if (span.delimiter == ';') scan.fail("Unexpected semicolon in selector");
    auto selector = trimCss(span.text);
    if (selector.length == 0) scan.fail("Empty CSS selector");
    parts ~= selector;
    if (span.delimiter == '\0') return parts;
    scan.expect(',');
  }
}

unittest {
  auto scan = CssScanner("color:red; content:\"a;b\";", 100, 8);
  assert(scan.readUntil(":").text == "color");
  scan.expect(':');
  assert(scan.readUntil(";").text == "red");
  scan.expect(';');
  scan.skipTrivia();
  assert(scan.readUntil(":").text == "content");
  scan.expect(':');
  assert(scan.readUntil(";").text == "\"a;b\"");
  scan.expect(';');
  assert(scan.eof);
}
