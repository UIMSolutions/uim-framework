/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.org;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;

mixin(ShowModule!());

@safe:


alias OrgId = StringId!"Org";

Json toJson(OrgId id)
    => Json(id.value);
    
OrgId[] toOrgId(string[] ids)
    => ids.map!(id => OrgId(id)).array;

string[] toString(OrgId[] ids) 
    => ids.map!"a.value".array;


