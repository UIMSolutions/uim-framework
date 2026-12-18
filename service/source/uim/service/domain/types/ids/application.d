/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.application;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:

alias ApplicationId = StringId!"Application";

ApplicationId[] toApplicationId(string[] ids)
    => ids.map!(text => serviceIdFromText!ApplicationId(text)).array;

string[] toString(ApplicationId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    ApplicationId[] appIds = toApplicationId(["1", "2", "3"]);
    assert(hasId(appIds, serviceIdFromText!ApplicationId("1")));
    assert(!hasId(appIds, serviceIdFromText!ApplicationId("4")));
    assert(appIds.hasId(serviceIdFromText!ApplicationId("1")));
    assert(!appIds.hasId(serviceIdFromText!ApplicationId("4")));
    assert(hasId(["1", "2", "3"], serviceIdFromText!ApplicationId("2")));
    assert(!hasId(["1", "2", "3"], serviceIdFromText!ApplicationId("4")));
    assert(["1", "2", "3"].hasId(serviceIdFromText!ApplicationId("2")));
    assert(!["1", "2", "3"].hasId(serviceIdFromText!ApplicationId("4")));
}