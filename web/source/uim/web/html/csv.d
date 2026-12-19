/****************************************************************************************************************
* Copyright: © 2018-2025 Ozan Nurettin Süel (aka UIManufaktur)                                                  *
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.         *
* Authors: Ozan Nurettin Süel (aka UIManufaktur)                                                                *
*****************************************************************************************************************/
module uim.web.html.csv;

import std.csv : csvReader;
import std.array : array;
import uim.web.html.tables : htmlTable;

/// Render CSV as an escaped HTML table using Phobos parsing and the existing table builder.
/// The first record is the header by default. Malformed CSV is rejected by std.csv.
/// A custom delimiter permits e.g. semicolon-separated exports.
string csvToHtmlTable(string input, bool firstRowIsHeader = true, char delimiter = ',') {
    auto result = htmlTable();
    if (input.length == 0)
        return result.toString;
    bool first = true;
    foreach (record; csvReader(input, delimiter)) {
        auto cells = record.array;
        if (first && firstRowIsHeader)
            result.header(cells);
        else
            result.row(cells);
        first = false;
    }
    return result.toString;
}

unittest {
    import std.algorithm.searching : canFind;
    import std.exception : assertThrown;
    assert(csvToHtmlTable("Name,Age\nAlice,30") ==
        "<table><thead><tr><th>Name</th><th>Age</th></tr></thead><tbody><tr><td>Alice</td><td>30</td></tr></tbody></table>");
    auto escaped = csvToHtmlTable("Name,Notes\n\"A,B\",\"<x>&\"");
    assert(escaped.canFind("<td>A,B</td><td>&lt;x&gt;&amp;</td>"));
    assert(csvToHtmlTable("A;B\n1;2", false, ';').canFind("<tr><td>A</td><td>B</td></tr>"));
    assert(csvToHtmlTable("").canFind("<tbody></tbody>"));
    assertThrown(csvToHtmlTable("X\n\"unterminated"));
}
