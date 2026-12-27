module app;
import uim.core : isUUID, unique, camelize, tryEnumName;
import uim.errors : ErrorCode, ErrorCategory, ErrorInfo, ErrorContext,
    Outcome, ValidationResult, tryValidationError, LegacyErrorMapping,
    tryLegacyError, tryFoundationError, IError;
import uim.foundation.core : isUuidText;
import uim.foundation.collections : distinctStable;
import uim.foundation.strings : NameStyle, tryFormatName;

void main() @safe {
    testFoundationUpgrade();
    testBooleanCompatibility();
    testPublishedCoreImportPaths();
    testOwnershipAdapters();
    testPinnedIdentifierInvariants();
    testGeographicCompatibility();
    immutable id = "550e8400-e29b-41d4-a716-446655440000";
    assert(isUUID(id) && isUuidText(id));
    assert(unique([2, 1, 2]) == distinctStable([2, 1, 2]));
    string name;
    assert(tryFormatName("cloud_platform", NameStyle.camel, name));
    assert(camelize("cloud_platform") == name);
    enum State : int { pending = 1, ready = 7, aliasReady = 7 }
    assert(tryEnumName(State.aliasReady, name) && name == "ready");
    ValidationResult validation;
    validation.addError("required", "id", "Required");
    ErrorInfo info;
    assert(tryValidationError(validation, info, ErrorContext("create", "r1")));
    auto mapping = LegacyErrorMapping(info.code, info.category, 1001);
    IError legacy;
    assert(tryLegacyError(info, mapping, "ERROR", legacy));
    ErrorInfo snapshot;
    assert(tryFoundationError(legacy, mapping, snapshot));
    assert(snapshot.category == ErrorCategory.validation);
    auto result = Outcome!int.err(info);
    assert(result.isErr && result.error().issues.length == 1);
}

@safe void testBooleanCompatibility() {
    import legacy = uim.core.datatypes.booleans;
    import directToggle = uim.core.datatypes.booleans.toggle;
    import directTranslate = uim.core.datatypes.booleans.translate;
    import foundationToggle = uim.foundation.core.datatypes.booleans.toggle;
    import foundationTranslate = uim.foundation.core.datatypes.booleans.translate;
    import uim.core : toggle, translateTo;
    import uim.core.containers.unordered;
    import uim.core.datatypes.bsons;
    import uim.core.datatypes.longs;

    assert(toggle(true) == foundationToggle.toggle(true));
    assert(legacy.toggle([true, false]) == [false, true]);
    assert(directToggle.toggle(false));
    assert(translateTo(false, "yes", "no") == foundationTranslate.translateTo(false, "yes", "no"));
    assert(directTranslate.translateTo(true, 1, 0) == 1);
}

@safe void testFoundationUpgrade() {
    import std.uuid : UUID;
    import oldArrays = uim.foundation.collections.arrays;
    import oldMaps = uim.foundation.collections.maps;
    import foundationStrings = uim.foundation.strings;
    import foundationCore = uim.foundation.core;
    assert(oldArrays.distinctStable([3, 1, 3]) == [3, 1]);
    assert(oldArrays.indexPositions([3, 1, 3])[3] == [size_t(0), size_t(2)]);
    assert(oldMaps.selectKeys(["a": 1, "b": 2], ["a"]) == ["a": 1]);
    assert(foundationCore.isNilUuid(UUID.init));
    assert(foundationCore.compactUuid(UUID.init).length == 32);
    assert(foundationStrings.camelize("HTTPServerID") == camelize("HTTPServerID"));
    assert(foundationStrings.camelize("foo.bar", ".") == camelize("foo.bar", "."));
    assert(foundationStrings.humanize("user_id") == "User");
    import uim.foundation.numerics : approximatelyEqual;
    assert(approximatelyEqual(100, 101, 0, 0.01L));
    assert(!approximatelyEqual(real.infinity, real.infinity, 1));
    enum Wire : string { ready = "R" }
    Wire wire;
    assert(!foundationCore.tryParseEnumWire("r", wire));
    assert(foundationCore.tryParseEnumWire("R", wire));
    enum Keyword { version_ }
    string canonical;
    assert(foundationCore.tryEnumName(Keyword.version_, canonical));
    assert(canonical == "version_");
    assert(foundationCore.enumText(Keyword.version_) == "version");
}

@safe void testOwnershipAdapters() {
    import uim.core.datatypes.strings.upper : upper;
    import uim.core.datatypes.strings.striptext : stripText;
    import uim.core.containers.sequential.arrays.chunks : chunks;
    import uim.core.containers.associative.maps.set : setValue;
    import fs = uim.foundation.strings;
    assert(upper("ä") == fs.upper("ä"));
    assert(stripText("  x ") == fs.stripText("  x "));
    assert(chunks([1, 2, 3], 2) == [[1, 2], [3]]);
    auto items = ["a": 1];
    assert(setValue(items, "a", 2)["a"] == 2 && items["a"] == 1);
}


@safe void testPinnedIdentifierInvariants() {
    import std.uuid : UUID;
    import std.exception : assertThrown;
    import uim.foundation.core.datatypes.identifiers.typed : StringId, LongId, UuidId, TypedIdentifier;
    import uim.foundation.types.images.raster : Raster;
    import uim.foundation.oop.observer : Observer;
    import uim.core.datatypes.jsons.convert : toJson, fromIdentifierJson;

    alias Text = StringId!"Material";
    alias Number = LongId!"Record";
    alias Event = UuidId!"Event";
    auto text = Text.fromValue("000123");
    assertThrown(text.value(""));
    assert(text.value == "000123");
    assert(fromIdentifierJson!Text(toJson(text)) == text);
    text = Text.init;
    assert(!text.isAssigned);

    auto zero = Number.fromValue(0);
    assert(fromIdentifierJson!Number(toJson(zero)).isAssigned);
    auto event = Event.parse("12345678-1234-1234-1234-123456789abc");
    assertThrown(event.value(UUID.init));
    assert(fromIdentifierJson!Event(toJson(event)) == event);

    // ERP composite keys are typed values; no implicit formatting or coercion.
    struct DocumentKey {
        enum isIdentifierKey = true;
        string company;
        ushort year;
        string number;
    }
    alias Document = TypedIdentifier!("Document", DocumentKey);
    auto document = Document.fromValue(DocumentKey("1000", 2026, "000123"));
    assert(document.isAssigned && document.value.number == "000123");
    assert(document != Document.fromValue(DocumentKey("2000", 2026, "000123")));
    static assert(!is(Document == Text));
    assert(!Document.init.isAssigned);

    // Check that the upgraded public modules resolve through Framework's sole
    // Foundation dependency. Foundation's own CI tests their behavior.
    static assert(__traits(hasMember, Raster!int, "fromData"));
    static assert(__traits(hasMember, Observer!int, "subscribeWithPriority"));
}

@safe void testGeographicCompatibility() {
    import oldCoordinate = uim.core.datatypes.geo.coordinate;
    import oldBounds = uim.core.datatypes.geo.bounds;
    import oldCircle = uim.core.datatypes.geo.circle;
    import oldCommon = uim.core.helpers.geo;
    import umbrella = uim.core.datatypes.geo;
    import oldHelpers = uim.core.helpers;
    import rootApi = uim.core;
    import canonicalCoordinate = uim.foundation.types.geographic.coordinate;
    import canonicalBounds = uim.foundation.types.geographic.bounds;
    import canonicalCircle = uim.foundation.types.geographic.circle;
    import canonicalCommon = uim.foundation.types.geographic.common;
    import std.exception : assertThrown;

    static assert(is(oldCoordinate.GeoCoordinateD == canonicalCoordinate.GeoCoordinateD));
    static assert(is(oldCoordinate.GeoCoordinateF == canonicalCoordinate.GeoCoordinateF));
    static assert(is(oldCoordinate.GeoCoordinate!real == canonicalCoordinate.GeoCoordinate!real));
    static assert(is(oldBounds.GeoBoundsD == canonicalBounds.GeoBoundsD));
    static assert(is(oldBounds.GeoBoundsF == canonicalBounds.GeoBoundsF));
    static assert(is(oldCircle.GeoCircleD == canonicalCircle.GeoCircleD));
    static assert(is(oldCircle.GeoCircleF == canonicalCircle.GeoCircleF));
    static assert(is(umbrella.GeoCoordinateD == oldCoordinate.GeoCoordinateD));
    static assert(is(umbrella.GeoBoundsD == oldBounds.GeoBoundsD));
    static assert(is(umbrella.GeoCircleD == oldCircle.GeoCircleD));

    static assert(oldCommon.isGeoFloat!double && !oldCommon.isGeoFloat!int);
    static assert(oldCommon.degToRad == canonicalCommon.degToRad);
    static assert(oldCommon.radToDeg == canonicalCommon.radToDeg);
    static assert(oldCommon.earthRadiusMeters == canonicalCommon.earthRadiusMeters);
    static assert(oldHelpers.earthRadiusMeters == canonicalCommon.earthRadiusMeters);
    static assert(rootApi.earthRadiusMeters == canonicalCommon.earthRadiusMeters);

    auto point = oldCoordinate.GeoCoordinateD(0, 0, 0);
    assert(point.distanceTo(point) == 0);
    auto bounds = oldBounds.GeoBoundsD(-10, 170, 10, -170);
    assert(bounds.contains(oldCoordinate.GeoCoordinateD(0, 179, 0)));
    assert(bounds.crossesAntimeridian() && !bounds.contains(point));
    assert(oldCircle.GeoCircleD(point, 100).contains(point));
    assert(!oldCircle.GeoCircleD(point, double.infinity).isValid());
    // Strict validation is intentional; forwarding does not restore old behavior.
    assertThrown(point.distanceTo(oldCoordinate.GeoCoordinateD(91, 0, 0)));
    assertThrown(point.moved(-1, 0));
}

// These published compatibility paths remain importable until the documented
// deprecation policy permits removal; they do not supply a second HTML engine.
@safe void testPublishedCoreImportPaths() {
    import uim.core.html.dom;
    import uim.core.html.form;
    import uim.core.html.table;
    import uim.core.paths;
}
