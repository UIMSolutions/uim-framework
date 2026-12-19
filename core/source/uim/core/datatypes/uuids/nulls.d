/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.uuids.nulls;

import std.uuid : UUID;
public import uim.foundation.core.datatypes.uuids.nulls : NULLID, NULLUUID, isNullUUID, isNull, isUUID;

@safe:
// Preserve the legacy UUID-specific template overload.
V Null(V : UUID)() {
  return NULLUUID;
}

unittest {
  assert(Null!UUID() == NULLUUID);
  assert(isUUID(" 00000000-0000-0000-0000-000000000000 "));
  assert(!isUUID(" 00000000-0000-0000-0000-000000000000 ", false));
  assert(isUUID("ABCDEF12-3456-7890-ABCD-EF1234567890", false));
  assert(!isUUID("abcdef12_3456-7890-abcd-ef1234567890"));
  assert(isNull(NULLUUID) && isNullUUID(NULLUUID));
  assert(!isNullUUID(UUID("abcdef12-3456-7890-abcd-ef1234567890")));
}
