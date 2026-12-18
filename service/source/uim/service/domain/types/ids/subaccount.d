/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.subaccount;

import uim.foundation.core.datatypes.identifiers.typed;
import uim.service;
public import uim.core.datatypes.jsons.convert : toJson;

mixin(ShowModule!());

@safe:


alias SubaccountId = StringId!"Subaccount";

SubaccountId[] toSubaccountId(string[] ids)
    => ids.map!(text => serviceIdFromText!SubaccountId(text)).array;

string[] toString(SubaccountId[] ids)
    => ids.map!(id => id.isAssigned ? id.value : "").array;

///
unittest {
    SubaccountId[] appIds = toSubaccountId(["1", "2", "3"]);
    assert(hasId(appIds, serviceIdFromText!SubaccountId("1")));
    assert(!hasId(appIds, serviceIdFromText!SubaccountId("4")));
    assert(appIds.hasId(serviceIdFromText!SubaccountId("1")));
    assert(!appIds.hasId(serviceIdFromText!SubaccountId("4")));

    assert(hasId(["1", "2", "3"], serviceIdFromText!SubaccountId("1")));
    assert(!hasId(["1", "2", "3"], serviceIdFromText!SubaccountId("4")));
    assert(["1", "2", "3"].hasId(serviceIdFromText!SubaccountId("1")));
    assert(!["1", "2", "3"].hasId(serviceIdFromText!SubaccountId("4")));
}
