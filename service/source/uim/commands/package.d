// SPDX-License-Identifier: Apache-2.0
/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UIManufaktur)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UIManufaktur)
*****************************************************************************************************************/
/// Opt-in migration import; legacy class and singleton signatures are not retained.
module uim.commands;

public import uim.service.commands;

unittest {
    import vibe.data.json : Json;
    auto manager = new CommandManager;
    assert(manager.register("echo", (Json value) => CommandResult.success(value)));
    assert(manager.execute("echo", Json("001")));
}
