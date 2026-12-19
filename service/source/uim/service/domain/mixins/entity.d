/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.domain.mixins.entity;

import uim.service;

mixin template EntityMixin(Tid) {
    Tid id;
    SysTime createdAt;
    UserId createdBy;

    SysTime updatedAt;
    UserId updatedBy;

    Json entityToJson() const {
        return entityToJson(Json.emptyObject);
    }

    Json entityToJson(Json json) const {
        if (!json.isObject) {
            throw new JSONException("Expected JSON object for entity");
        }

        json["id"] = serviceEntityIdToJson(id);
        json["createdAt"] = createdAt.toJson;
        json["createdBy"] = createdBy.toJson;
        json["updatedAt"] = updatedAt.toJson;
        json["updatedBy"] = updatedBy.toJson;
        return json;
    }
}

auto entityFromJson(T)(T entity, Json json) {
    if (!json.isObject)
        throw new JSONException("Expected JSON object for entity");
    entity.id = serviceEntityIdFromJson!(typeof(entity.id))(json);
    entity.createdAt = SysTime.fromISOExtString(json.getString("createdAt"));
    entity.createdBy = serviceIdFromText!UserId(json.getString("createdBy"));
    entity.updatedAt = SysTime.fromISOExtString(json.getString("updatedAt"));
    entity.updatedBy = serviceIdFromText!UserId(json.getString("updatedBy"));
    return entity;
}


version (unittest) {
    private struct IdentifierEntityFixture(Id) {
        mixin EntityMixin!Id;
    }

    private auto entityFixture(Id)(Id id) {
        IdentifierEntityFixture!Id entity;
        entity.id = id;
        entity.createdAt = SysTime.fromISOExtString("2026-12-19T00:00:00Z");
        entity.updatedAt = entity.createdAt;
        entity.createdBy = serviceIdFromText!UserId("0007");
        entity.updatedBy = serviceIdFromText!UserId("");
        return entity;
    }
}

@safe unittest {
    import std.exception : assertThrown;
    import uim.foundation.core.datatypes.identifiers.typed :
        StringId, LongId, ULongId, UuidId;

    alias MaterialId = StringId!"Material";
    alias RecordId = LongId!"Record";
    alias CounterId = ULongId!"Counter";
    alias EventId = UuidId!"Event";

    auto text = entityFixture(MaterialId.fromValue("000123"));
    auto wire = text.entityToJson();
    assert(wire["id"] == Json("000123"));
    auto restored = typeof(text).init.entityFromJson(wire);
    assert(restored.id == text.id);
    assert(restored.createdBy == text.createdBy);
    assert(!restored.updatedBy.isAssigned);
    assert(restored.createdAt == text.createdAt);
    wire["id"] = Json("");
    assert(!typeof(text).init.entityFromJson(wire).id.isAssigned);
    wire["id"] = Json(null);
    assert(!typeof(text).init.entityFromJson(wire).id.isAssigned);

    auto number = entityFixture(RecordId.fromValue(0));
    auto numberWire = number.entityToJson();
    assert(numberWire["id"] == Json(0));
    auto restoredNumber = typeof(number).init.entityFromJson(numberWire);
    assert(restoredNumber.id.isAssigned && restoredNumber.id.value == 0);
    number.id = RecordId.fromValue(-42);
    assert(typeof(number).init.entityFromJson(number.entityToJson()).id == number.id);
    numberWire["id"] = Json("42");
    assertThrown(typeof(number).init.entityFromJson(numberWire));
    numberWire["id"] = Json(42.0);
    assertThrown(typeof(number).init.entityFromJson(numberWire));

    auto big = entityFixture(CounterId.fromValue(ulong.max));
    auto bigWire = parseJsonString(big.entityToJson().toString());
    assert(bigWire["id"].toString() == "18446744073709551615");
    assert(typeof(big).init.entityFromJson(bigWire).id == big.id);

    auto event = entityFixture(EventId.parse("12345678-1234-1234-1234-123456789abc"));
    auto eventWire = event.entityToJson();
    assert(eventWire["id"] == Json("12345678-1234-1234-1234-123456789abc"));
    assert(typeof(event).init.entityFromJson(eventWire).id == event.id);
    eventWire["id"] = Json("00000000-0000-0000-0000-000000000000");
    assertThrown(typeof(event).init.entityFromJson(eventWire));

    auto raw = entityFixture(UUID("12345678-1234-1234-1234-123456789abc"));
    assert(typeof(raw).init.entityFromJson(raw.entityToJson()).id == raw.id);
    assertThrown(typeof(text).init.entityFromJson(Json.emptyArray));

    auto rawNumber = entityFixture(0L);
    assert(typeof(rawNumber).init.entityFromJson(rawNumber.entityToJson()).id == 0L);
    auto rawBig = entityFixture(ulong.max);
    auto rawBigWire = parseJsonString(rawBig.entityToJson().toString());
    assert(rawBigWire["id"].toString() == "18446744073709551615");
    assert(typeof(rawBig).init.entityFromJson(rawBigWire).id == ulong.max);

    // The new Foundation version rejects invalid mutation without losing a value.
    assertThrown(text.id.value(""));
    assert(text.id.value == "000123");
    assertThrown(event.id.value(UUID.init));
    assert(event.id.isAssigned);
    text.id = MaterialId.init;
    assert(!text.id.isAssigned);
}
