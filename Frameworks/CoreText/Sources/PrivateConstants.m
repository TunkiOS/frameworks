#import <CoreText/CoreText.h>

// Constants the system's library exports and no header of the SDK declares. SwiftUICore, which UIKit loads, is
// bound to them, so a program needs them here to start.
// QUIRK: the values were read from the exported symbols of the system's library on macOS and Mac Catalyst 27.0;
// checkPrivateConstants pins them, and is run over the system's library too.

const CFStringRef kCTFontCodableVariationAttribute = CFSTR("NSCTFontCodableVariationAttribute");
const CFStringRef kCTFontContentSizeCategoryAccessibilityL = CFSTR("UICTContentSizeCategoryAccessibilityL");
const CFStringRef kCTFontContentSizeCategoryAccessibilityM = CFSTR("UICTContentSizeCategoryAccessibilityM");
const CFStringRef kCTFontContentSizeCategoryAccessibilityXL = CFSTR("UICTContentSizeCategoryAccessibilityXL");
const CFStringRef kCTFontContentSizeCategoryAccessibilityXXL = CFSTR("UICTContentSizeCategoryAccessibilityXXL");
const CFStringRef kCTFontContentSizeCategoryAccessibilityXXXL = CFSTR("UICTContentSizeCategoryAccessibilityXXXL");
const CFStringRef kCTFontContentSizeCategoryL = CFSTR("UICTContentSizeCategoryL");
const CFStringRef kCTFontContentSizeCategoryM = CFSTR("UICTContentSizeCategoryM");
const CFStringRef kCTFontContentSizeCategoryS = CFSTR("UICTContentSizeCategoryS");
const CFStringRef kCTFontContentSizeCategoryXL = CFSTR("UICTContentSizeCategoryXL");
const CFStringRef kCTFontContentSizeCategoryXS = CFSTR("UICTContentSizeCategoryXS");
const CFStringRef kCTFontContentSizeCategoryXXL = CFSTR("UICTContentSizeCategoryXXL");
const CFStringRef kCTFontContentSizeCategoryXXXL = CFSTR("UICTContentSizeCategoryXXXL");
const CFStringRef kCTFontFallbackOptionAttribute = CFSTR("NSCTFontFallbackOptionAttribute");
const CFStringRef kCTFontGradeTrait = CFSTR("NSCTFontGradeTrait");
const CFStringRef kCTFontLanguageAwareLineHeightRatioAttribute = CFSTR("CTFontLanguageAwareLineHeightRatioAttribute");
const CFStringRef kCTFontLegibilityWeightAttribute = CFSTR("CTFontLegibilityWeightAttribute");
const CFStringRef kCTFontLineSpacingOverrideAttribute = CFSTR("CTFontLineSpacingOverrideAttribute");
const CFStringRef kCTFontReferenceURLAttribute = CFSTR("NSCTFontReferenceURLAttribute");
const CFStringRef kCTFontSizeCategoryAttribute = CFSTR("NSCTFontSizeCategoryAttribute");
const CFStringRef kCTFontTextStylePlatformAttribute = CFSTR("NSCTFontTextStylePlatformAttribute");
const CFStringRef kCTFontTextStyleTraitsAttribute = CFSTR("NSCTFontTextStyleTraitsAttribute");
const CFStringRef kCTFontUIFontDesignCompact = CFSTR("NSCTFontUIFontDesignCompact");
const CFStringRef kCTFontUIFontDesignCompactRounded = CFSTR("NSCTFontUIFontDesignCompactRounded");
const CFStringRef kCTFontUIFontDesignCompactSoft = CFSTR("NSCTFontUIFontDesignCompactSoft");
const CFStringRef kCTFontUIFontDesignDefault = CFSTR("NSCTFontUIFontDesignDefault");
const CFStringRef kCTFontUIFontDesignMonospaced = CFSTR("NSCTFontUIFontDesignMonospaced");
const CFStringRef kCTFontUIFontDesignRounded = CFSTR("NSCTFontUIFontDesignRounded");
const CFStringRef kCTFontUIFontDesignSerif = CFSTR("NSCTFontUIFontDesignSerif");
const CFStringRef kCTFontUIFontDesignSoft = CFSTR("NSCTFontUIFontDesignSoft");
const CFStringRef kCTFontUIFontDesignTrait = CFSTR("NSCTFontUIFontDesignTrait");
const CFStringRef kCTFontUnscaledTrackingAttribute = CFSTR("NSCTFontUnscaledTrackingAttribute");
const CFStringRef kCTTextScaleRatioAttributeName = CFSTR("NSTextScaleRatio");
const CFStringRef kCTUIFontTextStyleBody = CFSTR("UICTFontTextStyleBody");
const CFStringRef kCTUIFontTextStyleCallout = CFSTR("UICTFontTextStyleCallout");
const CFStringRef kCTUIFontTextStyleCaption1 = CFSTR("UICTFontTextStyleCaption1");
const CFStringRef kCTUIFontTextStyleCaption2 = CFSTR("UICTFontTextStyleCaption2");
const CFStringRef kCTUIFontTextStyleCaption3 = CFSTR("UICTFontTextStyleCaption3");
const CFStringRef kCTUIFontTextStyleExtraLargeTitle = CFSTR("UICTFontTextStyleExtraLargeTitle");
const CFStringRef kCTUIFontTextStyleExtraLargeTitle2 = CFSTR("UICTFontTextStyleExtraLargeTitle2");
const CFStringRef kCTUIFontTextStyleFootnote = CFSTR("UICTFontTextStyleFootnote");
const CFStringRef kCTUIFontTextStyleFootnote2 = CFSTR("UICTFontTextStyleFootnote2");
const CFStringRef kCTUIFontTextStyleHeadline = CFSTR("UICTFontTextStyleHeadline");
const CFStringRef kCTUIFontTextStyleSubhead = CFSTR("UICTFontTextStyleSubhead");
const CFStringRef kCTUIFontTextStyleTitle0 = CFSTR("UICTFontTextStyleTitle0");
const CFStringRef kCTUIFontTextStyleTitle1 = CFSTR("UICTFontTextStyleTitle1");
const CFStringRef kCTUIFontTextStyleTitle2 = CFSTR("UICTFontTextStyleTitle2");
const CFStringRef kCTUIFontTextStyleTitle3 = CFSTR("UICTFontTextStyleTitle3");

// Weights and widths, as traits.
const CGFloat kCTFontWeightHeavy = 0.56f;
const CGFloat kCTFontWeightRegular = 0;
const CGFloat kCTFontWidthCompressed = -0.3;
const CGFloat kCTFontWidthCondensed = -0.2;
const CGFloat kCTFontWidthExpanded = 0.2;
const CGFloat kCTFontWidthStandard = 0;
