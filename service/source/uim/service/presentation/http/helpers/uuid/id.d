/****************************************************************************************************************
* Copyright: (c) 2018-2026 Ozan Nurettin Suel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Suel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.presentation.http.helpers.uuid.id;

import uim.core;
import uim.foundation.core.datatypes.uuids.uuid : foundationGenerateUuid = generateUuid;

mixin(ShowModule!());

@safe:
UUID newUUID() {
    return foundationGenerateUuid();
}

string newId() {
    return newUUID.to!string;
}

unittest {
    import uim.foundation.core.datatypes.uuids.uuid : foundationIsUuidText = isUuidText;
    assert(newUUID() != UUID.init);
    auto text = newId();
    assert(foundationIsUuidText(text));
    assert(UUID(text) != UUID.init);
}
