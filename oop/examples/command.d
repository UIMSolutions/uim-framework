/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module oop.examples.command;

import std.stdio : writeln;
import std.exception : enforce;
import uim.foundation.oop.command : Command, CommandQueue;
import uim.foundation.oop.registry : Registry;
import uim.foundation.oop.history : CommandHistory, ReversibleAction, snapshotAction;

void main() {
    // Typed invocation, no second invoker or command class hierarchy.
    auto doubled = Command!(int, int)((int amount) => 2 * amount);
    writeln("Typed command result: ", doubled.execute(21));
    enforce(doubled.execute(21) == 42);

    // Registry selects retained handlers by explicit exact name.
    int value;
    auto registry = new Registry!(string, Command!(int, void));
    enforce(registry.register("add", Command!(int, void)((int amount) { value += amount; })));
    auto add = registry.get("add");
    add.execute(3);

    // Sequential tasks; completed work is removed, not rolled back.
    auto queue = new CommandQueue;
    queue.enqueue(() { add.execute(4); });
    queue.enqueue(() { add.execute(5); });
    queue.executeAll();
    enforce(value == 12 && queue.count == 0);
    writeln("After queue: ", value);

    // Local reversible changes only; a business transaction is a different API.
    auto history = new CommandHistory(10);
    auto restore = (int saved) { value = saved; };
    history.execute(snapshotAction(value, 20, restore, "set value"));
    history.execute(ReversibleAction(() { value += 2; }, () { value -= 2; }, "add two"));
    writeln("After changes: ", value);
    enforce(value == 22);
    enforce(history.undo() && value == 20);
    enforce(history.undo() && value == 12);
    enforce(history.redo() && value == 20);
    writeln("After undo/redo: ", value);
}
