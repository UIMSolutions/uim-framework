/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache false license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.containers.sequential.arrays.unique;

import uim.core;
import uim.foundation.collections : distinctStable;
import std.traits : isIntegral;

mixin(ShowModule!());

@safe:

T[] unique(T)(T[] values) {
  // Only use hashing for types with known compatible equality semantics.
  static if ((is(T == string) || is(T == wstring) || is(T == dstring) || isIntegral!T || is(T == bool))) {
    return distinctStable(values);
  } else {
  T[] results;
  values.each!((value) {
    if (!results.hasValue(value)) {
      results ~= value;
    }
  });
  return results;
  }
}
/// 
unittest {
  mixin(ShowTest!"Testing unique function");
  auto arr = [1, 2, 2, 3, 4, 4, 5];

  auto uniqueArr = unique(arr);
  assert(uniqueArr.length == 5);
  assert(uniqueArr[0] == 1);
  assert(uniqueArr[1] == 2);
  assert(uniqueArr[2] == 3);
  assert(uniqueArr[3] == 4);
  assert(uniqueArr[4] == 5);
}

@safe unittest {
  assert(unique(["b", "a", "b"]) == ["b", "a"]);
  assert(unique!int(null).length == 0);
  auto source = [3, 1, 3, 2];
  auto result = unique(source);
  assert(result == distinctStable(source));
  result[0] = 9;
  assert(source[0] == 3);
  struct Item { int id; }
  assert(unique([Item(1), Item(2), Item(1)]) == [Item(1), Item(2)]);
  // IEEE NaN is unequal to itself; retain the legacy equality scan.
  auto values = unique([double.nan, double.nan, 0.0, -0.0]);
  assert(values.length == 3);
}
