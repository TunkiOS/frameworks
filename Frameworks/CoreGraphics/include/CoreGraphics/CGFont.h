#pragma once
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreGraphics/CGDataProvider.h>
#include <CoreGraphics/CGGeometry.h>
#include <stdbool.h>
#include <stdint.h>

/// A font at no particular size.
typedef struct CF_BRIDGED_TYPE(id) CGFont *CGFontRef;
/// The number of a glyph in a font.
typedef unsigned short CGFontIndex;
/// A glyph of a font.
typedef CGFontIndex CGGlyph;

/// The kinds of PostScript font.
typedef CF_ENUM(int32_t, CGFontPostScriptFormat) {
    kCGFontPostScriptFormatType1 = 1,
    kCGFontPostScriptFormatType3 = 3,
    kCGFontPostScriptFormatType42 = 42
};

/// The last number a glyph can have.
static const CGFontIndex kCGFontIndexMax = 65534;
/// A number that is no glyph's.
static const CGFontIndex kCGFontIndexInvalid = 65535;
/// The last glyph there can be.
static const CGFontIndex kCGGlyphMax = kCGFontIndexMax;

/// Returns the type identifier of fonts.
extern CFTypeID CGFontGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));
/// Makes a font of an older system's own; there are none now.
extern CGFontRef _Nullable CGFontCreateWithPlatformFont(void * _Nullable platformFontReference) API_DEPRECATED("No longer supported", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
/// Makes a font of a font file's bytes.
extern CGFontRef _Nullable CGFontCreateWithDataProvider(CGDataProviderRef _Nullable provider) API_AVAILABLE(macos(10.5), ios(2.0));
/// Finds a font by its PostScript or full name.
extern CGFontRef _Nullable CGFontCreateWithFontName(CFStringRef _Nullable name) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a font, moved along its axes.
extern CGFontRef _Nullable CGFontCreateCopyWithVariations(CGFontRef _Nullable font, CFDictionaryRef _Nullable variations) API_AVAILABLE(macos(10.4), ios(2.0));
/// Retains a font.
extern CGFontRef _Nullable CGFontRetain(CGFontRef _Nullable font) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a font.
extern void CGFontRelease(CGFontRef _Nullable font) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns how many glyphs a font has.
extern size_t CGFontGetNumberOfGlyphs(CGFontRef _Nullable font) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns how many units a font's size is.
extern int CGFontGetUnitsPerEm(CGFontRef _Nullable font) API_AVAILABLE(macos(10.0), ios(2.0));
/// Copies a font's PostScript name.
extern CFStringRef _Nullable CGFontCopyPostScriptName(CGFontRef _Nullable font) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies a font's full name.
extern CFStringRef _Nullable CGFontCopyFullName(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far lines reach above the baseline, in the font's units.
extern int CGFontGetAscent(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far lines reach below the baseline, which is negative.
extern int CGFontGetDescent(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns the room between lines.
extern int CGFontGetLeading(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how tall capital letters are.
extern int CGFontGetCapHeight(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how tall small letters are.
extern int CGFontGetXHeight(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns a box that all glyphs fit in.
extern CGRect CGFontGetFontBBox(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far upright strokes lean, in degrees counterclockwise.
extern CGFloat CGFontGetItalicAngle(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how thick upright strokes are.
extern CGFloat CGFontGetStemV(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a description of each axis; none for a font without any.
extern CFArrayRef _Nullable CGFontCopyVariationAxes(CGFontRef _Nullable font) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies where a font is on its axes, by their names.
extern CFDictionaryRef _Nullable CGFontCopyVariations(CGFontRef _Nullable font) API_AVAILABLE(macos(10.4), ios(2.0));
/// Gets how far glyphs move the next ones.
extern bool CGFontGetGlyphAdvances(CGFontRef _Nullable font, const CGGlyph * _Nullable glyphs, size_t count, int * _Nullable advances) API_AVAILABLE(macos(10.0), ios(2.0));
/// Gets the boxes around glyphs.
extern bool CGFontGetGlyphBBoxes(CGFontRef _Nullable font, const CGGlyph * _Nullable glyphs, size_t count, CGRect * _Nullable bboxes) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the glyph of a name; 0 without one.
extern CGGlyph CGFontGetGlyphWithGlyphName(CGFontRef _Nullable font, CFStringRef _Nullable name) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies the name of a glyph.
extern CFStringRef _Nullable CGFontCopyGlyphNameForGlyph(CGFontRef _Nullable font, CGGlyph glyph) API_AVAILABLE(macos(10.5), ios(2.0));
/// Tells whether a part of a font can be made into a PostScript one.
extern bool CGFontCanCreatePostScriptSubset(CGFontRef _Nullable font, CGFontPostScriptFormat format) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes a PostScript font of some glyphs.
extern CFDataRef _Nullable CGFontCreatePostScriptSubset(CGFontRef _Nullable font, CFStringRef _Nullable subsetName, CGFontPostScriptFormat format, const CGGlyph * _Nullable glyphs, size_t count, const CGGlyph encoding[_Nullable 256]) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes the PostScript description of an encoding.
extern CFDataRef _Nullable CGFontCreatePostScriptEncoding(CGFontRef _Nullable font, const CGGlyph encoding[_Nullable 256]) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies the tags of a font's tables, which are numbers and not objects.
extern CFArrayRef _Nullable CGFontCopyTableTags(CGFontRef _Nullable font) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a table of a font.
extern CFDataRef _Nullable CGFontCopyTableForTag(CGFontRef _Nullable font, uint32_t tag) API_AVAILABLE(macos(10.5), ios(2.0));

/// The name of an axis.
extern const CFStringRef _Nonnull kCGFontVariationAxisName API_AVAILABLE(macos(10.4), ios(2.0));
/// Where an axis starts.
extern const CFStringRef _Nonnull kCGFontVariationAxisMinValue API_AVAILABLE(macos(10.4), ios(2.0));
/// Where an axis ends.
extern const CFStringRef _Nonnull kCGFontVariationAxisMaxValue API_AVAILABLE(macos(10.4), ios(2.0));
/// Where a font is on an axis if nothing else is said.
extern const CFStringRef _Nonnull kCGFontVariationAxisDefaultValue API_AVAILABLE(macos(10.4), ios(2.0));
