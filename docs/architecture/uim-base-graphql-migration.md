# Base GraphQL migration — stage 1: syntax and operation selection

Reviewed Base main `8ac97beb1ffd88886f2afb9b337d7cfd2685ac96` and Framework
main `bf08cd07ff91843d77ff3b713b49e93c6ed4215a`. No GraphQL package exists in either
target main at review. GraphQL is an application integration protocol; keep
its language and future transport/execution in Framework. Reuse Foundation
JSON decoding through the existing Framework core pin; no new direct
Foundation dependency or duplicate JSON codec.

| Base module | Stage 1 disposition |
| --- | --- |
| `graphql/source/uim/graphql/parser.d` | Replace with bounded lexer, typed syntax AST and restricted executable-document parser; retain useful operation/field/argument/type concepts. |
| `graphql/source/uim/graphql/types.d` | Replace input syntax value role with distinct typed AST variants. Schema types and scalar coercion remain deferred; no global mutable schema/scalar objects copied. |
| `graphql/source/uim/graphql/schema.d` | Defer schema validation and immutable schema lifecycle. |
| `graphql/source/uim/graphql/builder.d` | Defer until schema validation/invariants are defined. |
| `graphql/source/uim/graphql/executor.d` | Do not activate; replace all-operations loop with explicit single-operation selection as a prerequisite. Resolver integration deferred. |
| `graphql/source/uim/graphql/helpers/package.d` | Empty package, no useful functionality to port. |
| `graphql/source/uim/graphql/package.d` | Framework `uim.graphql` exports the syntax API only; not a compatible re-export of old executor API. |
| README, manifests, example | Registered Framework subpackage, syntax example, dual compiler tests; old execution demo not carried over without validation. |

## Why the Base executor cannot be copied

It traverses all operation definitions and overwrites the result, including
possible side-effecting mutations; it skips unknown fields; represents a
literal string starting with '$' as a variable; unwraps only one type layer;
collects fragments without executing spreads correctly; lacks complete
argument, scalar, non-null, selection, operation and cost validation. It can
return arbitrary resolver exception messages. The legacy lexer also accepts
incomplete numbers, uses raw strings without decoding, lacks resource
budgets, and can mishandle ignored commas and CR-only comments.

The replacement deliberately stops before execution: numeric lexeme retention,
distinct variable/string/enum AST, bounds, strict structural errors, duplicate
name detection and explicit selection. An operation is never invoked by
parsing or selecting it. Duplicate response keys are rejected as an intentional
subset restriction until field merge validation exists. No unsupported
construct is silently ignored. Full GraphQL compliance is not claimed.

## Next stages (not implemented)

1. Immutable schema registry, type references and validation of fields,
   arguments, variable defaults, scalar/enum/input coercion, nullability,
   response shape and operation restrictions. Fragments/directives and
   selection merging only after bounded validation.
2. Policy and request-level execution budget, explicit operation selection,
   per-field authorization and controlled resolver errors before exposing
   even read-only execution. Mutation requires explicit authorization and
   appropriate application transaction semantics, not an automatic retry.
3. HTTP/transport adapter and downstream tests separate from parser tests.
   No endpoint or networking in this PR.
4. Verify Framework candidate with exact private ERP CI, release and consumer
   checks before deleting Base. Frozen Framework #37 and separate CSS #38
   unchanged, no pin updates or Base deletion in this batch.
