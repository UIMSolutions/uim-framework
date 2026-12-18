/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.serviceinstance;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;

mixin(ShowModule!());

@safe:

alias ServiceInstanceId = StringId!"ServiceInstance";

Json toJson(ServiceInstanceId id)
    => Json(id.value);

ServiceInstanceId[] toServiceInstanceId(string[] ids)
    => ids.map!ServiceInstanceId.array;

string[] toString(ServiceInstanceId[] ids)
    => ids.map!"a.value".array;

///
unittest {
    mixin(ShowTest!"Testing ServiceInstanceId...");

    auto id = ServiceInstanceId("test-id");
    assert(id.toString() == "test-id");
    assert(!id.isNull());
    assert(id.toJson().getString() == "test-id");

    ServiceInstanceId id2 = ServiceInstanceId("test-id");
    assert(id2.toString() == "test-id");
    assert(!id2.isNull());
    assert(id2.toJson().getString() == "test-id");
}
