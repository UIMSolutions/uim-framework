/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*) 
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file. 
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.strings.delimit;

import uim.core;
import foundationStrings = uim.foundation.strings.delimit;

mixin(ShowModule!());

@safe:

/**
  Converts dashes and spaces to the specified delimiter in the given text(s).
  
  Params:
      texts = The text(s) to convert.
      delimiter = The delimiter to use (default is underscore).
  
  Returns:
      The converted text(s) with the specified delimiter.
  */
string[] delimit(string[] texts, string delimiter = "_") pure {
  return foundationStrings.delimit(texts, delimiter);
}
///
unittest {
  auto result = delimit(["hello-world", "foo bar"], "_");
  assert(result.length == 2);
  assert(result[0] == "hello_world");
  assert(result[1] == "foo_bar");
}

/** 
  Converts dashes and spaces to the specified delimiter in the given text.
  
  Params:
      text = The text to convert.
      delimiter = The delimiter to use (default is underscore).
  
  Returns:
      The converted text with the specified delimiter.
  */
string delimit(string text, string delimiter = "_") pure {
  return foundationStrings.delimit(text, delimiter);
}
///
unittest {
  assert(delimit("hello-world", "_") == "hello_world");
  assert(delimit("foo bar", "-") == "foo-bar");
}

@safe unittest {
  assert(delimit("A-- B", "::") == "A::::::B");
  assert(delimit("A-B", " ") == "A B");
  assert(delimit(cast(string[]) null).length == 0);
  assert(delimit("", "_") == "");
}
