// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
module uim.service.commands.manager;

import std.algorithm : sort;
import std.exception : enforce;
import vibe.data.json : Json;
import uim.foundation.oop.command : CommandQueue;
import uim.foundation.oop.registry : Registry;
import uim.foundation.errors.error : ErrorInfo, ErrorCode, ErrorCategory;
import uim.foundation.errors.exceptions : FoundationException;
import uim.service.commands.command : JsonCommand, CommandResult,
    commandFailure, checkedCommandResult;

alias CommandFactory = JsonCommand delegate();

/// Named, synchronous dispatch at the JSON service boundary.
/// Instance-owned; no singleton, implicit synchronization or result cache.
final class CommandManager {
    private Registry!(string, CommandFactory) factories;

    this() { factories = new Registry!(string, CommandFactory); }

    /// Reject duplicate exact names. A factory is invoked for each execution.
    bool registerFactory(string name, CommandFactory factory) {
        enforce(name.length != 0, "Command name required");
        enforce(factory !is null, "Command factory required");
        return factories.register(name, factory);
    }

    /// Explicitly shared handler closure; use registerFactory for fresh state.
    bool register(string name, JsonCommand command) {
        enforce(command.isAssigned, "Command required");
        return registerFactory(name, () => command);
    }

    bool register(string name, JsonCommand.Handler handler) {
        return register(name, JsonCommand(handler));
    }

    bool has(string name) { return factories.has(name); }
    bool unregister(string name) { return factories.remove(name); }
    void clear() { factories.clear(); }
    size_t count() { return factories.count(); }
    string[] registeredNames() {
        auto names = factories.keys();
        sort(names);
        return names;
    }

    private static ErrorInfo missingCommand(string name) {
        if (name.length == 0)
            return ErrorInfo(ErrorCode("command.invalid_name"), "Command name required",
                ErrorCategory.validation);
        return ErrorInfo(ErrorCode("command.not_found"), "Command is not registered",
            ErrorCategory.notFound);
    }

    private static CommandResult invokeFactory(CommandFactory factory, Json input) {
        auto command = factory();
        if (!command.isAssigned)
            return commandFailure("command.invalid_factory_result",
                "Factory returned no command", ErrorCategory.internal);
        return checkedCommandResult(command.execute(input));
    }

    /// Domain failures are values. Factory/handler exceptions propagate.
    CommandResult executeWithResult(string name, Json input = Json(null)) {
        CommandFactory factory;
        if (!factories.tryGet(name, factory))
            return CommandResult.failure(missingCommand(name));
        return invokeFactory(factory, input);
    }

    /// Convenience for legacy callers that only need explicit success.
    bool execute(string name, Json input = Json(null)) {
        return executeWithResult(name, input).isSuccess;
    }

    /// Defer execution to the existing Foundation queue. Bind the factory now,
    /// not the current result. The input and captured closures remain caller-owned.
    /// Successful queued results are discarded; failures stop queue processing.
    void enqueue(CommandQueue queue, string name, Json input = Json(null)) {
        enforce(queue !is null, "Command queue required");
        CommandFactory factory;
        if (!factories.tryGet(name, factory))
            throw new FoundationException(missingCommand(name));
        queue.enqueue(() {
            auto result = invokeFactory(factory, input);
            if (result.isFailure) throw new FoundationException(result.error);
        });
    }
}

unittest {
    import std.exception : assertThrown;
    auto first = new CommandManager;
    auto second = new CommandManager;
    int created;
    assert(first.registerFactory("echo", () {
        ++created;
        return JsonCommand((Json input) => CommandResult.success(input));
    }));
    assert(!first.register("echo", (Json input) => CommandResult.init));
    assert(first.count == 1 && second.count == 0 && created == 0);
    assert(first.has("echo") && !first.has("Echo"));
    auto numeric = first.executeWithResult("echo", Json(0));
    assert(numeric.isSuccess && numeric.value.get!long == 0);
    auto textId = first.executeWithResult("echo", Json("001"));
    assert(textId.isSuccess && textId.value.get!string == "001");
    auto uuid = "00000000-0000-0000-0000-000000000001";
    auto uuidResult = first.executeWithResult("echo", Json(uuid));
    assert(uuidResult.isSuccess && uuidResult.value.get!string == uuid);
    assert(created == 3);
    assert(first.executeWithResult("Echo").error.code.value == "command.not_found");
    assert(first.executeWithResult("").error.code.value == "command.invalid_name");
    assert(!second.execute("echo"));
    assert(first.registerFactory("bad-factory", () => JsonCommand.init));
    assert(first.executeWithResult("bad-factory").error.code.value == "command.invalid_factory_result");
    assert(first.register("bad-result", (Json input) => CommandResult.init));
    assert(first.executeWithResult("bad-result").error.code.value == "command.invalid_result");
    assert(first.register("throws", (Json input) {
        throw new Exception("Technical failure");
        return CommandResult.init;
    }));
    assertThrown(first.execute("throws"));
    assertThrown(first.register("", JsonCommand((Json input) => CommandResult.success(input))));
    assertThrown(first.registerFactory("null-factory", null));
    assertThrown(first.register("unassigned", JsonCommand.init));
    assert(first.registeredNames() == ["bad-factory", "bad-result", "echo", "throws"]);
    assert(first.unregister("echo") && !first.unregister("echo"));
    first.clear();
    assert(first.count == 0);
}

unittest {
    import std.exception : assertThrown;
    auto manager = new CommandManager;
    auto queue = new CommandQueue;
    int completed;
    int factoryCalls;
    assert(manager.registerFactory("work", () {
        ++factoryCalls;
        return JsonCommand((Json input) {
            completed += cast(int) input.get!long;
            return CommandResult.success(Json(null));
        });
    }));
    auto domainError = ErrorInfo(ErrorCode("command.rejected"), "Rejected", ErrorCategory.conflict);
    assert(manager.register("reject", (Json input) => CommandResult.failure(domainError)));
    assert(!manager.execute("reject"));
    auto rejected = manager.executeWithResult("reject");
    assert(rejected.isFailure && rejected.error.code.value == "command.rejected");
    assertThrown!FoundationException(manager.enqueue(queue, "missing"));
    assert(queue.count == 0);
    manager.enqueue(queue, "work", Json(1));
    manager.enqueue(queue, "reject");
    manager.enqueue(queue, "work", Json(2));
    assert(factoryCalls == 0 && queue.count == 3);
    assert(manager.unregister("work"));
    assert(manager.register("work", (Json input) {
        assert(0, "Queued command may not silently change its factory");
        return CommandResult.init;
    }));
    bool caught;
    try queue.executeAll();
    catch (FoundationException ex) {
        caught = true;
        assert(ex.error.code.value == "command.rejected");
    }
    assert(caught && completed == 1 && factoryCalls == 1 && queue.count == 2);
    // Do not automatically replay a failed operation with uncertain side effects.
    queue.clear();
    assert(queue.count == 0);
    assert(manager.unregister("work"));
    assert(manager.register("work", (Json input) {
        ++completed;
        return CommandResult.success(input);
    }));
    manager.enqueue(queue, "work");
    queue.executeAll();
    assert(completed == 2 && queue.count == 0);
}
