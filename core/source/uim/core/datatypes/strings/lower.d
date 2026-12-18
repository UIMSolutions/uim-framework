/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.strings.lower;

import uim.core;
import foundationStrings = uim.foundation.strings.lower;

mixin(ShowModule!());

@safe:

/** 
  * Converts all characters in the given texts to lower case.
  *
  * Params:
  *   texts = The texts to convert to lower case.
  *
  * Returns:
  *   An array of texts converted to lower case.
  */
string[] lower(string[] texts) {
  return foundationStrings.lower(texts);
}
///
unittest {
  auto result = lower(["Hello World", "FOO bar", "MiXeD CaSe"]);
  assert(result.length == 3);
  assert(result[0] == "hello world");
  assert(result[1] == "foo bar");     
  assert(result[2] == "mixed case");
}

/** 
  * Converts all characters in the given text to lower case.
  *
  * Params:
  *   text = The text to convert to lower case.
  *
  * Returns:
  *   The text converted to lower case.
  */
string lower(string text) {
  return foundationStrings.lower(text);
}
///
unittest {
  assert(lower("Hello World") == "hello world");
  assert(lower("FOO bar") == "foo bar");
  assert(lower("MiXeD CaSe") == "mixed case");
}

unittest {
  assert(lower("GRÖSSE") == "grösse");
  assert(lower(cast(string[]) null).length == 0);
  assert(lower(["Ä", "", "Ö"]) == ["ä", "", "ö"]);
}
