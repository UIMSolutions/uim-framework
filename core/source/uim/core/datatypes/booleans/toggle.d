module uim.core.datatypes.booleans.toggle;

// Compatibility facade: implementation is owned by UIM Foundation.
public import uim.foundation.core.datatypes.booleans.toggle : toggle;

unittest {

  auto boolArray = [true, false, true, true, false];
  auto toggledArray = boolArray.toggle();
  assert(toggledArray.length == boolArray.length);
  assert(toggledArray[0] == false);
  assert(toggledArray[1] == true);
  assert(toggledArray[2] == false);
  assert(toggledArray[3] == false);
  assert(toggledArray[4] == true);

  assert(toggle(true) == false);
  assert(toggle(false) == true);
}
