// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.graphql.selection;

import uim.graphql.ast : DocumentNode, OperationNode, OperationKind, GraphQLParseException;

// Check selection invariants even if a caller has constructed or mutated an AST.
// This is not schema validation.
package void validateOperationNames(DocumentNode document) {
    if (document.operations.length == 0)
        throw new GraphQLParseException("Empty GraphQL document", 0);
    bool[string] names;
    foreach (op; document.operations) {
        if (op.name.length == 0) {
            if (document.operations.length != 1)
                throw new GraphQLParseException("Anonymous operation must be alone", op.offset);
        } else {
            if (op.name in names)
                throw new GraphQLParseException("Duplicate operation name", op.offset);
            names[op.name] = true;
        }
        if (op.selections.length == 0)
            throw new GraphQLParseException("Empty operation selection", op.offset);
    }
}

/// Select exactly one operation. An omitted or empty name is allowed only for
/// a document with one operation. Never iterates by executing operations.
OperationNode selectOperation(DocumentNode document, string operationName = null) {
    validateOperationNames(document);
    if (operationName.length == 0) {
        if (document.operations.length != 1)
            throw new GraphQLParseException("Operation name required", 0);
        return document.operations[0];
    }
    foreach (op; document.operations)
        if (op.name == operationName) return op;
    throw new GraphQLParseException("Unknown operation name", 0);
}

/// Read-only selection policy for future consumers. A mutation is never
/// selected by this entry point; no resolver or transport exists yet.
OperationNode selectQueryOperation(DocumentNode document, string operationName = null) {
    auto operation = selectOperation(document, operationName);
    if (operation.kind != OperationKind.query)
        throw new GraphQLParseException("Query operation required", operation.offset);
    return operation;
}
