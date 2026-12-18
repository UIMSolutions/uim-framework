/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.strings.delimit;

// Compatibility facade; Foundation owns the implementation.
public import uim.foundation.strings.delimit : delimit;

@safe:
unittest {
  auto result = delimit(["hello-world", "foo bar"], "_");
  assert(result.length == 2);
  assert(result[0] == "hello_world");
  assert(result[1] == "foo_bar");
}

unittest {
  assert(delimit("hello-world", "_") == "hello_world");
  assert(delimit("foo bar", "-") == "foo-bar");
}

unittest {
  assert(delimit("A-- B", "::") == "A::::::B");
  assert(delimit("A-B", " ") == "A B");
}
