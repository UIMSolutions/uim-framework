# uim-web

## Purpose and status

Web utilities for HTML, CSS, JavaScript, HTTP, URLs and PWA.

**Status:** Preview (proposed classification). This classification is a documentation proposal, not a release certification.

## Installation and dependencies

DUB package identifier: `uim-framework:web`.

```sdl
dependency "uim-framework:web" version="*"
```

The wildcard is illustrative; pin an available tested release in production.

Direct dependencies (from the package manifest): uim-framework:core, uim-framework:oop.

## Public entry point and structure

```d
import uim.web;
```

Source areas: css, html, http, js, pwa, url. See [source](source/) for the implementation; directory presence does not guarantee public API exposure.

## Build and tests

From the repository root:

```sh
dub build :web --compiler=ldc2
dub test :web --compiler=ldc2
```

These are intended commands; results depend on the compiler and resolved dependencies. See [CI workflows](../.github/workflows/).


### Migration from uim-base:css

Use the existing `uim-framework:web` subpackage and `uim.web.css` import.
The Base parser is replaced by a bounded structural parser of qualified rules,
custom property declarations (including `:root`) and nested `@media` blocks:

```d
import uim.web.css;

auto sheet = parseCssStyleSheet(
    ":root { --gap: 1rem; color: red; } "
    ~ ".box { display: block; display: grid; padding: var(--gap); } "
    ~ "@media (max-width: 600px) { .box { width: 100%; } }");
assert(sheet.findRules(".box")[0].declarations.length == 3);
sheet.findRules(".box")[0].set("padding", "2rem");
auto cssSource = sheet.toString;
```

`append` preserves repeated declarations in order; `set` replaces all occurrences.
`get` returns the first declared value, not the computed CSS value.
`findRules` finds exact top-level selector-list members, not DOM matches.
The existing builders (`cssStyleSheet`, `cssRule`, `cssVariables`, `cssMedia`)
remain the construction API. There is no separate Base-style builder or model.

Parsing rejects unsupported at-rules, selector/declaration nesting and malformed
structural input; it does not claim complete CSS syntax or semantic validation.
Quoted strings, function/attribute delimiter nesting, comments and repeated
declarations are handled structurally. Comments outside tokens and source
formatting are not preserved. Property name escapes and custom-property brace
blocks are outside this subset. The parser does not fetch resources, sanitize
untrusted CSS or evaluate a browser cascade. The existing declaration helper
shares the scanner and now rejects unbalanced lexical input instead of silently
truncating it. A stylesheet's default limits are 1 MiB, depth 32, 10,000 nodes
and 20,000 declarations; tune `CssParseLimits` explicitly when needed.

See the [Base CSS migration mapping](../docs/architecture/uim-base-css-migration.md)
for class-level replacements and remaining work.

## Known limitations

Browser and HTTP interoperability require application-level tests. See the [documentation standard](../DOCUMENTATION.md) for stability and example verification rules.

## Detailed reference and examples

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

## Overview

**uim-web** is a web development library for D, providing type-safe builders and helpers for common web technologies: CSS generation, HTML generation, JavaScript generation, HTTP utilities and URL handling. Built on top of uim-core and uim-oop.

## Features

### 🎨 CSS (`uim.web.css`)

Generate stylesheets programmatically:

- **Units**: `px`, `em`, `rem`, `percent`, `vh`, `vw`, `deg`, `fr`, `ms`, `s`, ...
- **Colors**: `rgb`, `rgba`, `hsl`, `hsla`, hex normalization and conversion
- **Selectors**: class/id selectors, combinators, pseudo classes, attribute selectors
- **Declarations & Rules**: `CssDeclaration`, `CssRule` with fluent interfaces; `rule.apply(...)` takes the output of the property helpers
- **Properties**: shorthands for box model, borders, backgrounds, shadows, typography, transforms, transitions, flexbox and grid
- **Variables**: CSS custom properties with `var()` support
- **Functions**: `cssCalc`, `cssClamp`, `cssMin`, `cssMax`, `cssUrl`, `cssString`, `cssEscape`
- **Media queries**: `CssMedia` with conditions like `maxWidth`, `prefersDark`
- **At-rules**: `cssSupports`, `cssContainer`, `cssLayer`, `cssFontFace`, `@import` via `sheet.importUrl`
- **Animations**: `CssKeyframes` builder
- **Stylesheets**: `CssStyleSheet` renders entries in insertion order, so the cascade follows your code; `minify` works on the structure and leaves strings intact

```d
auto sheet = cssStyleSheet();
sheet.rule("body").set("margin", "0");
sheet.rule(".box").apply(flexCenter, margin(px(8)));
sheet.media(maxWidth(px(600))).rule(".sidebar").set("display", "none");
string css = sheet.minify;
```

### 📝 HTML (`uim.web.html`)

Generate HTML programmatically with automatic escaping:

- **Elements**: `HtmlElement` with attributes, classes (`addClass`, `removeClass`, `toggleClass`, `hasClass`), data-/aria-attributes, nesting
- **Text**: headings, paragraphs, `strong`, `em`, `code`, `blockquote`, ...
- **Semantic elements**: `header`, `nav`, `mainElement`, `article`, `section`, `aside`, `footer`, `figure`, `details`, `dialog`
- **Lists**: `ul`, `ol`, `dl`, navigation lists (pass pairs to keep your order, associative arrays are sorted)
- **Tables**: `HtmlTable` builder with caption, header and rows
- **Forms**: `form`, `input` (all common types), `select`, `textarea`, `button`, `fieldset`, `datalist`, `progress`, `meter`
- **Media**: links, images, `video`, `audio`, `picture`, `iframe`
- **Meta & SEO**: charset, viewport, description, Open Graph, Twitter Cards
- **Documents**: `HtmlDocument` for complete HTML5 pages; added elements stay live until the document is rendered
- **Rendering**: nodes write into one buffer. Subclass `HtmlNode` and implement `render(sink)` for custom nodes

```d
auto doc = htmlDocument("My page")
  .stylesheet("style.css")
  .raw(heading(1, "Hello"));
```

Text and attribute values are escaped, and tag and attribute names that would break the markup throw. `raw` is not escaped. Escaping does not check where a URL points: pass URLs from users through `isSafeUrl` or `safeUrl`.

### 📜 JavaScript (`uim.web.js`)

Generate JavaScript code safely:

- **Values**: `jsString`, `jsBool`, `jsNumber`, `jsArray`, `jsObject`, `jsValue(Json)` with proper escaping, safe inside inline scripts
- **Functions**: declarations, arrow functions, IIFE, control flow (`jsIf`, `jsFor`, `jsTryCatch`)
- **DOM**: selectors, event listeners, classList, styles, storage
- **Fetch**: `JsFetch` builder for HTTP calls with JSON support, `credentials`, `ensureOk`, `thenText`
- **Scripts**: script tags (with optional CSP nonce), event handler attributes, lifecycle wrappers

```d
auto request = jsFetch("/api/users")
  .method("POST")
  .jsonBody(`{"name":"uim"}`)
  .thenJson("render(data);");
```

### 🌐 HTTP (`uim.web.http`)

HTTP protocol utilities:

- **Methods**: `HttpMethod` enum with safe/idempotent checks
- **Status codes**: `HttpStatus` enum with reason phrases and category checks
- **Headers**: case-insensitive `HttpHeaders` collection, protected against header injection; well-known header lines, `securityHeaders`, `CspBuilder` for Content-Security-Policy
- **Cookies**: `httpCookie` builder for Set-Cookie, `expiredCookie`, `parseCookies`
- **MIME types**: extension lookup, reverse lookup, `contentTypeForFile`, category checks that ignore case and parameters

```d
auto headers = httpHeaders()
  .set("Content-Type", "application/json")
  .set("Cache-Control", "no-cache")
  .add("Set-Cookie", httpCookie("session", id).path("/").secure.httpOnly.sameSite("Lax").toString);
```

### 🔗 URL (`uim.web.url`)

URL parsing and building:

- **Encoding**: `percentEncode`/`percentDecode`, form encoding, `encodePathSegment`, `encodeFragment`
- **Query strings**: `QueryParams` with multi-value support, parsing and rendering
- **URLs**: `Url` parser and builder with scheme, user info, host (incl. IPv6), port, segments, query, fragment, and URLs without authority such as `mailto:`
- **Untrusted URLs**: `isSafeUrl`/`safeUrl` reject `javascript:` and other schemes outside an allowlist
- **Slugs**: `slugify` with transliteration (German umlauts, Turkish, Polish, Czech and more)

```d
auto api = urlBuilder("https", "api.example.com")
  .addSegment("v1")
  .addSegment("users")
  .param("limit", "10");
// https://api.example.com/v1/users?limit=10
```

### 📱 PWA (`uim.web.pwa`)

Build Progressive Web Apps:

- **Manifest**: `PwaManifest` with icons, shortcuts, display modes, colors — renders `manifest.json` and the matching HTML head tags
- **Service worker**: `ServiceWorkerScript` builder with precaching, offline fallback, runtime caching routes (`cacheFirst`, `networkFirst`, `staleWhileRevalidate`, ...), cache cleanup and push notifications
- **Registration**: service worker registration/update scripts, install prompt capture, online/offline handlers, push subscription
- **Setup**: `PwaSetup` applies manifest links and scripts to an `HtmlDocument`

```d
auto manifest = pwaManifest("Task Manager")
  .shortName("Tasks")
  .themeColor("#2c3e50")
  .icon("/icon-192.png", "192x192", "image/png");

auto sw = serviceWorkerScript("tasks-v1")
  .precacheAll("/app", "/app/style.css")
  .offlinePage("/offline.html")
  .route(`/api/`, CacheStrategy.networkFirst);

auto doc = htmlDocument("Task Manager");
pwaSetup(manifest).serviceWorker("/sw.js").applyTo(doc);
```

## License

Apache-2.0 — see [LICENSE](../LICENSE)

## License

[Apache-2.0](../LICENSE).
