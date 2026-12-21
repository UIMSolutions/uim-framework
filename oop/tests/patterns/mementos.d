/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module oop.tests.patterns.mementos;

import uim.foundation.oop.history : CommandHistory, snapshotAction;
import uim.foundation.oop.registry : Registry;

// Typed state preserves both content and cursor, unlike an untyped memento cast.
unittest {
    struct EditorState { string content; size_t cursor; }
    EditorState editor;
    auto restore = (EditorState saved) { editor = saved; };
    auto history = new CommandHistory(3);
    history.execute(snapshotAction(editor, EditorState("Hello", 5), restore, "insert"));
    history.execute(snapshotAction(editor, EditorState("Hello world", 11), restore, "append"));
    history.execute(snapshotAction(editor, EditorState("Hello world", 2), restore, "cursor"));
    string label;
    assert(history.peekUndo(label) && label == "cursor");
    assert(history.undo() && editor.cursor == 11);
    assert(history.undo() && editor.content == "Hello" && editor.cursor == 5);
    assert(history.peekRedo(label) && label == "append");
    assert(history.redo() && editor.content == "Hello world" && editor.cursor == 11);
    history.execute(snapshotAction(editor, EditorState("", 0), restore, "clear"));
    assert(!history.canRedo && editor.content == "");
}

// Named, versioned snapshots are typed registry values; missing differs from T.init.
unittest {
    struct CharacterState { int health; int mana; int level; }
    struct SavedState { ulong revision; string description; CharacterState state; }
    auto saves = new Registry!(string, SavedState);
    auto receiver = CharacterState(100, 25, 1);
    assert(saves.register("0001", SavedState(0, "initial", receiver)));
    receiver = CharacterState(60, 10, 2);
    assert(saves.register("0002", SavedState(2, "second", receiver)));
    assert(!saves.register("0001", SavedState(9, "overwrite", receiver)));
    SavedState state = SavedState(999, "unchanged", receiver);
    assert(!saves.tryGet("1", state) && state.revision == 999);
    assert(saves.tryGet("0001", state) && state.revision == 0);
    receiver = state.state;
    assert(receiver.health == 100 && receiver.mana == 25 && receiver.level == 1);
    assert(saves.keys.length == 2 && saves.remove("0002") && !saves.has("0002"));
    saves.clear();
    assert(saves.count == 0);
    static assert(!__traits(compiles, saves.register("bad", 10)));
}

// Mutable associative arrays require copies on capture and on restore.
unittest {
    alias Config = string[string];
    Config settings = ["theme": "dark", "language": "de"];
    auto restore = (Config saved) { settings = saved.dup; };
    auto history = new CommandHistory(4);
    auto before = settings.dup;
    settings["theme"] = "light";
    settings["font"] = "large";
    auto after = settings.dup;
    history.recordApplied(snapshotAction(before, after, restore, "config"));
    assert(settings["theme"] == "light");
    assert(history.undo() && settings["theme"] == "dark" && ("font" in settings) is null);
    settings["theme"] = "other";
    assert(before["theme"] == "dark"); // restore did not alias captured state
    // Reconcile out-of-band mutation before redo; caller owns this invariant.
    restore(before);
    assert(history.redo() && settings["theme"] == "light" && settings["font"] == "large");
    settings["font"] = "small";
    assert(after["font"] == "large");
    restore(after);
    assert(history.undo() && settings["theme"] == "dark");
    assert(history.redo() && settings["font"] == "large");
}
