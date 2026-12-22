/// CTRubyAnnotation: small text beside other text that says how to read it.
#ifndef __CTRUBYANNOTATION__
#define __CTRUBYANNOTATION__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a ruby annotation.
typedef const struct CF_BRIDGED_TYPE(id) __CTRubyAnnotation *CTRubyAnnotationRef;

/// The Core Foundation type of ruby annotations.
CT_EXPORT CFTypeID CTRubyAnnotationGetTypeID(void)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// Values for ruby alignment.
typedef CF_ENUM(uint8_t, CTRubyAlignment) {
    /// Ruby alignment invalid.
    kCTRubyAlignmentInvalid = (uint8_t)-1,
    /// Ruby alignment auto.
    kCTRubyAlignmentAuto = 0,
    /// Ruby alignment start.
    kCTRubyAlignmentStart = 1,
    /// Ruby alignment center.
    kCTRubyAlignmentCenter = 2,
    /// Ruby alignment end.
    kCTRubyAlignmentEnd = 3,
    /// Ruby alignment distribute letter.
    kCTRubyAlignmentDistributeLetter = 4,
    /// Ruby alignment distribute space.
    kCTRubyAlignmentDistributeSpace = 5,
    /// Ruby alignment line edge.
    kCTRubyAlignmentLineEdge = 6
} CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// Values for ruby overhang.
typedef CF_ENUM(uint8_t, CTRubyOverhang) {
    /// Ruby overhang invalid.
    kCTRubyOverhangInvalid = (uint8_t)-1,
    /// Ruby overhang auto.
    kCTRubyOverhangAuto = 0,
    /// Ruby overhang start.
    kCTRubyOverhangStart = 1,
    /// Ruby overhang end.
    kCTRubyOverhangEnd = 2,
    /// Ruby overhang none.
    kCTRubyOverhangNone = 3
} CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// Values for ruby position.
typedef CF_ENUM(uint8_t, CTRubyPosition) {
    /// Ruby position before.
    kCTRubyPositionBefore = 0,
    /// Ruby position after.
    kCTRubyPositionAfter = 1,
    /// Ruby position inter character.
    kCTRubyPositionInterCharacter = 2,
    /// Ruby position inline.
    kCTRubyPositionInline = 3,
    /// Ruby position count.
    kCTRubyPositionCount
} CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// A ruby annotation with text for each position.
CT_EXPORT CTRubyAnnotationRef CTRubyAnnotationCreate(CTRubyAlignment alignment, CTRubyOverhang overhang, CGFloat sizeFactor, CFStringRef _Nullable text[_Nonnull kCTRubyPositionCount])
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// The attribute for ruby annotation size factor.
CT_EXPORT const CFStringRef kCTRubyAnnotationSizeFactorAttributeName
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// The attribute for ruby annotation scale to fit.
CT_EXPORT const CFStringRef kCTRubyAnnotationScaleToFitAttributeName
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// A ruby annotation with one text, drawn with attributes.
CT_EXPORT CTRubyAnnotationRef CTRubyAnnotationCreateWithAttributes(CTRubyAlignment alignment, CTRubyOverhang overhang, CTRubyPosition position, CFStringRef string, CFDictionaryRef attributes)
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// A copy of a ruby annotation.
CT_EXPORT CTRubyAnnotationRef CTRubyAnnotationCreateCopy(CTRubyAnnotationRef rubyAnnotation)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// How the ruby text lines up with its base.
CT_EXPORT CTRubyAlignment CTRubyAnnotationGetAlignment(CTRubyAnnotationRef rubyAnnotation)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// Whether the ruby text may hang over its neighbors.
CT_EXPORT CTRubyOverhang CTRubyAnnotationGetOverhang(CTRubyAnnotationRef rubyAnnotation)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// The ruby text's size as a part of its base's.
CT_EXPORT CGFloat CTRubyAnnotationGetSizeFactor(CTRubyAnnotationRef rubyAnnotation)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// The ruby text at a position, if there is any.
CT_EXPORT CFStringRef _Nullable CTRubyAnnotationGetTextForPosition(CTRubyAnnotationRef rubyAnnotation, CTRubyPosition position)
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
