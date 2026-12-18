/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.user;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:

/// Represents a user identifier.
alias UserId = StringId!"User";

UserId[] toUserId(string[] ids) 
    => ids.map!(text => serviceIdFromText!UserId(text)).array;

string[] toString(UserId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    UserId[] userIds = toUserId(["1", "2", "3"]);
    assert(hasId(userIds, serviceIdFromText!UserId("1")));
    assert(!hasId(userIds, serviceIdFromText!UserId("4")));
    assert(hasId(["1", "2", "3"], serviceIdFromText!UserId("2")));
    assert(!hasId(["1", "2", "3"], serviceIdFromText!UserId("4")));
}