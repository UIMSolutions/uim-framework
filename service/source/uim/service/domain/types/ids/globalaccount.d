/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.globalaccount;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:

/// Represents a global account identifier.
alias GlobalAccountId = StringId!"GlobalAccount";

GlobalAccountId[] toGlobalAccountId(string[] ids) 
    => ids.map!(text => serviceIdFromText!GlobalAccountId(text)).array;

string[] toString(GlobalAccountId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    auto id = serviceIdFromText!GlobalAccountId("XXX");
    assert(id.value == "XXX");
    assert(toGlobalAccountId(["XXX"])[0] == id);
    assert(toString([id])[0] == "XXX");
    assert(hasId([id], id));
    assert(hasId(["XXX"], id));
}