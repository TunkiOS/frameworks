#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The attribute of text for the foreground color ARGB.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_ForegroundColorARGB API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the background color ARGB.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_BackgroundColorARGB API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the character background color ARGB.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_CharacterBackgroundColorARGB API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the bold style.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_BoldStyle API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the italic style.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_ItalicStyle API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the underline style.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_UnderlineStyle API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the font family name.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_FontFamilyName API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the font family name list.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_FontFamilyNameList API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// The attribute of text for the generic font family name.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_GenericFontFamilyName API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind default.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Default API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Serif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind sans serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_SansSerif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind monospace.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Monospace API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind proportional serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_ProportionalSerif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind proportional sans serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_ProportionalSansSerif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind monospace serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_MonospaceSerif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind monospace sans serif.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_MonospaceSansSerif API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind casual.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Casual API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind cursive.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Cursive API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind fantasy.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_Fantasy API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any font of the kind small capital.
extern const CFStringRef _Nonnull kCMTextMarkupGenericFontName_SmallCapital API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the base font size percentage relative to video height.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_BaseFontSizePercentageRelativeToVideoHeight API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the relative font size.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_RelativeFontSize API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the vertical layout.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_VerticalLayout API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Vertical lines that follow each other from left to right.
extern const CFStringRef _Nonnull kCMTextVerticalLayout_LeftToRight API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Vertical lines that follow each other from right to left.
extern const CFStringRef _Nonnull kCMTextVerticalLayout_RightToLeft API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the alignment.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_Alignment API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Text aligned to the start.
extern const CFStringRef _Nonnull kCMTextMarkupAlignmentType_Start API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Text aligned to the middle.
extern const CFStringRef _Nonnull kCMTextMarkupAlignmentType_Middle API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Text aligned to the end.
extern const CFStringRef _Nonnull kCMTextMarkupAlignmentType_End API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Text aligned to the left.
extern const CFStringRef _Nonnull kCMTextMarkupAlignmentType_Left API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Text aligned to the right.
extern const CFStringRef _Nonnull kCMTextMarkupAlignmentType_Right API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the text position percentage relative to writing direction.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_TextPositionPercentageRelativeToWritingDirection API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the orthogonal line position percentage relative to writing direction.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_OrthogonalLinePositionPercentageRelativeToWritingDirection API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the writing direction size percentage.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_WritingDirectionSizePercentage API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The attribute of text for the character edge style.
extern const CFStringRef _Nonnull kCMTextMarkupAttribute_CharacterEdgeStyle API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Characters with the edge none.
extern const CFStringRef _Nonnull kCMTextMarkupCharacterEdgeStyle_None API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Characters with the edge raised.
extern const CFStringRef _Nonnull kCMTextMarkupCharacterEdgeStyle_Raised API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Characters with the edge depressed.
extern const CFStringRef _Nonnull kCMTextMarkupCharacterEdgeStyle_Depressed API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Characters with the edge uniform.
extern const CFStringRef _Nonnull kCMTextMarkupCharacterEdgeStyle_Uniform API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Characters with the edge drop shadow.
extern const CFStringRef _Nonnull kCMTextMarkupCharacterEdgeStyle_DropShadow API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
