# Colors Module

A comprehensive color manipulation library supporting multiple color spaces and conversion between them. This module provides type-safe, flexible color handling with support for both floating-point precision and 8-bit color representations.

## Features

- **RGBA Colors** - Floating-point RGB with alpha channel
  - Generic type parameter for float, double, or real precision
  - Full validation and clamping support
  - Conversion to/from 8-bit and HSV color spaces
  - Alpha blending with premultiplied alpha
  
- **RGBA8 Colors** - 8-bit RGB with alpha channel (0-255)
  - Hexadecimal parsing and generation
  - Conversion to/from floating-point colors
  - Premultiplied alpha support
  - Short form hex parsing (#RGB, #RRGGBB, #RRGGBBAA)
  
- **HSVA Colors** - HSV (Hue, Saturation, Value) with alpha
  - Generic type parameter for float, double, or real precision
  - Full normalization support
  - Conversion to/from RGBA color space
  - Hue wrapping around 360 degrees

## Color Spaces

### RGBA (Red, Green, Blue, Alpha)
Values in the range [0, 1] where:
- 0 = minimum intensity (for RGB) or fully transparent (for A)
- 1 = maximum intensity (for RGB) or fully opaque (for A)

```d
auto color = RGBAfColor(0.5f, 0.75f, 1.0f); // Light cyan
auto withAlpha = color.withAlpha(0.5f);      // 50% transparent
```

### RGBA8 (8-bit RGB)
Values in the range [0, 255]:

```d
auto color = RGBA8Color(255, 128, 64);  // Orange
auto hex = color.toHexRGB();             // "#FF8040"
auto parsed = RGBA8Color.fromHex("#FF8040");
```

### HSVA (Hue, Saturation, Value, Alpha)
- **Hue**: [0, 360) degrees
- **Saturation**: [0, 1] where 0 = grayscale, 1 = full color
- **Value**: [0, 1] brightness, where 0 = black, 1 = maximum brightness
- **Alpha**: [0, 1] transparency

```d
auto cyan = HSVAColorf(180.0f, 1.0f, 1.0f);  // Pure cyan
auto desaturated = cyan.normalized();         // Normalize hue to [0, 360)
auto rgb = cyan.toRGBA();                     // Convert to RGBA
```

## API Overview

### RGBAColor(T)

#### Methods
- `bool isValid() const pure nothrow` - Check if all components are in valid ranges
- `RGBAColor!T clamped() const pure nothrow` - Clamp all components to [0, 1]
- `RGBA8Color to8Bit() const pure nothrow` - Convert to 8-bit representation
- `HSVAColor!T toHSVA() const pure nothrow` - Convert to HSV color space
- `RGBAColor!T alphaBlendOver(const RGBAColor!T bg) const pure nothrow` - Alpha blend over background
- `RGBAColor!T withAlpha(T alpha) const pure nothrow` - Create copy with new alpha
- `string toString() const` - Debug string representation

#### Type Aliases
- `RGBAfColor` - Single-precision RGBA colors
- `RGBAdColor` - Double-precision RGBA colors

### RGBA8Color

#### Static Methods
- `static RGBA8Color fromHex(scope const string hex)` - Parse hex color
  - Supports formats: `#RGB`, `#RRGGBB`, `#RRGGBBAA`, and unprefixed variants

#### Methods
- `string toHexRGB() const` - Export as `#RRGGBB`
- `string toHexRGBA() const` - Export as `#RRGGBBAA`
- `RGBAfColor toFloat() const pure nothrow` - Convert to floating-point
- `RGBA8Color premultiplied() const pure nothrow` - Apply premultiplied alpha
- `RGBA8Color withAlpha(ubyte alpha) const pure nothrow` - Create copy with new alpha
- `string toString() const` - Debug string representation

### HSVAColor(T)

#### Methods
- `bool isValid() const pure nothrow` - Check if components are in valid ranges
- `HSVAColor!T normalized() const pure nothrow` - Normalize hue to [0, 360), clamp S/V/A to [0, 1]
- `RGBAColor!T toRGBA() const pure nothrow` - Convert to RGBA color space
- `HSVAColor!T withAlpha(T alpha) const pure nothrow` - Create copy with new alpha
- `string toString() const` - Debug string representation

#### Type Aliases
- `HSVAColorf` - Single-precision HSV colors
- `HSVAColord` - Double-precision HSV colors

## Helper Functions

Located in `uim.core.helpers.color`:

- `bool inUnitRange(T)(const T value)` - Check if value is in [0, 1]
- `T clamp01(T)(const T value)` - Clamp value to [0, 1]
- `bool almostEqual(T)(const T left, const T right)` - Floating-point equality (ε = 1e-6)
- `T max3(T)(const T a, const T b, const T c)` - Maximum of three values
- `T min3(T)(const T a, const T b, const T c)` - Minimum of three values
- `string normalizeHex(scope const string hex)` - Normalize hex format
- `ubyte parseHexByte(scope const string twoHexDigits)` - Parse hex byte
- `ubyte hexValue(char ch)` - Convert single hex digit to value

## Usage Examples

### Basic Color Creation and Conversion

```d
// Create RGBA color
auto rgba = RGBAfColor(1.0f, 0.5f, 0.0f); // Orange

// Convert to 8-bit
auto rgb8 = rgba.to8Bit();
writeln(rgb8.toHexRGB()); // "#FF8000"

// Convert to HSV
auto hsv = rgba.toHSVA();
writeln(hsv); // HSVA(39.0°, 1.000, 1.000, 1.000)

// Back to RGBA
auto back = hsv.toRGBA();
```

### Hex Color Parsing

```d
auto red = RGBA8Color.fromHex("#FF0000");
auto transparent = RGBA8Color.fromHex("#00000080");
auto shortForm = RGBA8Color.fromHex("#F00");
```

### Alpha Blending

```d
auto foreground = RGBAfColor(1.0f, 0.0f, 0.0f, 0.5f); // 50% red
auto background = RGBAfColor(0.0f, 0.0f, 1.0f, 1.0f); // Blue
auto result = foreground.alphaBlendOver(background);
```

### Color Manipulation

```d
auto baseColor = RGBAfColor(0.2f, 0.6f, 0.8f);

// Make transparent
auto transparent = baseColor.withAlpha(0.5f);

// Ensure valid range
auto clamped = baseColor.clamped();

// Validate color
if (baseColor.isValid()) {
    writeln("Color is valid!");
}
```

### HSV Adjustments

```d
auto color = HSVAColorf(180.0f, 0.5f, 1.0f);

// Normalize to ensure valid ranges
auto normalized = color.normalized();

// Adjust brightness
auto brighter = HSVAColorf(color.h, color.s, 1.0f);

// Convert to RGB for display
auto rgb = brighter.toRGBA();
```

## Implementation Details

### Template Constraints

All generic color types use template constraints to ensure type safety:
- `isColorFloat!T` - Verifies T is a floating-point type (float, double, or real)
- Constraints are qualified-aware using `Unqual!T` to handle const/immutable parameters

### Color Space Conversions

#### RGB to HSV Algorithm
Based on the standard RGB to HSV conversion:
1. Find max and min of R, G, B
2. Calculate delta (max - min)
3. Compute hue based on which channel is maximum
4. Compute saturation from delta and max value
5. Value is simply the max channel

#### HSV to RGB Algorithm
Uses the standard HSV to RGB conversion:
1. Calculate chroma from saturation and value
2. Determine intermediate value based on hue segment
3. Add match value to all channels for final RGB

### Alpha Blending

Implements the standard over-composite operation with premultiplied alpha:
```
alpha_out = alpha_fg + alpha_bg * (1 - alpha_fg)
color_out = (color_fg * alpha_fg + color_bg * alpha_bg * (1 - alpha_fg)) / alpha_out
```

## Performance Considerations

- All validation and manipulation methods are marked `pure nothrow` where possible
- Use @safe attribute for memory safety
- Floating-point operations use fast hardware paths
- Hex parsing validates input but throws exceptions on invalid input
- Consider using float for most applications; use double only for high-precision needs

## Testing

Comprehensive unittest suite included covering:
- Color creation and validation
- Clamping and normalization
- Color space conversions
- Hex parsing and generation
- Alpha blending
- Round-trip conversions

Run tests with:
```bash
dub test
```

## Enhancements Made

1. **Fixed template constraints** - Now properly handles const/immutable values
2. **Added comprehensive documentation** - Doc comments on all types and methods
3. **Added toString methods** - Debug-friendly string representations
4. **Added withAlpha helper** - Convenient alpha modification
5. **Created comprehensive test suite** - unittest coverage for all functionality
6. **Fixed color space conversions** - Verified correctness with mathematical test cases
7. **Improved code organization** - Clear separation of concerns across modules
