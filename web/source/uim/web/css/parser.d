// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.web.css.parser;

import uim.web.css.syntax : CssScanner, CssParseException, cssKeyword, trimCss, splitCssSelectors;
import uim.web.css.declaration : readCssDeclarations;
import uim.web.css.rule : CssNode, CssRule;
import uim.web.css.stylesheet : CssStyleSheet;
import uim.web.css.media : CssMedia;

@safe:

/// Resource limits for the supported stylesheet subset. Limits are applied
/// before returning a model; no external resources are accessed.
struct CssParseLimits {
  size_t maxBytes = 1_048_576;
  size_t maxDepth = 32;
  size_t maxNodes = 10_000;
  size_t maxDeclarations = 20_000;
}

/// Parse qualified rules, :root/custom properties, and nested @media blocks.
/// This is a structural parser for a documented subset, not a complete CSS
/// validator, browser cascade engine, syntax tree or sanitizer. Unknown at-rules
/// and nested declaration blocks fail explicitly rather than disappearing.
CssStyleSheet parseCssStyleSheet(string source, CssParseLimits limits = CssParseLimits.init) {
  auto scan = CssScanner(source, limits.maxBytes, limits.maxDepth);
  size_t nodes = limits.maxNodes, declarations = limits.maxDeclarations;
  auto result = new CssStyleSheet;
  foreach (node; readRules(scan, false, limits.maxDepth, nodes, declarations))
    result.add(node);
  return result;
}

private CssNode[] readRules(ref CssScanner scan, bool block, size_t depth,
    ref size_t nodes, ref size_t declarations) {
  if (depth == 0) scan.fail("CSS group nesting limit");
  CssNode[] entries;
  while (true) {
    scan.skipTrivia();
    if (scan.eof) {
      if (block) scan.fail("Unclosed CSS group");
      return entries;
    }
    if (scan.peek == '}') {
      if (!block) scan.fail("Unexpected closing CSS group");
      scan.expect('}');
      return entries;
    }
    auto span = scan.readUntil("{;}");
    if (span.delimiter != '{') scan.fail("Expected CSS rule block");
    auto header = trimCss(span.text);
    if (header.length == 0) scan.fail("Empty CSS rule");
    if (nodes == 0) scan.fail("CSS node limit");
    --nodes;
    scan.expect('{');
    if (header[0] == '@') {
      size_t end = 1;
      while (end < header.length &&
          (header[end] >= 'a' && header[end] <= 'z' || header[end] >= 'A' && header[end] <= 'Z' ||
           header[end] == '-')) ++end;
      if (!cssKeyword(header[1 .. end], "media")) scan.fail("Unsupported CSS at-rule");
      auto condition = trimCss(header[end .. $]);
      if (condition.length == 0) scan.fail("Empty media condition");
      auto media = new CssMedia(condition);
      foreach (child; readRules(scan, true, depth - 1, nodes, declarations))
        media.add(child);
      entries ~= media;
    } else {
      // Validate list separators structurally without interpreting CSS selectors.
      splitCssSelectors(header, scan.maxNesting);
      auto rule = new CssRule(header);
      auto values = readCssDeclarations(scan, true, true, declarations);
      declarations -= values.length;
      foreach (value; values)
        rule.append(value.property, value.value, value.important);
      entries ~= rule;
    }
  }
}

unittest {
  auto sheet = parseCssStyleSheet(
    "/* before */ :root { --gap: 1rem; color: red } " ~
    ".box { display: block; display: grid; --gap: 2rem; } " ~
    "@media screen and (max-width: 600px) { .box { width: 100%; } } " ~
    ".box { color: blue }");
  assert(sheet.length == 4);
  assert(sheet.rules.length == 3 && sheet.medias.length == 1);
  assert(sheet.rules[0].get("--gap") == "1rem");
  assert(sheet.rules[0].get("color") == "red");
  assert(sheet.rules[1].declarations.length == 3);
  assert(sheet.rules[1].declarations[0].value == "block");
  assert(sheet.rules[1].declarations[1].value == "grid");
  assert(sheet.medias[0].rules[0].get("width") == "100%");
  assert(sheet.findRules(".box").length == 2);
  assert(sheet.toString == ":root { --gap: 1rem; color: red; }\n" ~
    ".box { display: block; display: grid; --gap: 2rem; }\n" ~
    "@media screen and (max-width: 600px) { .box { width: 100%; } }\n" ~
    ".box { color: blue; }");
  assert(parseCssStyleSheet(sheet.toString).toString == sheet.toString);
  assert(parseCssStyleSheet("").length == 0);
}

unittest {
  auto sheet = parseCssStyleSheet(
    "a:is(.x,.y), [title=\"a,b\"] { content: \"x; } !important\"; " ~
    "background: url(data:image/png;base64,AA==); color /*note*/: red ! /*flag*/ IMPORTANT; }");
  auto rule = sheet.rules[0];
  assert(rule.declarations.length == 3);
  assert(rule.declarations[0].value == "\"x; } !important\"");
  assert(!rule.declarations[0].important);
  assert(rule.declarations[1].value == "url(data:image/png;base64,AA==)");
  assert(rule.declarations[2].important && rule.declarations[2].value == "red");
  assert(sheet.findRules("a:is(.x,.y)").length == 1);
  assert(sheet.findRules("[title=\"a,b\"]").length == 1);
  assert(sheet.findRules(".x").length == 0);
  assert(parseCssStyleSheet("a { --empty:; }").rules[0].has("--empty"));
  assert(parseCssStyleSheet("@MEDIA print { @media (color) { a { color: red } } }").length == 1);
}

unittest {
  import std.exception : assertThrown;
  foreach (source; ["@import \"x.css\";", "@unknown x { a { color: red } }",
      "a{color:red", "a{color}", "a{color:}", "a{color:red}}",
      "a,{color:red}", "a{content:\"x}", "a{color:rgb(1,2}", "a{/*x",
      "a{color: red; .x{color: blue}}", "a{color: red; --x: {a:b}}"])
    assertThrown!CssParseException(parseCssStyleSheet(source));
  auto limits = CssParseLimits.init;
  limits.maxBytes = 5;
  assertThrown!CssParseException(parseCssStyleSheet("a{color:red}", limits));
  limits = CssParseLimits.init;
  limits.maxNodes = 1;
  assertThrown!CssParseException(parseCssStyleSheet("a{}b{}", limits));
  limits = CssParseLimits.init;
  limits.maxDeclarations = 1;
  assertThrown!CssParseException(parseCssStyleSheet("a{color:red}b{color:blue}", limits));
  limits = CssParseLimits.init;
  limits.maxDepth = 1;
  assertThrown!CssParseException(parseCssStyleSheet("@media print{a{color:red}}", limits));
  assertThrown!CssParseException(parseCssStyleSheet("a{color:rgb(calc(1),2,3)}", limits));
}

unittest {
  auto sheet = parseCssStyleSheet(".grün, .blau { content: \"Müller\"; }");
  assert(sheet.findRules(".grün").length == 1);
  assert(sheet.rules[0].get("content") == "\"Müller\"");
  assert(parseCssStyleSheet("@media (x: 'a: b') { a { color: red } }").minify ==
    "@media (x: 'a: b'){a{color:red}}");
}
