// Copyright (c) 2018-2026 Ozan Nurettin Süel.
// SPDX-License-Identifier: Apache-2.0
module uim.core.enumerations.foundationcompat;

public import uim.foundation.core : EnumMemberInfo, enumMemberInfo,
    isDeclaredEnumValue, tryEnumName, tryParseEnumName, parseEnumName,
    tryEnumWire, tryParseEnumWire;

/// Legacy service enum-name matching: no trimming, Unicode case folding
/// via the existing toLower operation, first declared match wins.
/// Does not accept serialized wire values unless also a declared name.
E parseLegacyEnumName(E)(string text, E fallback, bool ignoreCase = true) @safe
if (is(E == enum)) {
    import std.uni : toLower;
    auto key = ignoreCase ? text.toLower() : text;
    static foreach (name; __traits(allMembers, E)) {
        static if (is(typeof(__traits(getMember, E, name)) == E)) {
            if (key == (ignoreCase ? name.toLower() : name))
                return __traits(getMember, E, name);
        }
    }
    return fallback;
}

@safe unittest {
    enum Status : int { pending = 1, ready = 7, aliasReady = 7, version_ = 9 }
    auto members = enumMemberInfo!Status();
    assert(members.length == 4 && members[2].name == "aliasReady");
    string name;
    assert(tryEnumName(Status.aliasReady, name) && name == "ready");
    assert(tryEnumName(Status.version_, name) && name == "version_");
    assert(!tryEnumName(cast(Status)2, name) && name is null);
    assert(!isDeclaredEnumValue(cast(Status)2));
    assert(parseLegacyEnumName("ALIASREADY", Status.pending) == Status.ready);
    assert(parseLegacyEnumName(" READY ", Status.pending) == Status.pending);
    assert(parseLegacyEnumName("READY", Status.pending, false) == Status.pending);
    assert(parseLegacyEnumName("version_", Status.pending) == Status.version_);
    assert(parseLegacyEnumName("version", Status.pending) == Status.pending);
    assert(parseEnumName(" READY ", Status.pending) == Status.ready);
    enum Label : string { open = "offen", restricted = "VS-NfD", secret = "geheim" }
    Label label;
    assert(tryParseEnumWire("VS-NfD", label) && label == Label.restricted);
    assert(!tryParseEnumWire("vs-nfd", label));
    assert(!tryParseEnumWire(" VS-NfD ", label));
    assert(tryEnumWire(Label.secret, name) && name == "geheim");
    assert(parseLegacyEnumName("restricted", Label.open) == Label.restricted);
    assert(parseLegacyEnumName("VS-NfD", Label.open) == Label.open);
    enum UnicodeName { größe, other }
    assert(parseLegacyEnumName("GRÖßE", UnicodeName.other) == UnicodeName.größe);
}
