/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.types.ids.helper;

import uim.service;
import uim.foundation.core.datatypes.identifiers.typed : TypedIdentifier;
import uim.core.datatypes.jsons.convert : fromIdentifierJson, toJson;
import std.traits : isIntegral, isInstanceOf, Unqual;
import std.uuid : UUID, randomUUID;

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

/// JSON boundary shared by current and legacy entity mixins. Preserve absent
/// text as unassigned, use Foundation's strict scalar codec for typed IDs,
/// and use the same checked codec for raw integral keys (including zero).
T serviceEntityIdFromJson(T)(Json json, string key = "id") {
    static if (is(T.Representation == string)) {
        return serviceIdFromText!T(json.getString(key));
    } else static if (isInstanceOf!(TypedIdentifier, T)) {
        return fromIdentifierJson!T(json[key]);
    } else static if (isIntegral!T) {
        alias WireId = TypedIdentifier!("ServiceJsonRaw", T);
        return fromIdentifierJson!WireId(json[key]).value;
    } else static if (is(T == UUID)) {
        return UUID(json.getString(key));
    } else {
        // Preserve the string assignment contract of legacy IdStringTemplate.
        T result;
        result = json.getString(key);
        return result;
    }
}

/// Keep exact unsigned integer wire values; never stringify numeric IDs.
Json serviceEntityIdToJson(T)(const T id) {
    alias R = Unqual!T;
    static if (isIntegral!R) {
        alias WireId = TypedIdentifier!("ServiceJsonRaw", R);
        return WireId.fromValue(cast(R)id).toJson;
    } else {
        return id.toJson;
    }
}

/// Historical automatic IDs for text and UUID representations. Numeric and
/// composite typed IDs are assigned by the caller or persistence layer.
/// A raw integer has no unassigned sentinel; require it explicitly.
T serviceInitialEntityId(T)() {
    static if (is(T.Representation == string)) {
        return serviceIdFromText!T(generateId());
    } else static if (is(T.Representation == UUID)) {
        return T.fromValue(randomUUID());
    } else static if (isInstanceOf!(TypedIdentifier, T)) {
        return T.init;
    } else static if (isIntegral!T) {
        throw new UIMValidationException("Supply an explicit numeric entity ID");
    } else static if (is(T == UUID)) {
        return randomUUID();
    } else static if (is(T == string)) {
        return generateId();
    } else {
        return T(generateId());
    }
}

/// Zero is not a null raw numeric key; use a typed ID for assignment state.
bool serviceEntityIdIsUnassigned(T)(const T id) {
    alias R = Unqual!T;
    static if (__traits(hasMember, R, "isAssigned")) {
        return !id.isAssigned;
    } else static if (isIntegral!R) {
        return false;
    } else static if (is(R == UUID)) {
        return id == UUID.init;
    } else static if (is(R == string)) {
        return id.length == 0;
    } else {
        return id.isNull;
    }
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