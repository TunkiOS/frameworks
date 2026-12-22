/// CTStringAttributes: the attributes of attributed strings Core Text reads.
#ifndef __CTSTRINGATTRIBUTES__
#define __CTSTRINGATTRIBUTES__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// The attribute for font.
CT_EXPORT const CFStringRef kCTFontAttributeName CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for foreground color from context.
CT_EXPORT const CFStringRef kCTForegroundColorFromContextAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for kern.
CT_EXPORT const CFStringRef kCTKernAttributeName CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for tracking.
CT_EXPORT const CFStringRef kCTTrackingAttributeName
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// The attribute for ligature.
CT_EXPORT const CFStringRef kCTLigatureAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for foreground color.
CT_EXPORT const CFStringRef kCTForegroundColorAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for background color.
CT_EXPORT const CFStringRef kCTBackgroundColorAttributeName
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// The attribute for paragraph style.
CT_EXPORT const CFStringRef kCTParagraphStyleAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for stroke width.
CT_EXPORT const CFStringRef kCTStrokeWidthAttributeName
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for stroke color.
CT_EXPORT const CFStringRef kCTStrokeColorAttributeName
    CT_AVAILABLE(macos(10.6), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for underline style.
CT_EXPORT const CFStringRef kCTUnderlineStyleAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for superscript.
CT_EXPORT const CFStringRef kCTSuperscriptAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for underline color.
CT_EXPORT const CFStringRef kCTUnderlineColorAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for vertical forms.
CT_EXPORT const CFStringRef kCTVerticalFormsAttributeName
    CT_AVAILABLE(macos(10.5), ios(4.3), watchos(2.0), tvos(9.0));

/// The attribute for horizontal in vertical forms.
CT_EXPORT const CFStringRef kCTHorizontalInVerticalFormsAttributeName
    CT_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));

/// The attribute for glyph info.
CT_EXPORT const CFStringRef kCTGlyphInfoAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// The attribute for character shape.
CT_EXPORT const CFStringRef kCTCharacterShapeAttributeName
    CT_DEPRECATED("Use feature type kCharacterShapeType with the appropriate selector", macos(10.5, 10.11), ios(3.2, 9.0), watchos(2.0, 2.0), tvos(9.0, 9.0));

/// The attribute for language.
CT_EXPORT const CFStringRef kCTLanguageAttributeName
    CT_AVAILABLE(macos(10.9), ios(7.0), watchos(2.0), tvos(9.0));

/// The attribute for run delegate.
CT_EXPORT const CFStringRef kCTRunDelegateAttributeName
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for underline style.
typedef CF_OPTIONS(int32_t, CTUnderlineStyle) {
    /// Underline style none.
    kCTUnderlineStyleNone = 0x00,
    /// Underline style single.
    kCTUnderlineStyleSingle = 0x01,
    /// Underline style thick.
    kCTUnderlineStyleThick = 0x02,
    /// Underline style double.
    kCTUnderlineStyleDouble = 0x09
};

/// Values for underline style modifiers.
typedef CF_OPTIONS(int32_t, CTUnderlineStyleModifiers) {
    /// Underline pattern solid.
    kCTUnderlinePatternSolid = 0x0000,
    /// Underline pattern dot.
    kCTUnderlinePatternDot = 0x0100,
    /// Underline pattern dash.
    kCTUnderlinePatternDash = 0x0200,
    /// Underline pattern dash dot.
    kCTUnderlinePatternDashDot = 0x0300,
    /// Underline pattern dash dot dot.
    kCTUnderlinePatternDashDotDot = 0x0400
};

/// The attribute for baseline class.
CT_EXPORT const CFStringRef kCTBaselineClassAttributeName
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The attribute for baseline info.
CT_EXPORT const CFStringRef kCTBaselineInfoAttributeName
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The attribute for baseline reference info.
CT_EXPORT const CFStringRef kCTBaselineReferenceInfoAttributeName
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// The attribute for baseline offset.
CT_EXPORT const CFStringRef kCTBaselineOffsetAttributeName
    CT_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

/// The attribute for writing direction.
CT_EXPORT const CFStringRef kCTWritingDirectionAttributeName
    CT_AVAILABLE(macos(10.8), ios(6.0), watchos(2.0), tvos(9.0));

/// Constants: writing direction embedding and those like it.
enum {
    /// Writing direction embedding.
    kCTWritingDirectionEmbedding = (0 << 1),
    /// Writing direction override.
    kCTWritingDirectionOverride = (1 << 1)
};

/// The attribute for ruby annotation.
CT_EXPORT const CFStringRef kCTRubyAnnotationAttributeName
    CT_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0));

/// The attribute for adaptive image provider.
CT_EXPORT const CFStringRef kCTAdaptiveImageProviderAttributeName
    CT_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
#endif
