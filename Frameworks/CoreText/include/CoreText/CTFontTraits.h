/// CTFontTraits: how fonts differ in style.
#ifndef __CTFONTTRAITS__
#define __CTFONTTRAITS__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// The key for font symbolic in a font's traits.
CT_EXPORT const CFStringRef kCTFontSymbolicTrait CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font weight in a font's traits.
CT_EXPORT const CFStringRef kCTFontWeightTrait CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font width in a font's traits.
CT_EXPORT const CFStringRef kCTFontWidthTrait CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font slant in a font's traits.
CT_EXPORT const CFStringRef kCTFontSlantTrait CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A constant for font class mask shift.
enum {
    /// Font class mask shift.
    kCTFontClassMaskShift = 28
};

/// Values for font symbolic traits.
typedef CF_OPTIONS(uint32_t, CTFontSymbolicTraits) {
    /// Font trait italic.
    kCTFontTraitItalic = (1 << 0),
    /// Font trait bold.
    kCTFontTraitBold = (1 << 1),
    /// Font trait expanded.
    kCTFontTraitExpanded = (1 << 5),
    /// Font trait condensed.
    kCTFontTraitCondensed = (1 << 6),
    /// Font trait mono space.
    kCTFontTraitMonoSpace = (1 << 10),
    /// Font trait vertical.
    kCTFontTraitVertical = (1 << 11),
    /// Font trait UI optimized.
    kCTFontTraitUIOptimized = (1 << 12),
    /// Font trait color glyphs.
    kCTFontTraitColorGlyphs = (1 << 13),
    /// Font trait composite.
    kCTFontTraitComposite = (1 << 14),
    /// Font trait class mask.
    kCTFontTraitClassMask = (15U << kCTFontClassMaskShift),
    /// Font italic trait.
    kCTFontItalicTrait = kCTFontTraitItalic,
    /// Font bold trait.
    kCTFontBoldTrait = kCTFontTraitBold,
    /// Font expanded trait.
    kCTFontExpandedTrait = kCTFontTraitExpanded,
    /// Font condensed trait.
    kCTFontCondensedTrait = kCTFontTraitCondensed,
    /// Font mono space trait.
    kCTFontMonoSpaceTrait = kCTFontTraitMonoSpace,
    /// Font vertical trait.
    kCTFontVerticalTrait = kCTFontTraitVertical,
    /// Font UI optimized trait.
    kCTFontUIOptimizedTrait = kCTFontTraitUIOptimized,
    /// Font color glyphs trait.
    kCTFontColorGlyphsTrait = kCTFontTraitColorGlyphs,
    /// Font composite trait.
    kCTFontCompositeTrait = kCTFontTraitComposite,
    /// Font class mask trait.
    kCTFontClassMaskTrait = kCTFontTraitClassMask
};

/// Values for font stylistic class.
typedef CF_OPTIONS(uint32_t, CTFontStylisticClass) {
    /// Font class unknown.
    kCTFontClassUnknown = (0 << kCTFontClassMaskShift),
    /// Font class old style serifs.
    kCTFontClassOldStyleSerifs = (1 << kCTFontClassMaskShift),
    /// Font class transitional serifs.
    kCTFontClassTransitionalSerifs = (2 << kCTFontClassMaskShift),
    /// Font class modern serifs.
    kCTFontClassModernSerifs = (3 << kCTFontClassMaskShift),
    /// Font class clarendon serifs.
    kCTFontClassClarendonSerifs = (4 << kCTFontClassMaskShift),
    /// Font class slab serifs.
    kCTFontClassSlabSerifs = (5 << kCTFontClassMaskShift),
    /// Font class freeform serifs.
    kCTFontClassFreeformSerifs = (7 << kCTFontClassMaskShift),
    /// Font class sans serif.
    kCTFontClassSansSerif = (8U << kCTFontClassMaskShift),
    /// Font class ornamentals.
    kCTFontClassOrnamentals = (9U << kCTFontClassMaskShift),
    /// Font class scripts.
    kCTFontClassScripts = (10U << kCTFontClassMaskShift),
    /// Font class symbolic.
    kCTFontClassSymbolic = (12U << kCTFontClassMaskShift),
    /// Font unknown class.
    kCTFontUnknownClass = kCTFontClassUnknown,
    /// Font old style serifs class.
    kCTFontOldStyleSerifsClass = kCTFontClassOldStyleSerifs,
    /// Font transitional serifs class.
    kCTFontTransitionalSerifsClass = kCTFontClassTransitionalSerifs,
    /// Font modern serifs class.
    kCTFontModernSerifsClass = kCTFontClassModernSerifs,
    /// Font clarendon serifs class.
    kCTFontClarendonSerifsClass = kCTFontClassClarendonSerifs,
    /// Font slab serifs class.
    kCTFontSlabSerifsClass = kCTFontClassSlabSerifs,
    /// Font freeform serifs class.
    kCTFontFreeformSerifsClass = kCTFontClassFreeformSerifs,
    /// Font sans serif class.
    kCTFontSansSerifClass = kCTFontClassSansSerif,
    /// Font ornamentals class.
    kCTFontOrnamentalsClass = kCTFontClassOrnamentals,
    /// Font scripts class.
    kCTFontScriptsClass = kCTFontClassScripts,
    /// Font symbolic class.
    kCTFontSymbolicClass = kCTFontClassSymbolic
};
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
#endif
