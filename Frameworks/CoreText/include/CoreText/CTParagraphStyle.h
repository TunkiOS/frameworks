/// CTParagraphStyle: how paragraphs are set.
#ifndef __CTPARAGRAPHSTYLE__
#define __CTPARAGRAPHSTYLE__
#include <CoreText/CTDefines.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>
CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/// A reference to a paragraph style.
typedef const struct CF_RELATED_TYPE(NSParagraphStyle,,) __CTParagraphStyle *CTParagraphStyleRef;

/// The Core Foundation type of paragraph styles.
CT_EXPORT CFTypeID CTParagraphStyleGetTypeID(void)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Values for text alignment.
typedef CF_ENUM(uint8_t, CTTextAlignment) {
    /// Text alignment left.
    kCTTextAlignmentLeft = 0,
    /// Text alignment right.
    kCTTextAlignmentRight = 1,
    /// Text alignment center.
    kCTTextAlignmentCenter = 2,
    /// Text alignment justified.
    kCTTextAlignmentJustified = 3,
    /// Text alignment natural.
    kCTTextAlignmentNatural = 4,
    /// Left text alignment.
    kCTLeftTextAlignment CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTTextAlignmentLeft,
    /// Right text alignment.
    kCTRightTextAlignment CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTTextAlignmentRight,
    /// Center text alignment.
    kCTCenterTextAlignment CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTTextAlignmentCenter,
    /// Justified text alignment.
    kCTJustifiedTextAlignment CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTTextAlignmentJustified,
    /// Natural text alignment.
    kCTNaturalTextAlignment CT_ENUM_DEPRECATED("Deprecated", macos(10.5, 10.11), ios(3.2, 9.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = kCTTextAlignmentNatural
};

/// Values for line break mode.
typedef CF_ENUM(uint8_t, CTLineBreakMode) {
    /// Line break by word wrapping.
    kCTLineBreakByWordWrapping = 0,
    /// Line break by char wrapping.
    kCTLineBreakByCharWrapping = 1,
    /// Line break by clipping.
    kCTLineBreakByClipping = 2,
    /// Line break by truncating head.
    kCTLineBreakByTruncatingHead = 3,
    /// Line break by truncating tail.
    kCTLineBreakByTruncatingTail = 4,
    /// Line break by truncating middle.
    kCTLineBreakByTruncatingMiddle = 5
};

/// Values for writing direction.
typedef CF_ENUM(int8_t, CTWritingDirection) {
    /// Writing direction natural.
    kCTWritingDirectionNatural = -1,
    /// Writing direction left to right.
    kCTWritingDirectionLeftToRight = 0,
    /// Writing direction right to left.
    kCTWritingDirectionRightToLeft = 1
};

/// Values for paragraph style specifier.
typedef CF_ENUM(uint32_t, CTParagraphStyleSpecifier) {
    /// Paragraph style specifier alignment.
    kCTParagraphStyleSpecifierAlignment = 0,
    /// Paragraph style specifier first line head indent.
    kCTParagraphStyleSpecifierFirstLineHeadIndent = 1,
    /// Paragraph style specifier head indent.
    kCTParagraphStyleSpecifierHeadIndent = 2,
    /// Paragraph style specifier tail indent.
    kCTParagraphStyleSpecifierTailIndent = 3,
    /// Paragraph style specifier tab stops.
    kCTParagraphStyleSpecifierTabStops = 4,
    /// Paragraph style specifier default tab interval.
    kCTParagraphStyleSpecifierDefaultTabInterval = 5,
    /// Paragraph style specifier line break mode.
    kCTParagraphStyleSpecifierLineBreakMode = 6,
    /// Paragraph style specifier line height multiple.
    kCTParagraphStyleSpecifierLineHeightMultiple = 7,
    /// Paragraph style specifier maximum line height.
    kCTParagraphStyleSpecifierMaximumLineHeight = 8,
    /// Paragraph style specifier minimum line height.
    kCTParagraphStyleSpecifierMinimumLineHeight = 9,
    /// Paragraph style specifier line spacing.
    kCTParagraphStyleSpecifierLineSpacing CT_ENUM_DEPRECATED("See documentation for replacements", macos(10.5, 10.8), ios(3.2, 6.0)) CT_ENUM_UNAVAILABLE(watchos, tvos) = 10,
    /// Paragraph style specifier paragraph spacing.
    kCTParagraphStyleSpecifierParagraphSpacing = 11,
    /// Paragraph style specifier paragraph spacing before.
    kCTParagraphStyleSpecifierParagraphSpacingBefore = 12,
    /// Paragraph style specifier base writing direction.
    kCTParagraphStyleSpecifierBaseWritingDirection = 13,
    /// Paragraph style specifier maximum line spacing.
    kCTParagraphStyleSpecifierMaximumLineSpacing = 14,
    /// Paragraph style specifier minimum line spacing.
    kCTParagraphStyleSpecifierMinimumLineSpacing = 15,
    /// Paragraph style specifier line spacing adjustment.
    kCTParagraphStyleSpecifierLineSpacingAdjustment = 16,
    /// Paragraph style specifier line bounds options.
    kCTParagraphStyleSpecifierLineBoundsOptions = 17,
    /// Paragraph style specifier count.
    kCTParagraphStyleSpecifierCount
};

/// The layout of paragraph style setting.
typedef struct CTParagraphStyleSetting {
    CTParagraphStyleSpecifier spec;
    size_t valueSize;
    const void * value;
} CTParagraphStyleSetting;

/// A paragraph style of settings.
CT_EXPORT CTParagraphStyleRef CTParagraphStyleCreate(const CTParagraphStyleSetting *_Nullable settings, size_t settingCount)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// A copy of a paragraph style.
CT_EXPORT CTParagraphStyleRef CTParagraphStyleCreateCopy(CTParagraphStyleRef paragraphStyle)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));

/// Copies a setting's value into a buffer; false if the style has none or the size is wrong.
CT_EXPORT bool CTParagraphStyleGetValueForSpecifier(CTParagraphStyleRef paragraphStyle, CTParagraphStyleSpecifier spec, size_t valueBufferSize, void *valueBuffer)
    CT_AVAILABLE(macos(10.5), ios(3.2), watchos(2.0), tvos(9.0));
CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED
#endif
