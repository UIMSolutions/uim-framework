/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.strings.lower;

// Compatibility facade; Foundation owns the implementation.
public import uim.foundation.strings.lower : lower;

@safe:
unittest {
  auto result = lower(["Hello World", "FOO bar", "MiXeD CaSe"]);
  assert(result.length == 3);
  assert(result[0] == "hello world");
  assert(result[1] == "foo bar");     
  assert(result[2] == "mixed case");
}

unittest {
  assert(lower("Hello World") == "hello world");
  assert(lower("FOO bar") == "foo bar");
  assert(lower("MiXeD CaSe") == "mixed case");
}

unittest {
  assert(lower("GRÖSSE") == "grösse");
  assert(lower(cast(string[]) null).length == 0);
}
