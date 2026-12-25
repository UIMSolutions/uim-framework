/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.containers.sequential.arrays.deduplicate;

import uim.core;
import foundation = uim.foundation.collections.arrays.deduplicate;

mixin(ShowModule!());
@safe:

auto deduplicate(T)(T[] arr) {
  return foundation.deduplicate(arr);
}
@safe unittest {
  assert(deduplicate([1, 1, 2, 1, 1]) == [1, 2, 1]);
  assert(deduplicate!int(null).length == 0);
}
