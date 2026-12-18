/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.serviceinstance;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:

alias ServiceInstanceId = StringId!"ServiceInstance";

ServiceInstanceId[] toServiceInstanceId(string[] ids)
    => ids.map!(text => serviceIdFromText!ServiceInstanceId(text)).array;

string[] toString(ServiceInstanceId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    mixin(ShowTest!"Testing ServiceInstanceId...");

    auto id = serviceIdFromText!ServiceInstanceId("test-id");
    assert(id.toString() == "test-id");
    assert(!id.isNull());
    assert(id.toJson().getString() == "test-id");

    ServiceInstanceId id2 = serviceIdFromText!ServiceInstanceId("test-id");
    assert(id2.toString() == "test-id");
    assert(!id2.isNull());
    assert(id2.toJson().getString() == "test-id");
}
