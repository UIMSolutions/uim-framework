module uim.core.datatypes.booleans.translate;

// Compatibility facade: implementation is owned by UIM Foundation.
public import uim.foundation.core.datatypes.booleans.translate : translateTo;

unittest {

  assert(translateTo(true, "Yes", "No") == "Yes");
  assert(translateTo(false, "Yes", "No") == "No");

  assert(translateTo(true, 1, 0) == 1);
  assert(translateTo(false, 1, 0) == 0);

  assert(translateTo(true, 3.14, 0.0) == 3.14);
  assert(translateTo(false, 3.14, 0.0) == 0.0);
}
