# Base CSS and HTML disposition

Source reviewed: Base main `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96`;
Framework main `bf08cd07ff91843d77ff3b713b49e93c6ed4215a`.
The Foundation main at review was `77146453b2f51d504f348a75066f2f2ab1bf30de`.

CSS is a presentation technology, not a foundational business data type.
Framework already has an ordered and renderable CSS model in `uim.web.css`:
`CssNode`, `CssRule`, `CssDeclaration`, `CssStyleSheet`, `CssMedia`,
`CssVariables`, selector/value/unit helpers, and HTML element construction.
No new Foundation dependency, no second class hierarchy, no external parser.

| Base file / responsibility | Replacement | Disposition |
| --- | --- | --- |
| `css/source/uim/css/types.d` – property, selector, rule, stylesheet, media | Framework existing declaration/rule/stylesheet/media/variables | Replace; append now retains ordered fallback declarations; set is an explicit replacement. |
| `css/source/uim/css/parser.d` – full stylesheet parsing | Framework `parseCssStyleSheet`, shared internal scanner and declaration grammar | Migrate useful subset; unknown at-rules fail rather than stalling. |
| `css/source/uim/css/builder.d` – fluent rule/media/variables | Framework existing builders, `cssStyleSheet().rule(...)`, `media(...).rule(...)` | Replace; do not copy Base state machine. |
| `css/source/uim/css/package.d` | `uim.web.css` | Migrate import; intentional API change, not a drop-in legacy facade. |
| `css/examples/example.d` | `web/README.md`, parser/rule/declaration unit tests | Migrate usage, regression test responsive rules, mutation, variables and fallback order. |
| `css/dub.sdl`, `css/README.md` | existing `uim-framework:web` manifest and documentation | Replace after downstream check; no new DUB subpackage. |

Base parser can fail to advance on an unknown at-rule, loses ordinary
declarations in `:root`, separates media from rules (changing cascade order),
splits commas within selector functions and delimiters within quoted values,
and accepts truncated blocks. Base builder's `rule()` resets its active media
context. These behaviors are not copied. Framework already supports richer
construction APIs; only the missing parser and shared declaration lexing are
added. The parser retains duplicate declarations rather than overwriting them,
keeps nested media and :root in order, and restricts resources. Comments and
original whitespace are not losslessly round-tripped. The supported grammar is
deliberately limited: qualified rules, simple property names, declarations, and
nested @media groups, not arbitrary CSS, import/charset/keyframe/supports
parsing, CSS nesting, property-name escape decoding or a sanitizer. Existing
builders can still construct their previously supported node types. A CSS
value's meaning must be evaluated by its intended browser; parser success
does not make it safe to render untrusted CSS.

## HTML review

The Base tree has no standalone HTML package. Its two HTML-named source files
are in errors:

- `errors/source/uim/errors/classes/debuggers/formatters/html.d`: existing
  Framework counterpart already contains the corresponding formatter with updated
  class names. Base contains unfinished wrapper/header methods and process-global
  header state. Do not copy it or duplicate HTML escaping.
- `errors/source/uim/errors/classes/errors/renderers/html.d`: Base renderer
  is only an empty subclass; Framework has its own render override (currently
  plain text). Do not copy an empty shell or claim that Framework produces a
  complete HTML error page.

Retain error formatting ownership in Framework errors; HTML construction and
web escaping stay in Framework web/core. Review HTML error escaping, request
isolation and proper renderer semantics as a separate task, not as an
unreviewed port of the old classes. Foundation remains transport neutral.

## Retirement gate

The Framework CSS change is independent of the frozen Framework #37 candidate:
no dependency pin changes, no Base removals, no private validation bypass.
After public tests, integrate in a fresh coordinated candidate and validate
the exact revision privately, verify downstream imports/releases, then retire
Base. No claim of old source/API compatibility or completed repository
retirement.
