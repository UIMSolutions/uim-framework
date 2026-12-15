/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.containers.sequential.arrays.positions;

import uim.core;
import uim.foundation.collections : indexPositions;

mixin(ShowModule!());

@safe:
// #region positions
// Creates a associative array with all positions of a value in an array
size_t[][T] positions(T)(T[] list) {
  return indexPositions(list);
}

unittest {
  // Test with an empty array
  assert(positions!int(null) == null);

  // Test with a single element array
  assert(positions([1]) == [1: [size_t(0)]]);

  // Test with repeated elements
  assert(positions([1, 1]) == [1: [size_t(0), size_t(1)]]);

  // Test with multiple distinct elements
  assert(positions([1, 2]) == [1: [size_t(0)], 2: [size_t(1)]]);

  // Test with mixed repeated and distinct elements
  assert(positions([1, 2, 1, 3, 2]) == [1: [size_t(0), size_t(2)], 2: [size_t(1), size_t(4)], 3: [size_t(3)]]);

  // Test with strings
  assert(positions(["a", "b", "a", "c", "b"]) == [
      "a": [size_t(0), size_t(2)],
      "b": [size_t(1), size_t(4)],
      "c": [size_t(3)]
    ]);

  // Test with an array of characters
  assert(positions(['a', 'b', 'a', 'c', 'b']) == [
      'a': [size_t(0), size_t(2)],
      'b': [size_t(1), size_t(4)],
      'c': [size_t(3)]
    ]);

  // Test with floating-point numbers
  assert(positions([1.1, 2.2, 1.1, 3.3]) == [
      1.1: [size_t(0), size_t(2)],
      2.2: [size_t(1)],
      3.3: [size_t(3)]
    ]);
}
// #endregion positions

unittest {
  auto input = [3, 1, 3, 2, 1];
  assert(positions(input) == indexPositions(input));
  assert(positions!int(null) == null);
}
