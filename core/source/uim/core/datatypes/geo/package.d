/****************************************************************************************************************
* Copyright: © 2018-2026 Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
* License: Subject to the terms of the Apache 2.0 license, as written in the included LICENSE.txt file.
* Authors: Ozan Nurettin Süel (aka UI-Manufaktur UG *R.I.P*)
*****************************************************************************************************************/
module uim.core.datatypes.geo;

public import uim.foundation.types.geographic.coordinate : GeoCoordinate, GeoCoordinateF, GeoCoordinateD;
public import uim.foundation.types.geographic.circle : GeoCircle, GeoCircleF, GeoCircleD;
public import uim.foundation.types.geographic.bounds : GeoBounds, GeoBoundsF, GeoBoundsD;

@safe unittest {
    import canonical = uim.foundation.types.geographic.coordinate;
    import cb = uim.foundation.types.geographic.bounds;
    import cc = uim.foundation.types.geographic.circle;
    import std.exception : assertThrown;
    static assert(is(GeoCoordinateD == canonical.GeoCoordinateD));
    static assert(is(GeoBoundsD == cb.GeoBoundsD));
    static assert(is(GeoCircleD == cc.GeoCircleD));
    auto origin = GeoCoordinateD(0, 0, 0);
    assert(origin.distanceTo(origin) == 0);
    auto bounds = GeoBoundsD(-10, 170, 10, -170);
    assert(bounds.crossesAntimeridian());
    assert(bounds.contains(GeoCoordinateD(0, 179, 0)));
    assert(!bounds.contains(origin));
    assert(GeoCircleD(origin, 100).contains(origin));
    assert(!GeoCircleD(origin, double.infinity).isValid());
    assert(!GeoCircleD(origin, 100).contains(origin, 0));
    assertThrown(origin.distanceTo(GeoCoordinateD(91, 0, 0)));
    assertThrown(origin.moved(-1, 0));
}
