/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.uuids.convert;

import uim.core;
import uim.foundation.core : compactUuid;

mixin(ShowModule!());

@safe:

string[] toString(UUID[] ids) {
  auto result = new string[ids.length];
  foreach (i, id; ids)
    result[i] = id.toString;
  return result;
}

unittest {
  /// TODO
}

string[] toStringCompact(UUID[] ids) {
  auto result = new string[ids.length];
  foreach (i, id; ids)
    result[i] = id.toStringCompact;
  return result;
}

string toStringCompact(UUID id) {
  return compactUuid(id);
}

unittest {
  /// TODO
}

UUID[] toUUID(string[] ids) {
  auto result = new UUID[ids.length];
  foreach (i, id; ids)
    result[i] = toUUID(id);
  return result;
}

UUID toUUID(string id) {
  import std.string;

  // TODO strip quotes
  // if ((id.indexOf("'") == 0) || (id.indexOf(`"`) == 0)) 

  return UUID(id.strip);
}
///
unittest {
  /// TODO
}

/** 
UUID toUUID(string key, Json json) {
  return json.isObject
    ? UUID(json.getString(key)) : UUID();
}


UUID toUUID(Json value) {
  return value.isString
    ? UUID(value.getString) : UUID();
}

unittest {
  assert(toUUID(Json()) == UUID());
  assert(toUUID(Json("00000000-0000-0000-0000-000000000000")) == UUID());

  auto id = randomUUID;
  assert(Json(id.toString).toUUID == id);
}
**/ 

unittest {
  auto id = UUID("abcdef12-3456-7890-abcd-ef1234567890");
  assert(toStringCompact(id) == "abcdef1234567890abcdef1234567890");
  assert(toStringCompact([id, UUID()]) == ["abcdef1234567890abcdef1234567890", "00000000000000000000000000000000"]);
}
