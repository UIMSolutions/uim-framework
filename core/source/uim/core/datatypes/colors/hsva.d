module uim.core.datatypes.colors.hsva;

import uim.core;

mixin(ShowModule!());

@safe:

/// Generic HSVA (Hue, Saturation, Value, Alpha) color struct in HSV color space.
/// Type parameter T must be a floating-point type (float, double, real).
/// Hue is in [0, 360), Saturation/Value/Alpha in [0, 1]
struct HSVAColor(T = float) if (isColorFloat!T) {
	/// Hue component in degrees [0, 360)
	T h;
	/// Saturation component in range [0, 1]
	T s;
	/// Value/Brightness component in range [0, 1]
	T v;
	/// Alpha component in range [0, 1] (0 = transparent, 1 = opaque)
	T a = cast(T) 1;

	/// Checks if all color components are within valid ranges
	bool isValid() const pure nothrow {
		return h >= cast(T) 0 && h < cast(T) 360 && inUnitRange(s) && inUnitRange(v) && inUnitRange(a);
	}

	/// Returns a normalized copy with hue in [0, 360) and other components clamped
	HSVAColor!T normalized() const pure nothrow {
		T normalizedHue = h;
		while (normalizedHue < cast(T) 0) {
			normalizedHue += cast(T) 360;
		}
		while (normalizedHue >= cast(T) 360) {
			normalizedHue -= cast(T) 360;
		}

		return HSVAColor!T(normalizedHue, clamp01(s), clamp01(v), clamp01(a));
	}

	/// Converts to RGBA color space
	RGBAColor!T toRGBA() const pure nothrow {
		const c = normalized();
		const chroma = c.v * c.s;
		const hPrime = c.h / cast(T) 60;
		const x = chroma * (cast(T) 1 - cast(T) abs((hPrime % cast(T) 2) - cast(T) 1));

		T r1;
		T g1;
		T b1;

		if (hPrime < cast(T) 1) {
			r1 = chroma;
			g1 = x;
			b1 = 0;
		} else if (hPrime < cast(T) 2) {
			r1 = x;
			g1 = chroma;
			b1 = 0;
		} else if (hPrime < cast(T) 3) {
			r1 = 0;
			g1 = chroma;
			b1 = x;
		} else if (hPrime < cast(T) 4) {
			r1 = 0;
			g1 = x;
			b1 = chroma;
		} else if (hPrime < cast(T) 5) {
			r1 = x;
			g1 = 0;
			b1 = chroma;
		} else {
			r1 = chroma;
			g1 = 0;
			b1 = x;
		}

		const m = c.v - chroma;
		return RGBAColor!T(r1 + m, g1 + m, b1 + m, c.a);
	}

	/// Returns a modified copy with specified alpha value
	HSVAColor!T withAlpha(T alpha) const pure nothrow {
		return HSVAColor!T(h, s, v, alpha);
	}

	/// Returns string representation for debugging
	string toString() const {
		return format("HSVA(%.1f°, %.3f, %.3f, %.3f)", h, s, v, a);
	}
}

/// Floating-point precision alias for HSVA colors
alias HSVAColorf = HSVAColor!float;
/// Double precision alias for HSVA colors
alias HSVAColord = HSVAColor!double;