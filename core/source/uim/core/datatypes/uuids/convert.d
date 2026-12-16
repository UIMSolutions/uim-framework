/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.uuids.convert;

import std.uuid : UUID;
public import uim.foundation.core.datatypes.uuids.convert : toString, toStringCompact, toUUID;

@safe:
unittest {
  auto id = UUID("abcdef12-3456-7890-abcd-ef1234567890");
  assert(toString([id]) == ["abcdef12-3456-7890-abcd-ef1234567890"]);
  assert(toStringCompact(id) == "abcdef1234567890abcdef1234567890");
  assert(toStringCompact([id, UUID()]) == ["abcdef1234567890abcdef1234567890", "00000000000000000000000000000000"]);
  assert(toUUID(" abcdef12-3456-7890-abcd-ef1234567890 ") == id);
  assert(toUUID(["abcdef12-3456-7890-abcd-ef1234567890"]) == [id]);
}
