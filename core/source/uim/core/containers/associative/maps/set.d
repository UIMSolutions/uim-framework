/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.containers.associative.maps.set;

import uim.core;
import foundation = uim.foundation.collections.maps.set;

mixin(ShowModule!());

@safe:

V[K] setValue(K, V)(V[K] map, K key, V value) {
  return foundation.setValue(map, key, value);
}

@safe unittest {
  auto original = ["a": 1];
  auto changed = setValue(original, "a", 0);
  assert(original["a"] == 1 && changed["a"] == 0);
  assert(setValue(cast(int[string]) null, "new", 1) == ["new": 1]);
}
