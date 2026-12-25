/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.web.css.declaration;

import uim.web;
import uim.web.css.syntax : CssScanner, declarationName, trimCss, importantSuffix;

mixin(ShowModule!());

@safe:

/// A single CSS declaration (property: value) with optional !important flag.
class CssDeclaration {
  this(string property, string value, bool important = false) {
    _property = property;
    _value = value;
    _important = important;
  }

  /// The CSS property name, e.g. "color"
  string property() const {
    return _property;
  }

  /// The declared value, e.g. "red"
  string value() const {
    return _value;
  }

  /// Whether the declaration is flagged !important
  bool important() const {
    return _important;
  }

  /// Renders the declaration, e.g. "color: red !important;"
  override string toString() const {
    return _important
      ? "%s: %s !important;".format(_property, _value)
      : "%s: %s;".format(_property, _value);
  }

  private string _property;
  private string _value;
  private bool _important;
}

/// Creates a CSS declaration, e.g. cssDecl("color", "red")
CssDeclaration cssDecl(string property, string value) {
  return new CssDeclaration(property, value);
}

/// Creates an !important CSS declaration
CssDeclaration cssDeclImportant(string property, string value) {
  return new CssDeclaration(property, value, true);
}

/**
 * Parses declarations, e.g. the output of the helpers in uim.web.css.properties.
 *
 * Semicolons inside strings and parentheses, as in url("a;b"), do not end a declaration.
 * Missing-colon segments remain ignored; malformed lexical structures throw.
 * Shared scanner and fixed input/declaration limits also apply to this helper.
 */
CssDeclaration[] parseCssDeclarations(string declarations) {
  auto scan = CssScanner(declarations, 1_048_576, 64);
  // Retain the old helper's handling of segments with no colon. Malformed
  // lexical structure now fails instead of producing truncated declarations.
  return readCssDeclarations(scan, false, false, 10_000);
}

// Shared declaration grammar for the builder helper and full stylesheet
// parser. The strict mode rejects missing names/colons and malformed blocks.
// A declaration block consumes its closing brace, standalone input uses EOF.
package CssDeclaration[] readCssDeclarations(ref CssScanner scan, bool block,
    bool strict, size_t maxDeclarations) {
  CssDeclaration[] result;
  while (true) {
    scan.skipTrivia();
    if (scan.eof) {
      if (block) scan.fail("Unclosed CSS declaration block");
      return result;
    }
    if (scan.peek == '}') {
      if (!block) scan.fail("Unexpected closing CSS block");
      scan.expect('}');
      return result;
    }
    if (scan.peek == ';') { scan.expect(';'); continue; }
    auto nameSpan = scan.readUntil(":;}");
    if (nameSpan.delimiter != ':') {
      if (strict) scan.fail("CSS declaration requires colon");
      if (nameSpan.delimiter == ';') { scan.expect(';'); continue; }
      if (nameSpan.delimiter == '}') scan.fail("Unexpected closing CSS block");
      return result;
    }
    auto name = declarationName(nameSpan.text, scan.maxNesting);
    if (!strict && name.length == 0) name = trimCss(nameSpan.text);
    scan.expect(':');
    auto valueSpan = scan.readUntil(";}");
    auto value = trimCss(valueSpan.text);
    bool important;
    if (valueSpan.bang != size_t.max &&
        importantSuffix(valueSpan.text[valueSpan.bang + 1 .. $], scan.maxNesting)) {
      important = true;
      value = trimCss(valueSpan.text[0 .. valueSpan.bang]);
    }
    if (name.length == 0) {
      if (strict) scan.fail("Unsupported CSS property name");
    } else {
      if (strict && value.length == 0 && !name.startsWith("--"))
        scan.fail("Empty CSS declaration value");
      if (result.length >= maxDeclarations) scan.fail("CSS declaration limit");
      result ~= new CssDeclaration(name, value, important);
    }
    if (valueSpan.delimiter == ';') scan.expect(';');
  }
}

/// Renders a property/value pair directly, e.g. cssProperty("color", "red") -> "color: red;"
string cssProperty(string property, string value) {
  return "%s: %s;".format(property, value);
}

/// Renders a property/value pair with !important
string cssPropertyImportant(string property, string value) {
  return "%s: %s !important;".format(property, value);
}

///
unittest {
  auto decl = new CssDeclaration("color", "red");
  assert(decl.property == "color");
  assert(decl.value == "red");
  assert(!decl.important);
  assert(decl.toString == "color: red;");

  auto important = new CssDeclaration("display", "none", true);
  assert(important.important);
  assert(important.toString == "display: none !important;");

  assert(cssDecl("margin", "0").toString == "margin: 0;");
  assert(cssDeclImportant("margin", "0").toString == "margin: 0 !important;");
  assert(cssProperty("padding", "1rem") == "padding: 1rem;");
  assert(cssPropertyImportant("padding", "1rem") == "padding: 1rem !important;");

  // parsing
  auto parsed = parseCssDeclarations("color: red; margin: 0 !important;");
  assert(parsed.length == 2);
  assert(parsed[0].toString == "color: red;");
  assert(parsed[1].important);
  assert(parsed[1].value == "0");

  assert(parseCssDeclarations(`background: url("a;b.png"); content: "x;y"`).length == 2);
  assert(parseCssDeclarations("background: url(data:image/png;base64,AA==); color: red").length == 2);
  // A single backslash escapes the quote in a D raw string.
  assert(parseCssDeclarations(`content: "a\"; b"; color: red`).length == 2);
  // Two backslashes escape each other; the later quote is unmatched.
  import std.exception : assertThrown;
  assertThrown(parseCssDeclarations(`content: "a\\"; b"; color: red`));
  assert(parseCssDeclarations("").length == 0);
  assert(parseCssDeclarations("no colon here").length == 0);
}

unittest {
  import std.exception : assertThrown;
  auto list = parseCssDeclarations("/* note */ color /*x*/: red ! /*flag*/ IMPORTANT; --gap: 1rem");
  assert(list.length == 2 && list[0].important && list[0].value == "red");
  assert(list[1].property == "--gap");
  assertThrown(parseCssDeclarations("color: rgb(1,2"));
  assertThrown(parseCssDeclarations("color: \"x"));
}
