/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.containers.associative.maps.has;

import uim.core;
import foundation = uim.foundation.collections.maps.has;

mixin(ShowModule!());

@safe:

/// Tests actual map values, not the key/value tuple returned by byKeyValue.
bool hasValue(K, V)(V[K] map, V value) {
  return foundation.hasValue(map, value);
}

@safe unittest {
  int[string] empty;
  assert(!hasValue(empty, 0));
  auto items = ["a": 0, "b": 2, "c": 2];
  assert(hasValue(items, 0) && hasValue(items, 2));
  assert(!hasValue(items, 1));
  assert(!hasValue(["x": double.nan], double.nan));
  string[string] nullable = ["present": cast(string)null];
  assert(hasValue(nullable, cast(string)null));
}
