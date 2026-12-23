/// CTFont: fonts, their metrics, glyphs, names, features and tables.
#ifndef __CTFONT__
#define __CTFONT__
#include <CoreText/CTFontDescriptor.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

#if TARGET_OS_IPHONE
/// A reference to a font.
typedef const struct CF_BRIDGED_TYPE(UIFont) __CTFont *CTFontRef;

#else
/// A reference to a font.
typedef const struct CF_BRIDGED_TYPE(NSFont) __CTFont *CTFontRef;
#endif

/// The Core Foundation type of fonts.
CT_EXPORT CFTypeID CTFontGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font copyright name.
CT_EXPORT const CFStringRef kCTFontCopyrightNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font family name.
CT_EXPORT const CFStringRef kCTFontFamilyNameKey CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font sub family name.
CT_EXPORT const CFStringRef kCTFontSubFamilyNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font style name.
CT_EXPORT const CFStringRef kCTFontStyleNameKey CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font unique name.
CT_EXPORT const CFStringRef kCTFontUniqueNameKey CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font full name.
CT_EXPORT const CFStringRef kCTFontFullNameKey CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font version name.
CT_EXPORT const CFStringRef kCTFontVersionNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font post script name.
CT_EXPORT const CFStringRef kCTFontPostScriptNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font trademark name.
CT_EXPORT const CFStringRef kCTFontTrademarkNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font manufacturer name.
CT_EXPORT const CFStringRef kCTFontManufacturerNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font designer name.
CT_EXPORT const CFStringRef kCTFontDesignerNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font description name.
CT_EXPORT const CFStringRef kCTFontDescriptionNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font vendor URL name.
CT_EXPORT const CFStringRef kCTFontVendorURLNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font designer URL name.
CT_EXPORT const CFStringRef kCTFontDesignerURLNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font license name.
CT_EXPORT const CFStringRef kCTFontLicenseNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font license URL name.
CT_EXPORT const CFStringRef kCTFontLicenseURLNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font sample text name.
CT_EXPORT const CFStringRef kCTFontSampleTextNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font post script CID name.
CT_EXPORT const CFStringRef kCTFontPostScriptCIDNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A font by its PostScript name, at a size (0 means 12 points) and with an optional matrix.
CT_EXPORT CTFontRef CTFontCreateWithName(CFStringRef name, CGFloat size, const CGAffineTransform *_Nullable matrix)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font that best matches a descriptor, at a size (0 takes the descriptor's, or 12 points).
CT_EXPORT CTFontRef CTFontCreateWithFontDescriptor(CTFontDescriptorRef descriptor, CGFloat size, const CGAffineTransform *_Nullable matrix)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for font options.
typedef CF_OPTIONS(CFOptionFlags, CTFontOptions) {
    /// Font options default.
    kCTFontOptionsDefault = 0,
    /// Font options prevent auto activation.
    kCTFontOptionsPreventAutoActivation = 1 << 0,
    /// Font options prevent auto download.
    kCTFontOptionsPreventAutoDownload CT_ENUM_AVAILABLE(macos(13.0)) = 1 << 1,
    /// Font options prefer system font.
    kCTFontOptionsPreferSystemFont = 1 << 2
};

/// A font by its PostScript name, found as the options say.
CT_EXPORT CTFontRef CTFontCreateWithNameAndOptions(CFStringRef name, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontOptions options)
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The font that best matches a descriptor, found as the options say.
CT_EXPORT CTFontRef CTFontCreateWithFontDescriptorAndOptions(CTFontDescriptorRef descriptor, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontOptions options)
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for font UI font type.
typedef CF_ENUM(uint32_t, CTFontUIFontType) {
    /// Font UI font none.
    kCTFontUIFontNone = (uint32_t)-1,
    /// Font UI font user.
    kCTFontUIFontUser = 0,
    /// Font UI font user fixed pitch.
    kCTFontUIFontUserFixedPitch = 1,
    /// Font UI font system.
    kCTFontUIFontSystem = 2,
    /// Font UI font emphasized system.
    kCTFontUIFontEmphasizedSystem = 3,
    /// Font UI font small system.
    kCTFontUIFontSmallSystem = 4,
    /// Font UI font small emphasized system.
    kCTFontUIFontSmallEmphasizedSystem = 5,
    /// Font UI font mini system.
    kCTFontUIFontMiniSystem = 6,
    /// Font UI font mini emphasized system.
    kCTFontUIFontMiniEmphasizedSystem = 7,
    /// Font UI font views.
    kCTFontUIFontViews = 8,
    /// Font UI font application.
    kCTFontUIFontApplication = 9,
    /// Font UI font label.
    kCTFontUIFontLabel = 10,
    /// Font UI font menu title.
    kCTFontUIFontMenuTitle = 11,
    /// Font UI font menu item.
    kCTFontUIFontMenuItem = 12,
    /// Font UI font menu item mark.
    kCTFontUIFontMenuItemMark = 13,
    /// Font UI font menu item cmd key.
    kCTFontUIFontMenuItemCmdKey = 14,
    /// Font UI font window title.
    kCTFontUIFontWindowTitle = 15,
    /// Font UI font push button.
    kCTFontUIFontPushButton = 16,
    /// Font UI font utility window title.
    kCTFontUIFontUtilityWindowTitle = 17,
    /// Font UI font alert header.
    kCTFontUIFontAlertHeader = 18,
    /// Font UI font system detail.
    kCTFontUIFontSystemDetail = 19,
    /// Font UI font emphasized system detail.
    kCTFontUIFontEmphasizedSystemDetail = 20,
    /// Font UI font toolbar.
    kCTFontUIFontToolbar = 21,
    /// Font UI font small toolbar.
    kCTFontUIFontSmallToolbar = 22,
    /// Font UI font message.
    kCTFontUIFontMessage = 23,
    /// Font UI font palette.
    kCTFontUIFontPalette = 24,
    /// Font UI font tool tip.
    kCTFontUIFontToolTip = 25,
    /// Font UI font control content.
    kCTFontUIFontControlContent = 26,
    /// Font no font type.
    kCTFontNoFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontNone,
    /// Font user font type.
    kCTFontUserFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontUser,
    /// Font user fixed pitch font type.
    kCTFontUserFixedPitchFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontUserFixedPitch,
    /// Font system font type.
    kCTFontSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontSystem,
    /// Font emphasized system font type.
    kCTFontEmphasizedSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontEmphasizedSystem,
    /// Font small system font type.
    kCTFontSmallSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontSmallSystem,
    /// Font small emphasized system font type.
    kCTFontSmallEmphasizedSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontSmallEmphasizedSystem,
    /// Font mini system font type.
    kCTFontMiniSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMiniSystem,
    /// Font mini emphasized system font type.
    kCTFontMiniEmphasizedSystemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMiniEmphasizedSystem,
    /// Font views font type.
    kCTFontViewsFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontViews,
    /// Font application font type.
    kCTFontApplicationFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontApplication,
    /// Font label font type.
    kCTFontLabelFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontLabel,
    /// Font menu title font type.
    kCTFontMenuTitleFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMenuTitle,
    /// Font menu item font type.
    kCTFontMenuItemFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMenuItem,
    /// Font menu item mark font type.
    kCTFontMenuItemMarkFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMenuItemMark,
    /// Font menu item cmd key font type.
    kCTFontMenuItemCmdKeyFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMenuItemCmdKey,
    /// Font window title font type.
    kCTFontWindowTitleFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontWindowTitle,
    /// Font push button font type.
    kCTFontPushButtonFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontPushButton,
    /// Font utility window title font type.
    kCTFontUtilityWindowTitleFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontUtilityWindowTitle,
    /// Font alert header font type.
    kCTFontAlertHeaderFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontAlertHeader,
    /// Font system detail font type.
    kCTFontSystemDetailFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontSystemDetail,
    /// Font emphasized system detail font type.
    kCTFontEmphasizedSystemDetailFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontEmphasizedSystemDetail,
    /// Font toolbar font type.
    kCTFontToolbarFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontToolbar,
    /// Font small toolbar font type.
    kCTFontSmallToolbarFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontSmallToolbar,
    /// Font message font type.
    kCTFontMessageFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontMessage,
    /// Font palette font type.
    kCTFontPaletteFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontPalette,
    /// Font tool tip font type.
    kCTFontToolTipFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontToolTip,
    /// Font control content font type.
    kCTFontControlContentFontType CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTFontUIFontControlContent
};

/// The interface's font for a use, suited to a language; a size of 0 takes the use's own.
CT_EXPORT CTFontRef _Nullable CTFontCreateUIFontForLanguage(CTFontUIFontType uiType, CGFloat size, CFStringRef _Nullable language)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The interface use a font was made for, or `kCTFontUIFontNone`.
CT_EXPORT CTFontUIFontType CTFontGetUIFontType(CTFontRef font)
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// A copy of a font with a descriptor's attributes over its own; a size of 0 keeps the font's.
CT_EXPORT CTFontRef CTFontCreateCopyWithAttributes(CTFontRef font, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontDescriptorRef _Nullable attributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A font of the same family with the masked traits set as given, if there is one.
CT_EXPORT CTFontRef _Nullable CTFontCreateCopyWithSymbolicTraits(CTFontRef font, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontSymbolicTraits symTraitValue, CTFontSymbolicTraits symTraitMask)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A font of another family with the same traits, if there is one.
CT_EXPORT CTFontRef _Nullable CTFontCreateCopyWithFamily(CTFontRef font, CGFloat size, const CGAffineTransform *_Nullable matrix, CFStringRef family)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font to draw a range of a string in: the font itself when it has the characters, a fallback otherwise.
CT_EXPORT CTFontRef CTFontCreateForString(CTFontRef currentFont, CFStringRef string, CFRange range)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font to draw a range of a string in, preferring fallbacks for a language.
CT_EXPORT CTFontRef CTFontCreateForStringWithLanguage(CTFontRef currentFont, CFStringRef string, CFRange range, CFStringRef _Nullable language)
    CT_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));

/// A descriptor that finds the font again.
CT_EXPORT CTFontDescriptorRef CTFontCopyFontDescriptor(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The value of a descriptor attribute for the font, if it has one.
CT_EXPORT CFTypeRef _Nullable CTFontCopyAttribute(CTFontRef font, CFStringRef attribute)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's size in points.
CT_EXPORT CGFloat CTFontGetSize(CTFontRef font) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's matrix, which is the identity unless one was given.
CT_EXPORT CGAffineTransform CTFontGetMatrix(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's traits as bits, with its stylistic class.
CT_EXPORT CTFontSymbolicTraits CTFontGetSymbolicTraits(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's traits: its symbolic bits, and its weight, width and slant.
CT_EXPORT CFDictionaryRef CTFontCopyTraits(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Descriptors of the fonts tried in turn for characters this one lacks, for the languages in order.
CT_EXPORT CFArrayRef _Nullable CTFontCopyDefaultCascadeListForLanguages(CTFontRef font, CFArrayRef _Nullable languagePrefList)
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The font's PostScript name.
CT_EXPORT CFStringRef CTFontCopyPostScriptName(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's family name.
CT_EXPORT CFStringRef CTFontCopyFamilyName(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's full name.
CT_EXPORT CFStringRef CTFontCopyFullName(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's name to show people.
CT_EXPORT CFStringRef CTFontCopyDisplayName(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// One of the font's names, by key.
CT_EXPORT CFStringRef _Nullable CTFontCopyName(CTFontRef font, CFStringRef nameKey)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// One of the font's names in the user's language, and the language it is in.
CT_EXPORT CFStringRef _Nullable CTFontCopyLocalizedName(CTFontRef font, CFStringRef nameKey, CFStringRef _Nullable *_Nullable actualLanguage)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The characters the font has glyphs for.
CT_EXPORT CFCharacterSetRef CTFontCopyCharacterSet(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The encoding that suits the font's characters best.
CT_EXPORT CFStringEncoding CTFontGetStringEncoding(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The languages the font can write.
CT_EXPORT CFArrayRef CTFontCopySupportedLanguages(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Finds the glyphs of UTF-16 characters; false if any has none, whose glyph is then 0.
CT_EXPORT bool CTFontGetGlyphsForCharacters(CTFontRef font, const UniChar characters[_Nonnull], CGGlyph glyphs[_Nonnull], CFIndex count)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How far the font rises above the baseline, scaled to its size.
CT_EXPORT CGFloat CTFontGetAscent(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How far the font goes below the baseline, as a positive number.
CT_EXPORT CGFloat CTFontGetDescent(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The extra space the font asks for between lines.
CT_EXPORT CGFloat CTFontGetLeading(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many of the font's design units make its size.
CT_EXPORT unsigned CTFontGetUnitsPerEm(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How many glyphs the font has.
CT_EXPORT CFIndex CTFontGetGlyphCount(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The box that holds every glyph of the font.
CT_EXPORT CGRect CTFontGetBoundingBox(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Where an underline's middle is, relative to the baseline.
CT_EXPORT CGFloat CTFontGetUnderlinePosition(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How thick an underline is.
CT_EXPORT CGFloat CTFontGetUnderlineThickness(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The font's slant in degrees; negative leans right.
CT_EXPORT CGFloat CTFontGetSlantAngle(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The height of capital letters.
CT_EXPORT CGFloat CTFontGetCapHeight(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The height of lowercase letters without ascenders.
CT_EXPORT CGFloat CTFontGetXHeight(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The glyph of a PostScript glyph name, or 0.
CT_EXPORT CGGlyph CTFontGetGlyphWithName(CTFontRef font, CFStringRef glyphName)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The PostScript name of a glyph.
CT_EXPORT CFStringRef _Nullable CTFontCopyNameForGlyph(CTFontRef font, CGGlyph glyph)
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The box of each glyph, and the box that holds them all.
CT_EXPORT CGRect CTFontGetBoundingRectsForGlyphs(CTFontRef font, CTFontOrientation orientation, const CGGlyph glyphs[_Nonnull], CGRect boundingRects[_Nullable], CFIndex count)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The optical box of each glyph, and the box that holds them all.
CT_EXPORT CGRect CTFontGetOpticalBoundsForGlyphs(CTFontRef font, const CGGlyph glyphs[_Nonnull], CGRect boundingRects[_Nullable], CFIndex count, CFOptionFlags options)
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The advance of each glyph, and their sum.
CT_EXPORT double CTFontGetAdvancesForGlyphs(CTFontRef font, CTFontOrientation orientation, const CGGlyph glyphs[_Nonnull], CGSize advances[_Nullable], CFIndex count)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// How far each glyph moves from its horizontal origin to its vertical one.
CT_EXPORT void CTFontGetVerticalTranslationsForGlyphs(CTFontRef font, const CGGlyph glyphs[_Nonnull], CGSize translations[_Nonnull], CFIndex count)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A glyph's outline, or nothing if it has none.
CT_EXPORT CGPathRef _Nullable CTFontCreatePathForGlyph(CTFontRef font, CGGlyph glyph, const CGAffineTransform *_Nullable matrix)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis identifier.
CT_EXPORT const CFStringRef kCTFontVariationAxisIdentifierKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis minimum value.
CT_EXPORT const CFStringRef kCTFontVariationAxisMinimumValueKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis maximum value.
CT_EXPORT const CFStringRef kCTFontVariationAxisMaximumValueKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis default value.
CT_EXPORT const CFStringRef kCTFontVariationAxisDefaultValueKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis name.
CT_EXPORT const CFStringRef kCTFontVariationAxisNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font variation axis hidden.
CT_EXPORT const CFStringRef kCTFontVariationAxisHiddenKey
    CT_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

/// The font's variation axes, each a dictionary.
CT_EXPORT CFArrayRef _Nullable CTFontCopyVariationAxes(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Where the font is on its variation axes, by axis identifier.
CT_EXPORT CFDictionaryRef _Nullable CTFontCopyVariation(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Font open type feature tag.
CT_EXPORT const CFStringRef kCTFontOpenTypeFeatureTag
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// Font open type feature value.
CT_EXPORT const CFStringRef kCTFontOpenTypeFeatureValue
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// The key for font feature type identifier.
CT_EXPORT const CFStringRef kCTFontFeatureTypeIdentifierKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature type name.
CT_EXPORT const CFStringRef kCTFontFeatureTypeNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature type exclusive.
CT_EXPORT const CFStringRef kCTFontFeatureTypeExclusiveKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature type selectors.
CT_EXPORT const CFStringRef kCTFontFeatureTypeSelectorsKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature selector identifier.
CT_EXPORT const CFStringRef kCTFontFeatureSelectorIdentifierKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature selector name.
CT_EXPORT const CFStringRef kCTFontFeatureSelectorNameKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature selector default.
CT_EXPORT const CFStringRef kCTFontFeatureSelectorDefaultKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature selector setting.
CT_EXPORT const CFStringRef kCTFontFeatureSelectorSettingKey
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The key for font feature sample text.
CT_EXPORT const CFStringRef kCTFontFeatureSampleTextKey
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// The key for font feature tooltip text.
CT_EXPORT const CFStringRef kCTFontFeatureTooltipTextKey
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// The typographic features the font has, each a dictionary.
CT_EXPORT CFArrayRef _Nullable CTFontCopyFeatures(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The features the font was made with.
CT_EXPORT CFArrayRef _Nullable CTFontCopyFeatureSettings(CTFontRef font)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The Core Graphics font behind this one, and a descriptor of what that leaves out.
CT_EXPORT CGFontRef CTFontCopyGraphicsFont(CTFontRef font, CTFontDescriptorRef _Nullable *_Nullable attributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A font from a Core Graphics font, at a size.
CT_EXPORT CTFontRef CTFontCreateWithGraphicsFont(CGFontRef graphicsFont, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontDescriptorRef _Nullable attributes)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

#ifndef ATSFONTREF_DEFINED
/// A reference to a ATS font.
typedef UInt32 ATSFontRef;

#define ATSFONTREF_DEFINED 1
#endif

/// The font's Apple Type Services number.
CT_EXPORT ATSFontRef CTFontGetPlatformFont(CTFontRef font, CTFontDescriptorRef _Nullable *_Nullable attributes)
    CT_DEPRECATED("ATS is deprecated", macos(10.5, 11.0)) CT_UNAVAILABLE(ios, watchos, tvos);

/// A font from an Apple Type Services number.
CT_EXPORT CTFontRef _Nullable CTFontCreateWithPlatformFont(ATSFontRef platformFont, CGFloat size, const CGAffineTransform *_Nullable matrix, CTFontDescriptorRef _Nullable attributes)
    CT_DEPRECATED("ATS is deprecated", macos(10.5, 11.0)) CT_UNAVAILABLE(ios, watchos, tvos);

/// A font from a QuickDraw family name or number, style and size.
CT_EXPORT CTFontRef CTFontCreateWithQuickdrawInstance(ConstStr255Param _Nullable name, int16_t identifier, uint8_t style, CGFloat size)
    CT_DEPRECATED("Quickdraw font references are deprecated", macos(10.5, 10.15)) CT_UNAVAILABLE(ios, watchos, tvos);

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wfour-char-constants"
/// Constants: font table BASE and those like it.
enum {
    /// Font table BASE.
    kCTFontTableBASE = 'BASE',
    /// Font table CBDT.
    kCTFontTableCBDT = 'CBDT',
    /// Font table CBLC.
    kCTFontTableCBLC = 'CBLC',
    /// Font table CFF.
    kCTFontTableCFF = 'CFF ',
    /// Font table CFF 2.
    kCTFontTableCFF2 = 'CFF2',
    /// Font table COLR.
    kCTFontTableCOLR = 'COLR',
    /// Font table CPAL.
    kCTFontTableCPAL = 'CPAL',
    /// Font table DSIG.
    kCTFontTableDSIG = 'DSIG',
    /// Font table EBDT.
    kCTFontTableEBDT = 'EBDT',
    /// Font table EBLC.
    kCTFontTableEBLC = 'EBLC',
    /// Font table EBSC.
    kCTFontTableEBSC = 'EBSC',
    /// Font table GDEF.
    kCTFontTableGDEF = 'GDEF',
    /// Font table GPOS.
    kCTFontTableGPOS = 'GPOS',
    /// Font table GSUB.
    kCTFontTableGSUB = 'GSUB',
    /// Font table HVAR.
    kCTFontTableHVAR = 'HVAR',
    /// Font table JSTF.
    kCTFontTableJSTF = 'JSTF',
    /// Font table LTSH.
    kCTFontTableLTSH = 'LTSH',
    /// Font table MATH.
    kCTFontTableMATH = 'MATH',
    /// Font table MERG.
    kCTFontTableMERG = 'MERG',
    /// Font table MVAR.
    kCTFontTableMVAR = 'MVAR',
    /// Font table OS 2.
    kCTFontTableOS2 = 'OS/2',
    /// Font table PCLT.
    kCTFontTablePCLT = 'PCLT',
    /// Font table STAT.
    kCTFontTableSTAT = 'STAT',
    /// Font table SVG.
    kCTFontTableSVG = 'SVG ',
    /// Font table VDMX.
    kCTFontTableVDMX = 'VDMX',
    /// Font table VORG.
    kCTFontTableVORG = 'VORG',
    /// Font table VVAR.
    kCTFontTableVVAR = 'VVAR',
    /// Font table zapf.
    kCTFontTableZapf = 'Zapf',
    /// Font table acnt.
    kCTFontTableAcnt = 'acnt',
    /// Font table ankr.
    kCTFontTableAnkr = 'ankr',
    /// Font table avar.
    kCTFontTableAvar = 'avar',
    /// Font table bdat.
    kCTFontTableBdat = 'bdat',
    /// Font table bhed.
    kCTFontTableBhed = 'bhed',
    /// Font table bloc.
    kCTFontTableBloc = 'bloc',
    /// Font table bsln.
    kCTFontTableBsln = 'bsln',
    /// Font table cidg.
    kCTFontTableCidg = 'cidg',
    /// Font table cmap.
    kCTFontTableCmap = 'cmap',
    /// Font table cvar.
    kCTFontTableCvar = 'cvar',
    /// Font table cvt.
    kCTFontTableCvt = 'cvt ',
    /// Font table fdsc.
    kCTFontTableFdsc = 'fdsc',
    /// Font table feat.
    kCTFontTableFeat = 'feat',
    /// Font table fmtx.
    kCTFontTableFmtx = 'fmtx',
    /// Font table fond.
    kCTFontTableFond = 'fond',
    /// Font table fpgm.
    kCTFontTableFpgm = 'fpgm',
    /// Font table fvar.
    kCTFontTableFvar = 'fvar',
    /// Font table gasp.
    kCTFontTableGasp = 'gasp',
    /// Font table glyf.
    kCTFontTableGlyf = 'glyf',
    /// Font table gvar.
    kCTFontTableGvar = 'gvar',
    /// Font table hdmx.
    kCTFontTableHdmx = 'hdmx',
    /// Font table head.
    kCTFontTableHead = 'head',
    /// Font table hhea.
    kCTFontTableHhea = 'hhea',
    /// Font table hmtx.
    kCTFontTableHmtx = 'hmtx',
    /// Font table hsty.
    kCTFontTableHsty = 'hsty',
    /// Font table just.
    kCTFontTableJust = 'just',
    /// Font table kern.
    kCTFontTableKern = 'kern',
    /// Font table kerx.
    kCTFontTableKerx = 'kerx',
    /// Font table lcar.
    kCTFontTableLcar = 'lcar',
    /// Font table loca.
    kCTFontTableLoca = 'loca',
    /// Font table ltag.
    kCTFontTableLtag = 'ltag',
    /// Font table maxp.
    kCTFontTableMaxp = 'maxp',
    /// Font table meta.
    kCTFontTableMeta = 'meta',
    /// Font table mort.
    kCTFontTableMort = 'mort',
    /// Font table morx.
    kCTFontTableMorx = 'morx',
    /// Font table name.
    kCTFontTableName = 'name',
    /// Font table opbd.
    kCTFontTableOpbd = 'opbd',
    /// Font table post.
    kCTFontTablePost = 'post',
    /// Font table prep.
    kCTFontTablePrep = 'prep',
    /// Font table prop.
    kCTFontTableProp = 'prop',
    /// Font table sbit.
    kCTFontTableSbit = 'sbit',
    /// Font table sbix.
    kCTFontTableSbix = 'sbix',
    /// Font table trak.
    kCTFontTableTrak = 'trak',
    /// Font table vhea.
    kCTFontTableVhea = 'vhea',
    /// Font table vmtx.
    kCTFontTableVmtx = 'vmtx',
    /// Font table xref.
    kCTFontTableXref = 'xref'
};

/// The type of font table tag.
typedef FourCharCode CTFontTableTag;

#pragma clang diagnostic pop
/// Values for font table options.
typedef CF_OPTIONS(uint32_t, CTFontTableOptions) {
    /// Font table option no options.
    kCTFontTableOptionNoOptions = 0,
    /// Font table option exclude synthetic.
    kCTFontTableOptionExcludeSynthetic CT_ENUM_DEPRECATED("Unsupported", macos(10.5, 10.8), ios(3.2, 6.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = (1 << 0)
};

/// The tags of the tables in the font.
CT_EXPORT CFArrayRef _Nullable CTFontCopyAvailableTables(CTFontRef font, CTFontTableOptions options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Whether the font has a table.
CT_EXPORT bool CTFontHasTable(CTFontRef font, CTFontTableTag tag)
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// The contents of one of the font's tables.
CT_EXPORT CFDataRef _Nullable CTFontCopyTable(CTFontRef font, CTFontTableTag table, CTFontTableOptions options)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Draws glyphs of the font at places in the context's text space.
CT_EXPORT void CTFontDrawGlyphs(CTFontRef font, const CGGlyph glyphs[_Nonnull], const CGPoint positions[_Nonnull], size_t count, CGContextRef context)
    CT_AVAILABLE(macos(10.7), ios(4.2), watchos(2.0), tvos(9.0));

/// Where carets go inside a ligature; returns how many there are.
CT_EXPORT CFIndex CTFontGetLigatureCaretPositions(CTFontRef font, CGGlyph glyph, CGFloat positions[_Nullable], CFIndex maxPositions)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Baseline class roman.
CT_EXPORT const CFStringRef kCTBaselineClassRoman
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline class ideographic centered.
CT_EXPORT const CFStringRef kCTBaselineClassIdeographicCentered
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline class ideographic low.
CT_EXPORT const CFStringRef kCTBaselineClassIdeographicLow
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline class ideographic high.
CT_EXPORT const CFStringRef kCTBaselineClassIdeographicHigh
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline class hanging.
CT_EXPORT const CFStringRef kCTBaselineClassHanging
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline class math.
CT_EXPORT const CFStringRef kCTBaselineClassMath CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline reference font.
CT_EXPORT const CFStringRef kCTBaselineReferenceFont
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Baseline original font.
CT_EXPORT const CFStringRef kCTBaselineOriginalFont
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

#if defined(__OBJC__)
@protocol CTAdaptiveImageProviding;
#endif

#if defined(__OBJC__)
/// The room an adaptive image takes in text of the font.
CT_EXPORT CGRect CTFontGetTypographicBoundsForAdaptiveImageProvider(CTFontRef font, id<CTAdaptiveImageProviding> _Nullable provider)
    CT_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

#else
/// The room an adaptive image takes in text of the font.
CT_EXPORT CGRect CTFontGetTypographicBoundsForAdaptiveImageProvider(CTFontRef font, CFTypeRef _Nullable provider)
    CT_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#endif

#if defined(__OBJC__)
/// Draws an adaptive image as a glyph of the font at a point.
CT_EXPORT void CTFontDrawImageFromAdaptiveImageProviderAtPoint(CTFontRef font, id<CTAdaptiveImageProviding> provider, CGPoint point, CGContextRef context)
    CT_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));

#else
/// Draws an adaptive image as a glyph of the font at a point.
CT_EXPORT void CTFontDrawImageFromAdaptiveImageProviderAtPoint(CTFontRef font, CFTypeRef provider, CGPoint point, CGContextRef context)
    CT_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
#endif

#ifdef __swift__
/// A font by its PostScript name, at a size (0 means 12 points), with no matrix.
static inline CTFontRef _CTFontCreateWithName(CFStringRef name, CGFloat size) CF_SWIFT_NAME(CTFont.init(_:size:));
static inline CTFontRef _CTFontCreateWithName(CFStringRef name, CGFloat size) {
    return CTFontCreateWithName(name, size, NULL);
}

/// A font by its PostScript name, one point in size, so that the matrix alone says how large it is.
static inline CTFontRef _CTFontCreateWithNameAndMatrix(CFStringRef name, CGAffineTransform matrix) CF_SWIFT_NAME(CTFont.init(_:transform:));
static inline CTFontRef _CTFontCreateWithNameAndMatrix(CFStringRef name, CGAffineTransform matrix) {
    return CTFontCreateWithName(name, 1, &matrix);
}

/// The font that best matches a descriptor, at a size (0 takes the descriptor's, or 12 points), with the descriptor's matrix.
static inline CTFontRef _CTFontCreateWithFontDescriptor(CTFontDescriptorRef descriptor, CGFloat size) CF_SWIFT_NAME(CTFont.init(_:size:));
static inline CTFontRef _CTFontCreateWithFontDescriptor(CTFontDescriptorRef descriptor, CGFloat size) {
    return CTFontCreateWithFontDescriptor(descriptor, size, NULL);
}

/// The font that best matches a descriptor, one point in size, whatever the descriptor's, and with the matrix in place of the descriptor's.
static inline CTFontRef _CTFontCreateWithFontDescriptorAndMatrix(CTFontDescriptorRef descriptor, CGAffineTransform matrix) CF_SWIFT_NAME(CTFont.init(_:transform:));
static inline CTFontRef _CTFontCreateWithFontDescriptorAndMatrix(CTFontDescriptorRef descriptor, CGAffineTransform matrix) {
    return CTFontCreateWithFontDescriptor(descriptor, 1, &matrix);
}

/// The interface's font for a use, in the system's language; a size of 0 takes the use's own. A use that isn't one gives no font, though Swift isn't told so.
static inline CTFontRef _CTFontCreateUIFont(CTFontUIFontType uiType, CGFloat size) CF_SWIFT_NAME(CTFont.init(_:size:));
static inline CTFontRef _CTFontCreateUIFont(CTFontUIFontType uiType, CGFloat size) {
    return CTFontCreateUIFontForLanguage(uiType, size, NULL);
}

/// The interface's font for a use, suited to a language, or to the system's without one. A use that isn't one gives no font, though Swift isn't told so.
static inline CTFontRef _CTFontCreateUIFontForLanguage(CTFontUIFontType uiType, CGFloat size, CFStringRef _Nullable language) CF_SWIFT_NAME(CTFont.init(_:size:language:));
static inline CTFontRef _CTFontCreateUIFontForLanguage(CTFontUIFontType uiType, CGFloat size, CFStringRef _Nullable language) {
    return CTFontCreateUIFontForLanguage(uiType, size, language);
}

/// The font to draw a range of a string in: the font itself when it has the characters, a fallback of its size and matrix otherwise.
static inline CTFontRef _CTFontCreateForString(CTFontRef currentFont, CFStringRef string, CFRange range) CF_SWIFT_NAME(CTFont.init(font:string:range:));
static inline CTFontRef _CTFontCreateForString(CTFontRef currentFont, CFStringRef string, CFRange range) {
    return CTFontCreateForString(currentFont, string, range);
}

/// The font to draw a range of a string in, preferring fallbacks for a language, or for the system's without one.
static inline CTFontRef _CTFontCreateForStringWithLanguage(CTFontRef currentFont, CFStringRef string, CFRange range, CFStringRef _Nullable language) CF_SWIFT_NAME(CTFont.init(font:string:range:language:));
static inline CTFontRef _CTFontCreateForStringWithLanguage(CTFontRef currentFont, CFStringRef string, CFRange range, CFStringRef _Nullable language) {
    return CTFontCreateForStringWithLanguage(currentFont, string, range, language);
}
#endif

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
