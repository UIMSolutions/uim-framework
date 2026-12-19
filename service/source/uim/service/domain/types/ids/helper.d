/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.helper;

import uim.service;

mixin(ShowModule!());

@safe:

/// Legacy service input boundary: absent text maps to an unassigned ID.
/// Nonempty text is constructed by the canonical Foundation value factory.
T serviceIdFromText(T)(string text) if (is(T.Representation == string)) {
    return text.length == 0 ? T.init : T.fromValue(text);
}

unittest {
    assert(!serviceIdFromText!TenantId("").isAssigned);
    assert(serviceIdFromText!TenantId("0001").value == "0001");
}

bool hasId(T)(T[] ids, T id)
    => ids.canFind(id);

bool hasId(T)(string[] ids, T id)
{
    static if (__traits(hasMember, T, "isAssigned"))
        return ids.canFind(id.isAssigned ? id.value : "");
    else
        return ids.canFind(id.value);
}

///
unittest {
    ApplicationId[] appIds = toApplicationId(["1", "2", "3"]);
    assert(hasId(appIds, serviceIdFromText!ApplicationId("1")));
    assert(!hasId(appIds, serviceIdFromText!ApplicationId("4")));
}