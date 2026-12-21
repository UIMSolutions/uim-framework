# UIM GraphQL — syntax preview

This Framework subpackage replaces the safe-to-migrate syntax role of
`uim-base:graphql`. It is **not a GraphQL server, executor or a complete
GraphQL implementation**. No schema validation, resolver invocation, transport,
authorization, data access or mutation execution is exported.

```sdl
dependency "uim-framework:graphql" version="*"
```

The version above illustrates the package name; use a verified pinned revision
or published release in production.

```d
import uim.graphql;

auto doc = parseGraphQL(
    "query Read($id: ID!) { item(id: $id) { id name } } "
    ~ "mutation Change($id: ID!) { change(id: $id) { id } }");
auto op = selectQueryOperation(doc, "Read");
assert(op.selections[0].arguments[0].value.kind == ValueKind.variable);
assert(op.selections[0].arguments[0].value.text == "id");
```

- Typed syntax nodes for named/anonymous queries, named mutations, aliases,
  field selections, arguments, variables, list/non-null references, defaults,
  and scalar/list/object/enum input literals.
- Numeric literals remain exact text until a future schema-specific coercion;
  quoted strings use the pinned Foundation JSON codec. Text IDs, numeric
  literals, enum names and variable references are distinct.
- Multiple operations require an explicit operation name; an anonymous
  operation must be alone. The read-only selection helper refuses mutations.
- Duplicate operation/argument/variable/input-field names and undefined
  variable references are rejected. Duplicate response keys are intentionally
  rejected until schema-aware field merging is implemented.
- Byte, token, node and nesting limits. Default: 1 MiB, 20,000 tokens, 10,000
  nodes, depth 32. Max configurable depth 128. Errors report a byte offset.
- Fragments, directives, subscriptions, block strings, SDL, unused-variable
  checks, schema-specific validation, coercion and execution are not
  implemented. Only JSON-compatible quoted-string escapes are supported.

The AST is mutable syntax data, not a validated execution plan or a bearer of
authorization. The selection helper is **not** an execution authorization
check. Do not expose this preview as a server endpoint. No legacy executor
API is silently emulated; callers of Base need an explicit migration.

```sh
dub build :graphql --compiler=ldc2
dub test :graphql --compiler=ldc2
```

See the [Base GraphQL migration matrix](../docs/architecture/uim-base-graphql-migration.md)
for file-level disposition and activation gates.
