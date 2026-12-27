#pragma once
#include <CoreGraphics/CGBase.h>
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

CF_IMPLICIT_BRIDGING_ENABLED

/// Returns the type identifier of fonts.
CG_EXTERN CFTypeID CGFontGetTypeID(void)
    CF_SWIFT_NAME(getter:CGFont.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));
/// Makes a font of an older system's own; there are none now.
CG_EXTERN CGFontRef _Nullable CGFontCreateWithPlatformFont(void * _Nullable platformFontReference) API_DEPRECATED("No longer supported", macos(10.0, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
/// Makes a font of a font file's bytes.
CG_EXTERN CGFontRef _Nullable CGFontCreateWithDataProvider(CGDataProviderRef _Nonnull provider)
    CF_SWIFT_NAME(CGFont.init(_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Finds a font by its PostScript or full name.
CG_EXTERN CGFontRef _Nullable CGFontCreateWithFontName(CFStringRef _Nonnull name)
    CF_SWIFT_NAME(CGFont.init(_:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a font, moved along its axes.
CG_EXTERN CGFontRef _Nullable CGFontCreateCopyWithVariations(CGFontRef _Nullable font, CFDictionaryRef _Nullable variations)
    CF_SWIFT_NAME(CGFont.copy(self:withVariations:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Retains a font.
CG_EXTERN CGFontRef _Nullable CGFontRetain(CGFontRef _Nullable font)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a font.
CG_EXTERN void CGFontRelease(CGFontRef _Nullable font)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns how many glyphs a font has.
CG_EXTERN size_t CGFontGetNumberOfGlyphs(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.numberOfGlyphs(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns how many units a font's size is.
CG_EXTERN int CGFontGetUnitsPerEm(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.unitsPerEm(self:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Copies a font's PostScript name.
CG_EXTERN CFStringRef _Nullable CGFontCopyPostScriptName(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.postScriptName(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies a font's full name.
CG_EXTERN CFStringRef _Nullable CGFontCopyFullName(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.fullName(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far lines reach above the baseline, in the font's units.
CG_EXTERN int CGFontGetAscent(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.ascent(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far lines reach below the baseline, which is negative.
CG_EXTERN int CGFontGetDescent(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.descent(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns the room between lines.
CG_EXTERN int CGFontGetLeading(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.leading(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how tall capital letters are.
CG_EXTERN int CGFontGetCapHeight(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.capHeight(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how tall small letters are.
CG_EXTERN int CGFontGetXHeight(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.xHeight(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns a box that all glyphs fit in.
CG_EXTERN CGRect CGFontGetFontBBox(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.fontBBox(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how far upright strokes lean, in degrees counterclockwise.
CG_EXTERN CGFloat CGFontGetItalicAngle(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.italicAngle(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns how thick upright strokes are.
CG_EXTERN CGFloat CGFontGetStemV(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.stemV(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a description of each axis; none for a font without any.
CG_EXTERN CFArrayRef _Nullable CGFontCopyVariationAxes(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.variationAxes(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies where a font is on its axes, by their names.
CG_EXTERN CFDictionaryRef _Nullable CGFontCopyVariations(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.variations(self:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Gets how far glyphs move the next ones.
CG_EXTERN bool CGFontGetGlyphAdvances(CGFontRef _Nullable font, const CGGlyph * _Nonnull glyphs, size_t count, int * _Nonnull advances)
    CF_SWIFT_NAME(CGFont.getGlyphAdvances(self:glyphs:count:advances:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Gets the boxes around glyphs.
CG_EXTERN bool CGFontGetGlyphBBoxes(CGFontRef _Nullable font, const CGGlyph * _Nonnull glyphs, size_t count, CGRect * _Nonnull bboxes)
    CF_SWIFT_NAME(CGFont.getGlyphBBoxes(self:glyphs:count:bboxes:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Returns the glyph of a name; 0 without one.
CG_EXTERN CGGlyph CGFontGetGlyphWithGlyphName(CGFontRef _Nullable font, CFStringRef _Nonnull name)
    CF_SWIFT_NAME(CGFont.getGlyphWithGlyphName(self:name:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies the name of a glyph.
CG_EXTERN CFStringRef _Nullable CGFontCopyGlyphNameForGlyph(CGFontRef _Nullable font, CGGlyph glyph)
    CF_SWIFT_NAME(CGFont.name(self:for:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Tells whether a part of a font can be made into a PostScript one.
CG_EXTERN bool CGFontCanCreatePostScriptSubset(CGFontRef _Nullable font, CGFontPostScriptFormat format)
    CF_SWIFT_NAME(CGFont.canCreatePostScriptSubset(self:_:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes a PostScript font of some glyphs.
CG_EXTERN CFDataRef _Nullable CGFontCreatePostScriptSubset(CGFontRef _Nullable font, CFStringRef _Nonnull subsetName, CGFontPostScriptFormat format, const CGGlyph * _Nullable glyphs, size_t count, const CGGlyph encoding[_Nullable 256])
    CF_SWIFT_NAME(CGFont.createPostScriptSubset(self:subsetName:format:glyphs:count:encoding:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Makes the PostScript description of an encoding.
CG_EXTERN CFDataRef _Nullable CGFontCreatePostScriptEncoding(CGFontRef _Nullable font, const CGGlyph encoding[_Nullable 256])
    CF_SWIFT_NAME(CGFont.createPostScriptEncoding(self:encoding:)) API_AVAILABLE(macos(10.4), ios(2.0));
/// Copies the tags of a font's tables, which are numbers and not objects.
CG_EXTERN CFArrayRef _Nullable CGFontCopyTableTags(CGFontRef _Nullable font)
    CF_SWIFT_NAME(getter:CGFont.tableTags(self:)) API_AVAILABLE(macos(10.5), ios(2.0));
/// Copies a table of a font.
CG_EXTERN CFDataRef _Nullable CGFontCopyTableForTag(CGFontRef _Nullable font, uint32_t tag)
    CF_SWIFT_NAME(CGFont.table(self:for:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// The name of an axis.
CG_EXTERN const CFStringRef _Nonnull kCGFontVariationAxisName
    CF_SWIFT_NAME(CGFont.variationAxisName) API_AVAILABLE(macos(10.4), ios(2.0));
/// Where an axis starts.
CG_EXTERN const CFStringRef _Nonnull kCGFontVariationAxisMinValue
    CF_SWIFT_NAME(CGFont.variationAxisMinValue) API_AVAILABLE(macos(10.4), ios(2.0));
/// Where an axis ends.
CG_EXTERN const CFStringRef _Nonnull kCGFontVariationAxisMaxValue
    CF_SWIFT_NAME(CGFont.variationAxisMaxValue) API_AVAILABLE(macos(10.4), ios(2.0));
/// Where a font is on an axis if nothing else is said.
CG_EXTERN const CFStringRef _Nonnull kCGFontVariationAxisDefaultValue
    CF_SWIFT_NAME(CGFont.variationAxisDefaultValue) API_AVAILABLE(macos(10.4), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
