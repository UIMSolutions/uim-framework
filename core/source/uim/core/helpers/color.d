module uim.core.helpers.color;

// Foundation owns the shared algorithms. Retain the legacy clamp contract
// until NaN behavior is explicitly migrated.
import std.algorithm : clamp;
public import uim.foundation.types.colors.common :
    isColorFloat, inUnitRange, almostEqual, max3, min3,
    normalizeHex, parseHexByte, hexValue;

@safe:
T clamp01(T)(const T value) pure nothrow if (isColorFloat!T) {
    return clamp(value, cast(T) 0, cast(T) 1);
}

unittest {
    import std.exception : assertThrown;
    assert(normalizeHex("#aBcD") == "aaBBccDD");
    assert(parseHexByte("aF") == 175);
    assert(hexValue('A') == 10);
    assertThrown(normalizeHex("#GGG"));
    assert(clamp01(-1.0) == 0);
    assert(clamp01(2.0) == 1);
}
