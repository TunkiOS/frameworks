/// CTGlyphInfo: glyphs drawn in place of characters.
#ifndef __CTGLYPHINFO__
#define __CTGLYPHINFO__
#include <CoreText/CTFont.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

#if TARGET_OS_IPHONE
/// A reference to a glyph info.
typedef const struct CF_BRIDGED_TYPE(id) CT_SWIFT_SENDABLE __CTGlyphInfo *CTGlyphInfoRef;

#else
/// A reference to a glyph info.
typedef const struct CF_BRIDGED_TYPE(NSGlyphInfo) CT_SWIFT_SENDABLE __CTGlyphInfo *CTGlyphInfoRef;
#endif

/// The Core Foundation type of glyph infos.
CT_EXPORT CFTypeID CTGlyphInfoGetTypeID(void) CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for character collection.
typedef CF_ENUM(uint16_t, CTCharacterCollection) {
    /// Character collection identity mapping.
    kCTCharacterCollectionIdentityMapping = 0,
    /// Character collection adobe CNS 1.
    kCTCharacterCollectionAdobeCNS1 = 1,
    /// Character collection adobe GB 1.
    kCTCharacterCollectionAdobeGB1 = 2,
    /// Character collection adobe japan 1.
    kCTCharacterCollectionAdobeJapan1 = 3,
    /// Character collection adobe japan 2.
    kCTCharacterCollectionAdobeJapan2 = 4,
    /// Character collection adobe korea 1.
    kCTCharacterCollectionAdobeKorea1 = 5,
    /// Identity mapping character collection.
    kCTIdentityMappingCharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionIdentityMapping,
    /// Adobe CNS 1 character collection.
    kCTAdobeCNS1CharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionAdobeCNS1,
    /// Adobe GB 1 character collection.
    kCTAdobeGB1CharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionAdobeGB1,
    /// Adobe japan 1 character collection.
    kCTAdobeJapan1CharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionAdobeJapan1,
    /// Adobe japan 2 character collection.
    kCTAdobeJapan2CharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionAdobeJapan2,
    /// Adobe korea 1 character collection.
    kCTAdobeKorea1CharacterCollection CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTCharacterCollectionAdobeKorea1
};

/// A glyph to draw in place of a string, by its name in a font.
CT_EXPORT CTGlyphInfoRef _Nullable CTGlyphInfoCreateWithGlyphName(CFStringRef glyphName, CTFontRef font, CFStringRef baseString)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A glyph to draw in place of a string, by its index in a font.
CT_EXPORT CTGlyphInfoRef _Nullable CTGlyphInfoCreateWithGlyph(CGGlyph glyph, CTFontRef font, CFStringRef baseString)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A glyph to draw in place of a string, by its number in a character collection.
CT_EXPORT CTGlyphInfoRef _Nullable CTGlyphInfoCreateWithCharacterIdentifier(CGFontIndex cid, CTCharacterCollection collection, CFStringRef baseString)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The glyph's name, if it was made from one.
CT_EXPORT CFStringRef _Nullable CTGlyphInfoGetGlyphName(CTGlyphInfoRef glyphInfo)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The glyph's index, if it was made from one, or 0.
CT_EXPORT CGGlyph CTGlyphInfoGetGlyph(CTGlyphInfoRef glyphInfo)
    CT_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));

/// The glyph's number in its character collection.
CT_EXPORT CGFontIndex CTGlyphInfoGetCharacterIdentifier(CTGlyphInfoRef glyphInfo)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The collection the glyph's number is in.
CT_EXPORT CTCharacterCollection CTGlyphInfoGetCharacterCollection(CTGlyphInfoRef glyphInfo)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
