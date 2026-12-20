/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.service.mixins.entities.tenant;

import uim.service;

mixin(ShowModule!());

@safe:

mixin template TenantEntity(TId) {
  TenantId tenantId; // required for multi-tenancy support
  TId id; // unique identifier for the entity
  
  UserId createdBy; // user who created the entity
  SysTime createdAt; // timestamp of when the entity was created
  UserId updatedBy; // user who last updated the entity
  SysTime updatedAt; // timestamp of when the entity was last updated

  /// Text/UUID IDs retain automatic generation; typed numeric IDs remain
  /// unassigned until the caller or storage supplies their actual value.
  this(TenantId tenantId) {
    this(tenantId, serviceInitialEntityId!TId());
  }

  this(TenantId tenantId, TId id) {
    this.tenantId = tenantId;
    this.id = id;
    this.createdAt = currentTime();
    this.updatedAt = createdAt;
  }

  this(TenantId tenantId, TId id, UserId byUser) {
    this(tenantId, id);
    this.createdBy = byUser;
    this.updatedBy = byUser;
  }

  // Helper method to check if the entity is new (i.e. has no ID assigned yet)
  bool isNull() const {
    return serviceEntityIdIsUnassigned(id);
  }

  // void initEntity() {
  //   this.id = randomUUID().toString;
  //   this.createdAt = currentTime();
  //   this.updatedAt = createdAt;
  // }

  // void initEntity(TenantId tenantId) {
  //   this.id = randomUUID().toString;
  //   this.tenantId = tenantId;
  //   this.createdAt = currentTime();
  //   this.updatedAt = createdAt;
  // }

  // void initEntity(TenantId tenantId, TId id) {
  //   initEntity(tenantId);
  //   this.id = id;
  // }

  // void initEntity(TenantId tenantId, TId id, UserId byUser) {
  //   initEntity(tenantId, id);
  //   this.createdBy = byUser;
  //   this.updatedBy = this.createdBy;
  // }

  // Call this method when creating a new entity to initialize ID, tenantId, and timestamps
  void createEntity(TenantId tenantId) {
    id = serviceInitialEntityId!TId();
    this.tenantId = tenantId;
    createdAt = currentTime();
    updatedAt = createdAt;
  }

  // Call this method when updating an existing entity to update timestamps
  void update() {
    updatedAt = currentTime();
  }

  void update(UserId updateUser) {
    updatedAt = currentTime();
    updatedBy = updateUser;
  }

  // Convert the entity to a JSON object, excluding internal fields like createdBy/createdAt
  Json entityToJson() const {
    return Json.emptyObject
      .set("id", serviceEntityIdToJson(id))
      .set("tenantId", tenantId)
      .set("createdBy", createdBy)
      .set("createdAt", createdAt)
      .set("updatedBy", updatedBy)
      .set("updatedAt", updatedAt);
  }

  Json entityFromJson(Json json) {
    if (!json.isObject) {
      throw new JSONException("Expected JSON object for TenantEntity");
    }
    id = serviceEntityIdFromJson!TId(json);
    tenantId = serviceIdFromText!TenantId(json.getString("tenantId"));
    createdBy = serviceIdFromText!UserId(json.getString("createdBy"));
    createdAt = SysTime.fromISOExtString(json.getString("createdAt"));
    updatedBy = serviceIdFromText!UserId(json.getString("updatedBy"));
    updatedAt = SysTime.fromISOExtString(json.getString("updatedAt"));
    return json;
  }

  // bool opEquals(ref const TId) const {
  //   return this.id == id;
  // }

  //    bool opEquals(string anId) const {
  //        return this.id.value == anId;
  //    }


}
// Module-level fixtures have no captured unittest frame. The shared ID
// boundary instantiates templates in a different module.
version (unittest) {
  private struct LegacyTenantTestId {
    mixin(IdStringTemplate);
  }

  private struct LegacyTenantTestEntity {
    mixin TenantEntity!LegacyTenantTestId;

    string name;
    string description;
  }
}

///
unittest {
  auto tenantId = serviceIdFromText!TenantId("tenant1");
  auto entity = LegacyTenantTestEntity(tenantId);
  entity.id = LegacyTenantTestId("entity1");
  entity.createdBy = serviceIdFromText!UserId("user1");
  entity.updatedBy = serviceIdFromText!UserId("user1");
  entity.name = "Test Entity";
  entity.description = "This is a test entity.";

  auto createdAt = entity.createdAt;
  auto updatedAt = entity.updatedAt;

  assert(entity.id.value == "entity1");
  assert(entity.tenantId == tenantId);
  assert(entity.createdBy.value == "user1");
  assert(entity.updatedBy.value == "user1");
  assert(entity.name == "Test Entity");
  assert(entity.description == "This is a test entity.");

  auto json = entity.entityToJson();
  assert(json.getString("id") == "entity1");
  assert(json.getString("tenantId") == "tenant1");
  assert(json.getString("createdBy") == "user1");
  assert(json.getString("createdAt") == createdAt.toUTC().toISOExtString());
  assert(json.getString("updatedBy") == "user1");
  assert(json.getString("updatedAt") == updatedAt.toUTC().toISOExtString());

  auto restored = LegacyTenantTestEntity.init;
  restored.entityFromJson(json);
  assert(restored.id.value == "entity1");
  assert(restored.tenantId == tenantId);
  assert(restored.createdBy.value == "user1");
}

version (unittest) {
  private struct TenantIdentifierFixture(T) {
    mixin TenantEntity!T;
  }
}

@safe unittest {
  import std.exception : assertThrown;
  import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId, ULongId, UuidId;
  import std.uuid : UUID;
  alias Text = StringId!"LegacyMaterial";
  alias Record = LongId!"LegacyRecord";
  alias Counter = ULongId!"LegacyCounter";
  alias Event = UuidId!"LegacyEvent";

  auto tenantKey = serviceIdFromText!TenantId("tenant-0001");
  auto userKey = serviceIdFromText!UserId("0007");
  auto text = TenantIdentifierFixture!Text(tenantKey, Text.fromValue("000123"), userKey);
  auto textJson = text.entityToJson();
  assert(textJson["id"] == Json("000123"));
  auto restoredText = typeof(text).init;
  restoredText.entityFromJson(textJson);
  assert(restoredText.id == text.id && restoredText.tenantId == tenantKey);
  assert(restoredText.createdBy == userKey);
  textJson["id"] = Json("");
  restoredText.entityFromJson(textJson);
  assert(restoredText.isNull);

  auto pending = TenantIdentifierFixture!Record(tenantKey);
  assert(pending.isNull);
  auto zero = TenantIdentifierFixture!Record(tenantKey, Record.fromValue(0));
  assert(!zero.isNull);
  auto zeroJson = zero.entityToJson();
  assert(zeroJson["id"] == Json(0));
  auto restoredZero = typeof(zero).init;
  restoredZero.entityFromJson(zeroJson);
  assert(restoredZero.id.isAssigned && restoredZero.id.value == 0);
  zeroJson["id"] = Json("0");
  assertThrown(restoredZero.entityFromJson(zeroJson));
  assert(restoredZero.id.value == 0);
  zero.createEntity(tenantKey);
  assert(zero.isNull);

  auto counter = TenantIdentifierFixture!Counter(tenantKey, Counter.fromValue(ulong.max));
  auto counterJson = parseJsonString(counter.entityToJson().toString());
  assert(counterJson["id"].toString() == "18446744073709551615");
  auto restoredCounter = typeof(counter).init;
  restoredCounter.entityFromJson(counterJson);
  assert(restoredCounter.id == counter.id);

  auto event = TenantIdentifierFixture!Event(tenantKey);
  assert(event.id.isAssigned);
  auto eventJson = event.entityToJson();
  auto restoredEvent = typeof(event).init;
  restoredEvent.entityFromJson(eventJson);
  assert(restoredEvent.id == event.id);
  eventJson["id"] = Json("00000000-0000-0000-0000-000000000000");
  assertThrown(restoredEvent.entityFromJson(eventJson));

  auto rawNumber = TenantIdentifierFixture!long(tenantKey, 0L);
  assert(!rawNumber.isNull);
  auto rawJson = rawNumber.entityToJson();
  auto restoredRaw = typeof(rawNumber).init;
  restoredRaw.entityFromJson(rawJson);
  assert(restoredRaw.id == 0 && !restoredRaw.isNull);
  assertThrown(TenantIdentifierFixture!long(tenantKey));
  auto rawBig = TenantIdentifierFixture!ulong(tenantKey, ulong.max);
  auto rawBigJson = parseJsonString(rawBig.entityToJson().toString());
  assert(rawBigJson["id"].toString() == "18446744073709551615");
  auto restoredRawBig = typeof(rawBig).init;
  restoredRawBig.entityFromJson(rawBigJson);
  assert(restoredRawBig.id == ulong.max);

  auto rawUuid = TenantIdentifierFixture!UUID(tenantKey);
  assert(rawUuid.id != UUID.init);
  auto restoredUuid = typeof(rawUuid).init;
  restoredUuid.entityFromJson(rawUuid.entityToJson());
  assert(restoredUuid.id == rawUuid.id);
}
