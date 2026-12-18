/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.strings.capitalize;

// Compatibility facade; Foundation owns the implementation.
public import uim.foundation.strings.capitalize : capitalize;

@safe:
unittest {
  auto result = capitalize(["hello", "world", "uim"]);
  assert(result.length == 3);
  assert(result[0] == "Hello");
  assert(result[1] == "World");
  assert(result[2] == "Uim");
}

unittest {
  assert(capitalize(cast(string[]) null).length == 0);
  assert(capitalize(["", "alpha"]) == ["", "Alpha"]);
}
