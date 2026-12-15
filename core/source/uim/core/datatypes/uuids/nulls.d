/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.uuids.nulls;

import uim.core;
import uim.foundation.core : isUuidText, isNilUuid;

mixin(ShowModule!());

@safe:

/// Checks if the given UUID is a null UUID (all zeros).
bool isNullUUID(UUID uuid) {
  return isNilUuid(uuid);
}
///
unittest {
  mixin(ShowTest!"Testing isNullUUID for UUID");
    
  assert(isNullUUID(UUID()));
  assert(!isNullUUID(randomUUID));
}

enum NULLID = "00000000-0000-0000-0000-000000000000";
enum NULLUUID = UUID(NULLID);

V Null(V : UUID)() {
  return NULLUUID;
}

bool isNull(UUID id) {
  return isNilUuid(id);
}

bool isUUID(string uuid, bool stripInput = true) {
  return isUuidText(stripInput ? uuid.strip : uuid);
}

unittest {
  assert(isUUID(randomUUID.toString));
  assert(!isUUID(randomUUID.toString[0 .. 4]));
}


unittest {
  assert(isUUID(" 00000000-0000-0000-0000-000000000000 "));
  assert(!isUUID(" 00000000-0000-0000-0000-000000000000 ", false));
  assert(isUUID("ABCDEF12-3456-7890-ABCD-EF1234567890", false));
  assert(!isUUID("abcdef12_3456-7890-abcd-ef1234567890"));
  assert(isNull(NULLUUID) && isNullUUID(NULLUUID));
}
