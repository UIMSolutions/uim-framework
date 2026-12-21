/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module oop.examples.memento;

import std.stdio : writeln;
import std.exception : enforce;
import uim.foundation.oop.history : CommandHistory, snapshotAction;
import uim.foundation.oop.registry : Registry;

struct EditorState {
    string content;
    size_t cursor;
}

struct SavedState {
    ulong revision;
    EditorState state;
    string description;
}

void main() {
    EditorState editor;
    auto restore = (EditorState state) { editor = state; };
    auto history = new CommandHistory(5);
    history.execute(snapshotAction(editor, EditorState("Hello", 5), restore, "insert"));
    history.execute(snapshotAction(editor, EditorState("Hello world", 11), restore, "append"));
    history.execute(snapshotAction(editor, EditorState("Hello world", 5), restore, "move cursor"));
    enforce(history.undo() && editor.cursor == 11);
    enforce(history.undo() && editor.content == "Hello");
    enforce(history.redo() && editor.content == "Hello world");
    writeln("After undo/redo: ", editor.content, " (cursor ", editor.cursor, ")");

    // Named snapshots use the existing typed registry. Metadata is caller-owned;
    // no second memento manager or automatic persistence.
    auto checkpoints = new Registry!(string, SavedState);
    enforce(checkpoints.register("first", SavedState(1, editor, "saved edit")));
    editor = EditorState("Changed", 7);
    SavedState saved;
    enforce(checkpoints.tryGet("first", saved));
    restore(saved.state);
    // Out-of-band restoration invalidates the previous reversible timeline.
    history.discard();
    enforce(editor.content == "Hello world" && saved.revision == 1);
    writeln("Restored checkpoint: ", saved.description, " / ", editor.content);

    // Mutable containers need copies on capture AND restore.
    alias Config = string[string];
    Config settings = ["theme": "dark"];
    auto before = settings.dup;
    settings["theme"] = "light";
    auto after = settings.dup;
    auto configHistory = new CommandHistory(5);
    auto restoreConfig = (Config savedConfig) { settings = savedConfig.dup; };
    configHistory.recordApplied(snapshotAction(before, after, restoreConfig, "theme"));
    enforce(configHistory.undo() && settings["theme"] == "dark");
    enforce(configHistory.redo() && settings["theme"] == "light");
    writeln("Restored theme: ", settings["theme"]);
}
