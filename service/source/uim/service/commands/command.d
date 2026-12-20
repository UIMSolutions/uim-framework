// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.commands.command;

import std.exception : enforce;
import vibe.data.json : Json;
import uim.foundation.oop.command : Command;
import uim.foundation.errors.result : Result, UnitResult;
import uim.foundation.errors.error : ErrorInfo, ErrorCode, ErrorCategory;

/// JSON boundary adapter, not a second command or result implementation.
alias CommandResult = Result!Json;
alias JsonCommand = Command!(Json, CommandResult);
alias CommandGuard = UnitResult delegate(Json);

package CommandResult commandFailure(string code, string message, ErrorCategory category) {
    return CommandResult.failure(ErrorInfo(ErrorCode(code), message, category));
}

package CommandResult checkedCommandResult(CommandResult result) {
    if (result.isSuccess || result.isFailure) return result;
    return commandFailure("command.invalid_result", "Command returned no result",
        ErrorCategory.internal);
}

/// Explicit guards (validation, permission or other preconditions).
/// Guards run in order at execution time; a failure stops before the handler.
/// Technical exceptions propagate. No implied authorization or transaction.
JsonCommand guardedCommand(JsonCommand command, CommandGuard[] guards) {
    enforce(command.isAssigned, "Command required");
    foreach (guard; guards) enforce(guard !is null, "Command guard required");
    auto checks = guards.dup;
    return JsonCommand((Json input) {
        foreach (guard; checks) {
            auto result = guard(input);
            if (result.isFailure) return CommandResult.failure(result.error);
            if (!result.isSuccess)
                return commandFailure("command.invalid_guard_result",
                    "Guard returned no result", ErrorCategory.internal);
        }
        return checkedCommandResult(command.execute(input));
    });
}

unittest {
    import std.exception : assertThrown;
    int calls;
    int guardCalls;
    auto problem = ErrorInfo(ErrorCode("product.invalid"), "Invalid", ErrorCategory.validation);
    auto handler = JsonCommand((Json input) {
        ++calls;
        return CommandResult.success(input);
    });
    CommandGuard[] checks = [
        (Json input) { ++guardCalls; return UnitResult.success(); },
        (Json input) { return UnitResult.failure(problem); },
        (Json input) { assert(0, "Guard after rejection must not run"); return UnitResult.success(); }
    ];
    auto guarded = guardedCommand(handler, checks);
    checks[1] = (Json input) => UnitResult.success(); // captured guard list is independent
    auto failure = guarded.execute(Json(0));
    assert(failure.isFailure && failure.error.code.value == "product.invalid");
    assert(failure.error.category == ErrorCategory.validation);
    assert(calls == 0 && guardCalls == 1);

    CommandGuard[] unset = [(Json input) => UnitResult.init];
    assert(guardedCommand(handler, unset).execute(Json(0)).error.code.value
        == "command.invalid_guard_result");
    assert(calls == 0);
    CommandGuard[] approved = [(Json input) => UnitResult.success()];
    auto success = guardedCommand(handler, approved).execute(Json(0));
    assert(success.isSuccess && success.value.get!long == 0 && calls == 1);
    auto nullResult = guardedCommand(handler, approved).execute(Json(null));
    assert(nullResult.isSuccess && nullResult.value == Json(null));
    CommandGuard[] broken = [(Json input) { throw new Exception("Guard failure"); return UnitResult.success(); }];
    assertThrown(guardedCommand(handler, broken).execute(Json(0)));
    assert(calls == 2);
    assertThrown(guardedCommand(JsonCommand.init, approved));
    CommandGuard[] invalid = [null];
    assertThrown(guardedCommand(handler, invalid));
}
