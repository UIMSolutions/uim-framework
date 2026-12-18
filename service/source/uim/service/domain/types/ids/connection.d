/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.connection;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:

alias ConnectionId = StringId!"Connection";

ConnectionId[] toConnectionId(string[] ids)
    => ids.map!(text => serviceIdFromText!ConnectionId(text)).array;

string[] toString(ConnectionId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    ConnectionId[] ids = toConnectionId(["1", "2", "3"]);
    assert(hasId(ids, serviceIdFromText!ConnectionId("1")));
    assert(!hasId(ids, serviceIdFromText!ConnectionId("4")));
    assert(ids.hasId(serviceIdFromText!ConnectionId("1")));
    assert(!ids.hasId(serviceIdFromText!ConnectionId("4")));
    assert(hasId(["1", "2", "3"], serviceIdFromText!ConnectionId("2")));
    assert(!hasId(["1", "2", "3"], serviceIdFromText!ConnectionId("4")));
    assert(["1", "2", "3"].hasId(serviceIdFromText!ConnectionId("2")));
    assert(!["1", "2", "3"].hasId(serviceIdFromText!ConnectionId("4")));
}