# Repository ownership — coordinated batch 1

Foundation candidate: ef2debd9915ac5094a03e9930c3c44f637f25996 (uim-foundation PR #69). Framework base: 2a281d6ca47133c67f7220b615f720cfa6127a27.

## Ownership rules and migration matrix

| Functionality | Canonical owner | Framework |
|---|---|---|
| upper, stripText/Left/Right | Foundation :strings | Existing API delegates; all old tests retained |
| chunks, compact, without/withoutMany | Foundation :collections | Existing template facade delegates |
| map isNull/isEmpty/isSingle/isMulti, setValue, pairs/pairsMany/pairKeys/pairValues | Foundation :collections | Existing template facade delegates |
| UUID validation and conversion | Foundation :core | Restore historical reexports, not implementations; qualify text validation to avoid JSON overload collision |
| TypedIdentifier | Foundation :core | Explicit imports; vibe Json conversion remains in Framework |
| HTTP/events/persistence/UI | Framework | Keep runtime-specific adapters |
| JSON/XML/YAML, i18n, OOP and EMF | Foundation for transport-neutral algorithms; Framework for application adapters | Audit each legacy API before migration |

Framework retains one direct, immutable Foundation dependency in core. Service receives it transitively. The exact candidate SHA is also tested by ecosystem CI. Existing 0.10.7 root baseline is aligned in core; coordinate with #26.

## Baseline observations
Framework main had failures in architecture, jsons, oop, service, and ecosystem. The architecture failure was caused by duplicate direct Foundation dependencies and a moving branch instead of a pin, plus removed facade paths. JSONs could not resolve the relocated typed module in its resolved dependency; OOP could not resolve NULLUUID; service had missing StringId imports; ecosystem had isUUID overload ambiguity. This batch addresses these concrete ownership defects, not an assurance of green CI. Exact candidate public CI and private ERP validation remain merge gates.

## Compatibility
No intentional source API removal. Restore the UUID legacy module paths while keeping canonical implementation and types in Foundation. Template wrappers preserve existing signatures and existing unit tests; do not delegate flatten yet (empty input and alias lifetime differ) or map every(value) (snapshot vs live traversal). Map get is commented out, so do not silently introduce public overloads. Hashing/equality of custom keys, nominal type identity, reflected/persisted names and legacy null semantics still need review for larger migrations. PRs #17–#20, #22, #23, #26 remain in scope for the later integration sequence, not duplicated here.
