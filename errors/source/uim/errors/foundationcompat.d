// Copyright (c) 2018-2026 Ozan Nurettin Süel.
// SPDX-License-Identifier: Apache-2.0
module uim.errors.foundationcompat;

import uim.errors;

public import uim.foundation.core : ErrorCode, ErrorCategory, ErrorInfo,
    ErrorContext, Result, Outcome, ValidationResult, ValidationIssue,
    ValidationSeverity, tryValidationError;

/// Explicit mapping selected by the application, never inferred from
/// severity, log label, numeric error code or legacy ERRORS bit masks.
struct LegacyErrorMapping {
    ErrorCode code;
    ErrorCategory category;
    int legacyCode;
}

/// Snapshot only the diagnostic message with an explicit mapping and context.
/// Reject null, mismatched numeric codes, invalid descriptors and empty messages.
/// No trace, attributes, timestamp, cause chain or logging side effects.
bool tryFoundationError(IError source, LegacyErrorMapping mapping,
                        out ErrorInfo output,
                        ErrorContext context = ErrorContext.init) @safe {
    if (source is null || source.errorCode() != mapping.legacyCode)
        return false;
    return ErrorInfo.tryCreate(mapping.code, mapping.category,
                               source.message(), output, context);
}

/// Adapt a valid descriptor for an existing IError pipeline. The caller
/// chooses legacy severity and code; category is not a severity.
/// The projection is lossy: context and validation issues remain in ErrorInfo.
/// The diagnostic message is not automatically suitable for public output.
bool tryLegacyError(const ref ErrorInfo source, LegacyErrorMapping mapping,
                    string severity, out IError output) @safe {
    if (!source.isValid || !mapping.code.isValid ||
        source.code.toString() != mapping.code.toString() ||
        source.category != mapping.category || severity.length == 0)
        return false;

    auto error = new UIMError();
    error.errorCode(mapping.legacyCode);
    error.severity(severity);
    error.message(source.message);
    output = error;
    return true;
}

@safe unittest {
    ErrorCode code;
    assert(ErrorCode.tryCreate("inventory.item_missing", code));
    auto mapping = LegacyErrorMapping(code, ErrorCategory.notFound, 1001);
    auto original = new UIMError();
    original.errorCode(1001).message("Missing item").severity("warning")
        .loglabel("CUSTOM").fileName("private.d").lineNumber(42);
    original.addTrace("load", "private.d", "42");
    ErrorInfo info;
    assert(tryFoundationError(original, mapping, info, ErrorContext("load", "r1")));
    assert(info.code.toString() == "inventory.item_missing");
    assert(info.category == ErrorCategory.notFound && info.message == "Missing item");
    assert(info.context.correlationId == "r1" && info.issues.length == 0);
    original.message("Changed");
    assert(info.message == "Missing item");
    IError legacy;
    assert(tryLegacyError(info, mapping, "ERROR", legacy));
    assert(legacy.errorCode() == 1001 && legacy.severity() == "ERROR");
    assert(legacy.message() == "Missing item");
    assert(legacy.trace().length == 0 && legacy.fileName() is null);
    assert(legacy.previous() is null && legacy.attributes() is null);
    assert(!tryLegacyError(info, mapping, "", legacy) && legacy is null);
    auto wrong = mapping;
    wrong.category = ErrorCategory.internal;
    assert(!tryLegacyError(info, wrong, "ERROR", legacy));
    wrong = mapping;
    wrong.legacyCode = 999;
    assert(!tryFoundationError(original, wrong, info) && !info.isValid);
    assert(!tryFoundationError(null, mapping, info));
    original.message("");
    assert(!tryFoundationError(original, mapping, info));
    assert(!tryLegacyError(info, mapping, "ERROR", legacy));
}

@safe unittest {
    import uim.errors.classes.middlewares.pipeline : ErrorMiddlewarePipeline;
    import uim.errors.classes.middlewares.logging : LoggingMiddleware;
    import uim.errors.classes.middlewares.filtering : FilteringMiddleware;
    ValidationResult validation;
    validation.addWarning("length", "name", "Short name");
    ErrorInfo info;
    assert(!tryValidationError(validation, info));
    validation.addError("required", "id", "Required");
    assert(tryValidationError(validation, info, ErrorContext("create", "r2")));
    auto mapping = LegacyErrorMapping(info.code, info.category, 2001);
    IError legacy;
    assert(tryLegacyError(info, mapping, "ERROR", legacy));
    auto failure = Outcome!int.err(info);
    assert(failure.isErr && failure.error().issues.length == 2);
    int logged;
    auto logger = new LoggingMiddleware();
    logger.minSeverity("ERROR").logHandler((IError error) @safe {
        assert(error.errorCode() == 2001);
        ++logged;
    });
    auto pipeline = new ErrorMiddlewarePipeline();
    pipeline.add(logger);
    assert(pipeline.process(legacy) is legacy && logged == 1);
    auto filter = new FilteringMiddleware();
    filter.addBlockedCode(2001);
    pipeline.add(filter);
    assert(pipeline.process(legacy) is null && logged == 2);
    assert(info.issues.length == 2);
}


// The existing Framework facade remains a Core compatibility contract.
// New structured reports use Foundation directly and cross the boundary explicitly.
unittest {
    import structured = uim.foundation.errors;
    structured.ValidationResult report;
    report.addWarning("name.short", "name", "Short name");
    assert(report.isValid);
    structured.ValidationResult required;
    required.addError("id.required", "id", "Required");
    report.merge(required);
    assert(!report.isValid && report.issues().length == 2);

    ValidationResult legacy;
    assert(structured.tryLegacyValidation(report, legacy));
    assert(!legacy.isValid && legacy.issues.length == 2);
    assert(legacy.issues[0].severity == ValidationSeverity.warning);
    assert(legacy.issues[1].field == "id");

    ErrorInfo info;
    assert(tryValidationError(legacy, info));
    assert(info.issues.length == 2);

    structured.ValidationResult restored;
    assert(structured.tryModernValidation(legacy, restored));
    assert(restored.issues()[1].error.code.value == "id.required");

    // Critical issues are not representable in the old two-level severity model.
    report.add("id", structured.ErrorInfo(structured.ErrorCode("id.critical"),
        "Critical", structured.ErrorCategory.validation, structured.Severity.critical));
    assert(!structured.tryLegacyValidation(report, legacy));
    assert(legacy.issues.length == 2);
}
