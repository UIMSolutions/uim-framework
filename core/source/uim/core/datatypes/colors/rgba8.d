module uim.core.datatypes.colors.rgba8;

import uim.core;

mixin(ShowModule!());

@safe:

/// 8-bit RGBA color representation with values in [0, 255]
struct RGBA8Color {
	/// Red component [0-255]
	ubyte r;
	/// Green component [0-255]
	ubyte g;
	/// Blue component [0-255]
	ubyte b;
	/// Alpha component [0-255] (0 = transparent, 255 = opaque)
	ubyte a = 255;

	/// Parses an 8-bit RGBA color from hexadecimal string
	/// Supported formats: "#RGB", "#RRGGBB", "#RRGGBBAA", "RGB", "RRGGBB", "RRGGBBAA"
	static RGBA8Color fromHex(scope const string hex) {
		auto value = normalizeHex(hex);

		if (value.length == 6) {
			return RGBA8Color(
				parseHexByte(value[0 .. 2]),
				parseHexByte(value[2 .. 4]),
				parseHexByte(value[4 .. 6]),
				255);
		}

		return RGBA8Color(
			parseHexByte(value[0 .. 2]),
			parseHexByte(value[2 .. 4]),
			parseHexByte(value[4 .. 6]),
			parseHexByte(value[6 .. 8]));
	}

	/// Returns RGB color as hex string in format "#RRGGBB"
	string toHexRGB() const {
		return format("#%02X%02X%02X", r, g, b);
	}

	/// Returns RGBA color as hex string in format "#RRGGBBAA"
	string toHexRGBA() const {
		return format("#%02X%02X%02X%02X", r, g, b, a);
	}

	/// Converts to floating-point RGBA color
	RGBAfColor toFloat() const pure nothrow {
		return RGBAfColor(r / 255.0f, g / 255.0f, b / 255.0f, a / 255.0f);
	}

	/// Returns premultiplied alpha version of this color
	RGBA8Color premultiplied() const pure nothrow {
		const af = a / 255.0;
		return RGBA8Color(
			cast(ubyte) (r * af + 0.5),
			cast(ubyte) (g * af + 0.5),
			cast(ubyte) (b * af + 0.5),
			a);
	}

	/// Returns a modified copy with specified alpha value
	RGBA8Color withAlpha(ubyte alpha) const pure nothrow {
		return RGBA8Color(r, g, b, alpha);
	}

	/// Returns string representation for debugging
	string toString() const {
		return format("RGBA8(%d, %d, %d, %d)", r, g, b, a);
	}
}