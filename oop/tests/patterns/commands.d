/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module oop.tests.patterns.commands;

import std.exception : assertThrown;
import uim.foundation.oop.command : Command, CommandQueue;
import uim.foundation.oop.history : CommandHistory, ReversibleAction, snapshotAction;
import uim.foundation.oop.registry : Registry;

// Typed invocation and selection replace legacy BaseCommand/Invoker/RemoteControl.
unittest {
    int value;
    auto compute = Command!(int, int)((int v) => v * 2);
    assert(compute.execute(21) == 42 && value == 0);
    Command!(int, int) unset;
    assertThrown(unset.execute(0));

    alias Operation = Command!(int, void);
    auto registry = new Registry!(string, Operation);
    assert(registry.register("add", Operation((int delta) { value += delta; })));
    assert(registry.register("set", Operation((int target) { value = target; })));
    assert(!registry.register("add", Operation((int delta) { value = 99; })));
    Operation operation;
    assert(!registry.tryGet("ADD", operation) && !operation.isAssigned);
    assert(registry.tryGet("set", operation));
    operation.execute(10);
    assert(registry.tryGet("add", operation));
    operation.execute(3);
    assert(value == 13);
}

// Queue replaces sequential macros; failure never replays acknowledged work.
unittest {
    int[] calls;
    auto queue = new CommandQueue;
    queue.executeAll();
    assert(queue.count == 0);
    queue.enqueue(() { calls ~= 1; });
    queue.enqueue(() { calls ~= 2; throw new Exception("ambiguous"); });
    queue.enqueue(() { calls ~= 3; });
    assert(queue.count == 3 && calls.length == 0);
    assertThrown(queue.executeAll());
    assert(calls == [1, 2] && queue.count == 2);
    queue.clear(); // caller reconciles ambiguous actions; no automatic retry
    assert(queue.count == 0 && calls == [1, 2]);
    queue.enqueue(() { calls ~= 4; });
    queue.enqueue(() { calls ~= 5; });
    queue.executeAll();
    assert(calls == [1, 2, 4, 5] && queue.count == 0);
}

// Local text/edit state and brightness-like values: no fake rollback or demo classes.
unittest {
    string text;
    auto restore = (string saved) { text = saved; };
    auto history = new CommandHistory(3);
    assert(!history.undo() && !history.redo());
    history.execute(snapshotAction(text, "Hello", restore, "insert"));
    history.execute(snapshotAction(text, "Hello world", restore, "append"));
    history.execute(snapshotAction(text, "Hello", restore, "delete"));
    assert(text == "Hello" && history.undoCount == 3);
    assert(history.undo() && text == "Hello world");
    assert(history.undo() && text == "Hello");
    assert(history.redo() && text == "Hello world");
    history.execute(snapshotAction(text, "New", restore, "replace"));
    assert(text == "New" && !history.canRedo);
    history.execute(snapshotAction(text, "Newest", restore));
    assert(history.undoCount == 3); // bounded; first action expired
    assert(history.undo() && text == "New");
    assert(history.undo() && text == "Hello world");
    assert(history.undo() && text == "Hello");
    assert(!history.undo());
    history.discard();
    assert(text == "Hello" && history.undoCount == 0 && history.redoCount == 0);
}

unittest {
    struct LightState { bool on; int brightness; }
    LightState light = LightState(false, 0);
    auto restore = (LightState state) { light = state; };
    auto history = new CommandHistory(4);
    history.execute(snapshotAction(light, LightState(true, 100), restore, "on"));
    history.execute(snapshotAction(light, LightState(true, 30), restore, "brightness"));
    history.execute(snapshotAction(light, LightState(false, 0), restore, "off"));
    assert(history.undo() && light.on && light.brightness == 30);
    assert(history.undo() && light.on && light.brightness == 100);
    assert(history.undo() && !light.on && light.brightness == 0);
    assert(history.redo() && light.on && light.brightness == 100);
    assert(history.redo() && light.on && light.brightness == 30);
    assert(history.redo() && !light.on && light.brightness == 0);
}

// Failure after partial receiver mutation does not consume history or enable replay.
unittest {
    int value;
    auto history = new CommandHistory(2);
    history.execute(ReversibleAction(() { value = 5; }, () {
        value = 3;
        throw new Exception("partial undo");
    }, "uncertain"));
    assertThrown(history.undo());
    assert(value == 3 && history.needsReconciliation && history.undoCount == 1);
    assertThrown(history.undo());
    assertThrown(history.redo());
    assertThrown(history.execute(ReversibleAction(() {}, () {})));
    value = 0; // external reconciliation
    history.discard();
    assert(!history.needsReconciliation && value == 0 && !history.canUndo);
}
