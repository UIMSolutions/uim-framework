// Copyright (c) 2018-2026 Ozan Nurettin Süel.
// SPDX-License-Identifier: Apache-2.0
module uim.core.datatypes.strings.foundationcompat;

import uim.foundation.strings : NameStyle, tryFormatName;

/// Conservative subset: lowercase ASCII words separated by a single
/// underscore, hyphen or space. No leading/trailing separators or digits.
/// Outside this subset legacy callers must retain their original semantics.
package bool tryLegacyName(string input, NameStyle style, out string output) @safe {
    output = null;
    bool needLetter = true;
    foreach (char c; input) {
        if (c >= 'a' && c <= 'z') {
            needLetter = false;
        } else if (c == '_' || c == '-' || c == ' ') {
            if (needLetter) return false;
            needLetter = true;
        } else {
            return false;
        }
    }
    if (needLetter) return false;
    return tryFormatName(input, style, output);
}

@safe unittest {
    string output;
    assert(tryLegacyName("hello-world", NameStyle.camel, output) && output == "helloWorld");
    foreach (input; ["", "HTTPServerID", "hello__world", "_hello", "hello_", "a2", "Größe", "a.b", "a\tb"])
        assert(!tryLegacyName(input, NameStyle.camel, output) && output is null);
}
