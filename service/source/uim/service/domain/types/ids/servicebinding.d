/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.servicebinding;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;

mixin(ShowModule!());

@safe:

alias ServiceBindingId = StringId!"ServiceBinding";

Json toJson(ServiceBindingId id)
    => Json(id.value);
    
ServiceBindingId[] toServiceBindingId(string[] ids)
    => ids.map!ServiceBindingId.array;

string[] toString(ServiceBindingId[] ids)
    => ids.map!"a.value".array;
