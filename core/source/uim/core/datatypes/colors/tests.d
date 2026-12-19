module uim.core.datatypes.colors.tests;

import uim.core;

unittest {
	import std.stdio;

	writeln("Testing RGBA color functions...");

	// Test RGBAColor creation and validation
	auto color = RGBAfColor(0.5f, 0.75f, 1.0f);
	assert(color.r == 0.5f);
	assert(color.g == 0.75f);
	assert(color.b == 1.0f);
	assert(color.a == 1.0f);
	assert(color.isValid());

	// Test RGBAColor clamping
	auto outOfRange = RGBAfColor(1.5f, -0.5f, 0.5f, 2.0f);
	assert(!outOfRange.isValid());
	auto clamped = outOfRange.clamped();
	assert(clamped.isValid());
	assert(clamped.r == 1.0f);
	assert(clamped.g == 0.0f);
	assert(clamped.b == 0.5f);
	assert(clamped.a == 1.0f);

	// Test conversion to 8-bit
	auto rgb8 = color.to8Bit();
	assert(rgb8.r == 128);
	assert(rgb8.g == 191);
	assert(rgb8.b == 255);
	assert(rgb8.a == 255);

	// Test withAlpha
	auto transparent = color.withAlpha(0.5f);
	assert(transparent.a == 0.5f);
	assert(transparent.r == 0.5f);

	// Test RGBA to HSVA conversion
	auto hsva = color.toHSVA();
	assert(hsva.h >= 0 && hsva.h < 360);
	assert(inUnitRange(hsva.s));
	assert(inUnitRange(hsva.v));
	assert(inUnitRange(hsva.a));

	// Test alpha blend
	auto fg = RGBAfColor(1.0f, 0.0f, 0.0f, 0.5f);
	auto bg = RGBAfColor(0.0f, 0.0f, 1.0f, 1.0f);
	auto blended = fg.alphaBlendOver(bg);
	assert(blended.isValid());

	writeln("RGBA tests passed!");
}

unittest {
	import std.stdio;

	writeln("Testing RGBA8 color functions...");

	// Test creation and defaults
	auto color = RGBA8Color(255, 128, 64);
	assert(color.r == 255);
	assert(color.g == 128);
	assert(color.b == 64);
	assert(color.a == 255);

	// Test hex conversion
	auto hexRGB = color.toHexRGB();
	assert(hexRGB == "#FF8040");

	auto hexRGBA = color.toHexRGBA();
	assert(hexRGBA == "#FF8040FF");

	// Test parsing from hex
	auto fromHex = RGBA8Color.fromHex("#FF8040");
	assert(fromHex.r == 255);
	assert(fromHex.g == 128);
	assert(fromHex.b == 64);
	assert(fromHex.a == 255);

	// Test parsing with alpha
	auto fromHexAlpha = RGBA8Color.fromHex("#FF8040CC");
	assert(fromHexAlpha.a == 0xCC);

	// Test short form hex parsing
	auto shortForm = RGBA8Color.fromHex("#F80");
	assert(shortForm.r == 0xFF);
	assert(shortForm.g == 0x88);
	assert(shortForm.b == 0x00);

	// Test conversion to float
	auto asFloat = color.toFloat();
	assert(asFloat.r > 0.99f && asFloat.r <= 1.0f);
	assert(asFloat.g > 0.49f && asFloat.g < 0.51f);

	// Test withAlpha
	auto withAlpha = color.withAlpha(128);
	assert(withAlpha.a == 128);
	assert(withAlpha.r == 255);

	// Test premultiplied alpha
	auto pm = RGBA8Color(255, 255, 255, 128).premultiplied();
	assert(pm.a == 128);
	assert(pm.r < 255);

	writeln("RGBA8 tests passed!");
}

unittest {
	import std.stdio;

	writeln("Testing HSVA color functions...");

	// Test creation and validation
	auto color = HSVAColorf(180.0f, 0.5f, 1.0f);
	assert(color.h == 180.0f);
	assert(color.s == 0.5f);
	assert(color.v == 1.0f);
	assert(color.a == 1.0f);
	assert(color.isValid());

	// Test normalization
	auto outOfRange = HSVAColorf(540.0f, 1.5f, -0.5f);
	auto normalized = outOfRange.normalized();
	assert(normalized.h >= 0 && normalized.h < 360);
	assert(normalized.isValid());

	// Test negative hue normalization
	auto negativeHue = HSVAColorf(-90.0f, 0.5f, 1.0f);
	auto normalizedNeg = negativeHue.normalized();
	assert(normalizedNeg.h >= 0 && normalizedNeg.h < 360);
	assert(almostEqual(normalizedNeg.h, 270.0f));

	// Test HSVA to RGBA conversion
	auto rgba = color.toRGBA();
	assert(rgba.isValid());

	// Test red hue
	auto red = HSVAColorf(0.0f, 1.0f, 1.0f);
	auto redRgba = red.toRGBA();
	assert(almostEqual(redRgba.r, 1.0f));
	assert(almostEqual(redRgba.g, 0.0f));
	assert(almostEqual(redRgba.b, 0.0f));

	// Test green hue
	auto green = HSVAColorf(120.0f, 1.0f, 1.0f);
	auto greenRgba = green.toRGBA();
	assert(almostEqual(greenRgba.r, 0.0f));
	assert(almostEqual(greenRgba.g, 1.0f));
	assert(almostEqual(greenRgba.b, 0.0f));

	// Test blue hue
	auto blue = HSVAColorf(240.0f, 1.0f, 1.0f);
	auto blueRgba = blue.toRGBA();
	assert(almostEqual(blueRgba.r, 0.0f));
	assert(almostEqual(blueRgba.g, 0.0f));
	assert(almostEqual(blueRgba.b, 1.0f));

	// Test withAlpha
	auto withAlpha = color.withAlpha(0.5f);
	assert(withAlpha.a == 0.5f);
	assert(withAlpha.h == 180.0f);

	writeln("HSVA tests passed!");
}

unittest {
	import std.stdio;

	writeln("Testing color conversions...");

	// Test round-trip RGBA -> HSVA -> RGBA
	auto originalRgba = RGBAfColor(0.2f, 0.6f, 0.8f);
	auto hsva = originalRgba.toHSVA();
	auto backToRgba = hsva.toRGBA();
	
	assert(almostEqual(originalRgba.r, backToRgba.r));
	assert(almostEqual(originalRgba.g, backToRgba.g));
	assert(almostEqual(originalRgba.b, backToRgba.b));

	// Test RGBA8 to float and back
	auto rgb8 = RGBA8Color(200, 100, 50);
	auto asFloat = rgb8.toFloat();
	auto rgb8Back = asFloat.to8Bit();
	
	assert(rgb8Back.r == rgb8.r);
	assert(rgb8Back.g == rgb8.g);
	assert(rgb8Back.b == rgb8.b);

	writeln("Conversion tests passed!");
}

unittest {
	import std.stdio;

	writeln("Testing color helpers...");

	// Test inUnitRange
	assert(inUnitRange(0.0f));
	assert(inUnitRange(0.5f));
	assert(inUnitRange(1.0f));
	assert(!inUnitRange(-0.1f));
	assert(!inUnitRange(1.1f));

	// Test clamp01
	assert(clamp01(-0.5f) == 0.0f);
	assert(clamp01(0.5f) == 0.5f);
	assert(clamp01(1.5f) == 1.0f);

	// Test almostEqual
	assert(almostEqual(0.5f, 0.5f));
	assert(almostEqual(0.5f, 0.5f + 1e-7f));
	assert(!almostEqual(0.5f, 0.6f));

	// Test max3
	assert(max3(1.0f, 2.0f, 3.0f) == 3.0f);
	assert(max3(3.0f, 1.0f, 2.0f) == 3.0f);

	// Test min3
	assert(min3(1.0f, 2.0f, 3.0f) == 1.0f);
	assert(min3(3.0f, 1.0f, 2.0f) == 1.0f);

	writeln("Color helper tests passed!");
}

// All conversion results must use the same canonical Foundation types.
@safe unittest {
    import foundationRGBA = uim.foundation.types.colors.rgba;
    import foundationRGBA8 = uim.foundation.types.colors.rgba8;
    import foundationHSVA = uim.foundation.types.colors.hsva;
    static assert(is(RGBAfColor == foundationRGBA.RGBAfColor));
    static assert(is(RGBAdColor == foundationRGBA.RGBAdColor));
    static assert(is(RGBA8Color == foundationRGBA8.RGBA8Color));
    static assert(is(HSVAColorf == foundationHSVA.HSVAColorf));
    static assert(is(HSVAColord == foundationHSVA.HSVAColord));
    foundationRGBA.RGBAfColor canonical = RGBA8Color(255, 0, 0).toFloat();
    assert(canonical.to8Bit().toHexRGB() == "#FF0000");
    assert(HSVAColorf(float.infinity, 1, 1).normalized().h == 0);
    assert(RGBA8Color.fromHex("#F008").toHexRGBA() == "#FF000088");
}
