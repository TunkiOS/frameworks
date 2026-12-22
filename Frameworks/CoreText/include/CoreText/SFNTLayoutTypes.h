/// SFNTLayoutTypes: the layout tables of Apple Advanced Typography fonts.
#ifndef __SFNTLAYOUTTYPES__
#define __SFNTLAYOUTTYPES__
#include <TargetConditionals.h>
#include <os/availability.h>
#if !TARGET_OS_WIN32
#include <MacTypes.h>
#elif !defined(__MACTYPES__)
/// The type of fixed.
typedef SInt32 Fixed;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)
/// Constants: all typographic features type and those like it.
enum {
    /// All typographic features type.
    kAllTypographicFeaturesType = 0,
    /// Ligatures type.
    kLigaturesType = 1,
    /// Cursive connection type.
    kCursiveConnectionType = 2,
    /// Letter case type.
    kLetterCaseType = 3,
    /// Vertical substitution type.
    kVerticalSubstitutionType = 4,
    /// Linguistic rearrangement type.
    kLinguisticRearrangementType = 5,
    /// Number spacing type.
    kNumberSpacingType = 6,
    /// Smart swash type.
    kSmartSwashType = 8,
    /// Diacritics type.
    kDiacriticsType = 9,
    /// Vertical position type.
    kVerticalPositionType = 10,
    /// Fractions type.
    kFractionsType = 11,
    /// Overlapping characters type.
    kOverlappingCharactersType = 13,
    /// Typographic extras type.
    kTypographicExtrasType = 14,
    /// Mathematical extras type.
    kMathematicalExtrasType = 15,
    /// Ornament sets type.
    kOrnamentSetsType = 16,
    /// Character alternatives type.
    kCharacterAlternativesType = 17,
    /// Design complexity type.
    kDesignComplexityType = 18,
    /// Style options type.
    kStyleOptionsType = 19,
    /// Character shape type.
    kCharacterShapeType = 20,
    /// Number case type.
    kNumberCaseType = 21,
    /// Text spacing type.
    kTextSpacingType = 22,
    /// Transliteration type.
    kTransliterationType = 23,
    /// Annotation type.
    kAnnotationType = 24,
    /// Kana spacing type.
    kKanaSpacingType = 25,
    /// Ideographic spacing type.
    kIdeographicSpacingType = 26,
    /// Unicode decomposition type.
    kUnicodeDecompositionType = 27,
    /// Ruby kana type.
    kRubyKanaType = 28,
    /// CJK symbol alternatives type.
    kCJKSymbolAlternativesType = 29,
    /// Ideographic alternatives type.
    kIdeographicAlternativesType = 30,
    /// CJK vertical roman placement type.
    kCJKVerticalRomanPlacementType = 31,
    /// Italic CJK roman type.
    kItalicCJKRomanType = 32,
    /// Case sensitive layout type.
    kCaseSensitiveLayoutType = 33,
    /// Alternate kana type.
    kAlternateKanaType = 34,
    /// Stylistic alternatives type.
    kStylisticAlternativesType = 35,
    /// Contextual alternates type.
    kContextualAlternatesType = 36,
    /// Lower case type.
    kLowerCaseType = 37,
    /// Upper case type.
    kUpperCaseType = 38,
    /// Language tag type.
    kLanguageTagType = 39,
    /// CJK roman spacing type.
    kCJKRomanSpacingType = 103,
    /// Last feature type.
    kLastFeatureType = -1
};

/// Constants: all type features on selector and those like it.
enum {
    /// All type features on selector.
    kAllTypeFeaturesOnSelector = 0,
    /// All type features off selector.
    kAllTypeFeaturesOffSelector = 1
};

/// Constants: required ligatures on selector and those like it.
enum {
    /// Required ligatures on selector.
    kRequiredLigaturesOnSelector = 0,
    /// Required ligatures off selector.
    kRequiredLigaturesOffSelector = 1,
    /// Common ligatures on selector.
    kCommonLigaturesOnSelector = 2,
    /// Common ligatures off selector.
    kCommonLigaturesOffSelector = 3,
    /// Rare ligatures on selector.
    kRareLigaturesOnSelector = 4,
    /// Rare ligatures off selector.
    kRareLigaturesOffSelector = 5,
    /// Logos on selector.
    kLogosOnSelector = 6,
    /// Logos off selector.
    kLogosOffSelector = 7,
    /// Rebus pictures on selector.
    kRebusPicturesOnSelector = 8,
    /// Rebus pictures off selector.
    kRebusPicturesOffSelector = 9,
    /// Diphthong ligatures on selector.
    kDiphthongLigaturesOnSelector = 10,
    /// Diphthong ligatures off selector.
    kDiphthongLigaturesOffSelector = 11,
    /// Squared ligatures on selector.
    kSquaredLigaturesOnSelector = 12,
    /// Squared ligatures off selector.
    kSquaredLigaturesOffSelector = 13,
    /// Abbrev squared ligatures on selector.
    kAbbrevSquaredLigaturesOnSelector = 14,
    /// Abbrev squared ligatures off selector.
    kAbbrevSquaredLigaturesOffSelector = 15,
    /// Symbol ligatures on selector.
    kSymbolLigaturesOnSelector = 16,
    /// Symbol ligatures off selector.
    kSymbolLigaturesOffSelector = 17,
    /// Contextual ligatures on selector.
    kContextualLigaturesOnSelector = 18,
    /// Contextual ligatures off selector.
    kContextualLigaturesOffSelector = 19,
    /// Historical ligatures on selector.
    kHistoricalLigaturesOnSelector = 20,
    /// Historical ligatures off selector.
    kHistoricalLigaturesOffSelector = 21
};

/// Constants: unconnected selector and those like it.
enum {
    /// Unconnected selector.
    kUnconnectedSelector = 0,
    /// Partially connected selector.
    kPartiallyConnectedSelector = 1,
    /// Cursive selector.
    kCursiveSelector = 2
};

/// Constants: upper and lower case selector and those like it.
enum {
    /// Upper and lower case selector.
    kUpperAndLowerCaseSelector = 0,
    /// All caps selector.
    kAllCapsSelector = 1,
    /// All lower case selector.
    kAllLowerCaseSelector = 2,
    /// Small caps selector.
    kSmallCapsSelector = 3,
    /// Initial caps selector.
    kInitialCapsSelector = 4,
    /// Initial caps and small caps selector.
    kInitialCapsAndSmallCapsSelector = 5
};

/// Constants: substitute vertical forms on selector and those like it.
enum {
    /// Substitute vertical forms on selector.
    kSubstituteVerticalFormsOnSelector = 0,
    /// Substitute vertical forms off selector.
    kSubstituteVerticalFormsOffSelector = 1
};

/// Constants: linguistic rearrangement on selector and those like it.
enum {
    /// Linguistic rearrangement on selector.
    kLinguisticRearrangementOnSelector = 0,
    /// Linguistic rearrangement off selector.
    kLinguisticRearrangementOffSelector = 1
};

/// Constants: monospaced numbers selector and those like it.
enum {
    /// Monospaced numbers selector.
    kMonospacedNumbersSelector = 0,
    /// Proportional numbers selector.
    kProportionalNumbersSelector = 1,
    /// Third width numbers selector.
    kThirdWidthNumbersSelector = 2,
    /// Quarter width numbers selector.
    kQuarterWidthNumbersSelector = 3
};

/// Constants: word initial swashes on selector and those like it.
enum {
    /// Word initial swashes on selector.
    kWordInitialSwashesOnSelector = 0,
    /// Word initial swashes off selector.
    kWordInitialSwashesOffSelector = 1,
    /// Word final swashes on selector.
    kWordFinalSwashesOnSelector = 2,
    /// Word final swashes off selector.
    kWordFinalSwashesOffSelector = 3,
    /// Line initial swashes on selector.
    kLineInitialSwashesOnSelector = 4,
    /// Line initial swashes off selector.
    kLineInitialSwashesOffSelector = 5,
    /// Line final swashes on selector.
    kLineFinalSwashesOnSelector = 6,
    /// Line final swashes off selector.
    kLineFinalSwashesOffSelector = 7,
    /// Non final swashes on selector.
    kNonFinalSwashesOnSelector = 8,
    /// Non final swashes off selector.
    kNonFinalSwashesOffSelector = 9
};

/// Constants: show diacritics selector and those like it.
enum {
    /// Show diacritics selector.
    kShowDiacriticsSelector = 0,
    /// Hide diacritics selector.
    kHideDiacriticsSelector = 1,
    /// Decompose diacritics selector.
    kDecomposeDiacriticsSelector = 2
};

/// Constants: normal position selector and those like it.
enum {
    /// Normal position selector.
    kNormalPositionSelector = 0,
    /// Superiors selector.
    kSuperiorsSelector = 1,
    /// Inferiors selector.
    kInferiorsSelector = 2,
    /// Ordinals selector.
    kOrdinalsSelector = 3,
    /// Scientific inferiors selector.
    kScientificInferiorsSelector = 4
};

/// Constants: no fractions selector and those like it.
enum {
    /// No fractions selector.
    kNoFractionsSelector = 0,
    /// Vertical fractions selector.
    kVerticalFractionsSelector = 1,
    /// Diagonal fractions selector.
    kDiagonalFractionsSelector = 2
};

/// Constants: prevent overlap on selector and those like it.
enum {
    /// Prevent overlap on selector.
    kPreventOverlapOnSelector = 0,
    /// Prevent overlap off selector.
    kPreventOverlapOffSelector = 1
};

/// Constants: hyphens to em dash on selector and those like it.
enum {
    /// Hyphens to em dash on selector.
    kHyphensToEmDashOnSelector = 0,
    /// Hyphens to em dash off selector.
    kHyphensToEmDashOffSelector = 1,
    /// Hyphen to en dash on selector.
    kHyphenToEnDashOnSelector = 2,
    /// Hyphen to en dash off selector.
    kHyphenToEnDashOffSelector = 3,
    /// Slashed zero on selector.
    kSlashedZeroOnSelector = 4,
    /// Slashed zero off selector.
    kSlashedZeroOffSelector = 5,
    /// Form interrobang on selector.
    kFormInterrobangOnSelector = 6,
    /// Form interrobang off selector.
    kFormInterrobangOffSelector = 7,
    /// Smart quotes on selector.
    kSmartQuotesOnSelector = 8,
    /// Smart quotes off selector.
    kSmartQuotesOffSelector = 9,
    /// Periods to ellipsis on selector.
    kPeriodsToEllipsisOnSelector = 10,
    /// Periods to ellipsis off selector.
    kPeriodsToEllipsisOffSelector = 11
};

/// Constants: hyphen to minus on selector and those like it.
enum {
    /// Hyphen to minus on selector.
    kHyphenToMinusOnSelector = 0,
    /// Hyphen to minus off selector.
    kHyphenToMinusOffSelector = 1,
    /// Asterisk to multiply on selector.
    kAsteriskToMultiplyOnSelector = 2,
    /// Asterisk to multiply off selector.
    kAsteriskToMultiplyOffSelector = 3,
    /// Slash to divide on selector.
    kSlashToDivideOnSelector = 4,
    /// Slash to divide off selector.
    kSlashToDivideOffSelector = 5,
    /// Inequality ligatures on selector.
    kInequalityLigaturesOnSelector = 6,
    /// Inequality ligatures off selector.
    kInequalityLigaturesOffSelector = 7,
    /// Exponents on selector.
    kExponentsOnSelector = 8,
    /// Exponents off selector.
    kExponentsOffSelector = 9,
    /// Mathematical greek on selector.
    kMathematicalGreekOnSelector = 10,
    /// Mathematical greek off selector.
    kMathematicalGreekOffSelector = 11
};

/// Constants: no ornaments selector and those like it.
enum {
    /// No ornaments selector.
    kNoOrnamentsSelector = 0,
    /// Dingbats selector.
    kDingbatsSelector = 1,
    /// Pi characters selector.
    kPiCharactersSelector = 2,
    /// Fleurons selector.
    kFleuronsSelector = 3,
    /// Decorative borders selector.
    kDecorativeBordersSelector = 4,
    /// International symbols selector.
    kInternationalSymbolsSelector = 5,
    /// Math symbols selector.
    kMathSymbolsSelector = 6
};

/// A constant for no alternates selector.
enum {
    /// No alternates selector.
    kNoAlternatesSelector = 0
};

/// Constants: design level 1 selector and those like it.
enum {
    /// Design level 1 selector.
    kDesignLevel1Selector = 0,
    /// Design level 2 selector.
    kDesignLevel2Selector = 1,
    /// Design level 3 selector.
    kDesignLevel3Selector = 2,
    /// Design level 4 selector.
    kDesignLevel4Selector = 3,
    /// Design level 5 selector.
    kDesignLevel5Selector = 4
};

/// Constants: no style options selector and those like it.
enum {
    /// No style options selector.
    kNoStyleOptionsSelector = 0,
    /// Display text selector.
    kDisplayTextSelector = 1,
    /// Engraved text selector.
    kEngravedTextSelector = 2,
    /// Illuminated caps selector.
    kIlluminatedCapsSelector = 3,
    /// Titling caps selector.
    kTitlingCapsSelector = 4,
    /// Tall caps selector.
    kTallCapsSelector = 5
};

/// Constants: traditional characters selector and those like it.
enum {
    /// Traditional characters selector.
    kTraditionalCharactersSelector = 0,
    /// Simplified characters selector.
    kSimplifiedCharactersSelector = 1,
    /// JIS 1978 characters selector.
    kJIS1978CharactersSelector = 2,
    /// JIS 1983 characters selector.
    kJIS1983CharactersSelector = 3,
    /// JIS 1990 characters selector.
    kJIS1990CharactersSelector = 4,
    /// Traditional alt one selector.
    kTraditionalAltOneSelector = 5,
    /// Traditional alt two selector.
    kTraditionalAltTwoSelector = 6,
    /// Traditional alt three selector.
    kTraditionalAltThreeSelector = 7,
    /// Traditional alt four selector.
    kTraditionalAltFourSelector = 8,
    /// Traditional alt five selector.
    kTraditionalAltFiveSelector = 9,
    /// Expert characters selector.
    kExpertCharactersSelector = 10,
    /// JIS 2004 characters selector.
    kJIS2004CharactersSelector = 11,
    /// Hojo characters selector.
    kHojoCharactersSelector = 12,
    /// NLC characters selector.
    kNLCCharactersSelector = 13,
    /// Traditional names characters selector.
    kTraditionalNamesCharactersSelector = 14
};

/// Constants: lower case numbers selector and those like it.
enum {
    /// Lower case numbers selector.
    kLowerCaseNumbersSelector = 0,
    /// Upper case numbers selector.
    kUpperCaseNumbersSelector = 1
};

/// Constants: proportional text selector and those like it.
enum {
    /// Proportional text selector.
    kProportionalTextSelector = 0,
    /// Monospaced text selector.
    kMonospacedTextSelector = 1,
    /// Half width text selector.
    kHalfWidthTextSelector = 2,
    /// Third width text selector.
    kThirdWidthTextSelector = 3,
    /// Quarter width text selector.
    kQuarterWidthTextSelector = 4,
    /// Alt proportional text selector.
    kAltProportionalTextSelector = 5,
    /// Alt half width text selector.
    kAltHalfWidthTextSelector = 6
};

/// Constants: no transliteration selector and those like it.
enum {
    /// No transliteration selector.
    kNoTransliterationSelector = 0,
    /// Hanja to hangul selector.
    kHanjaToHangulSelector = 1,
    /// Hiragana to katakana selector.
    kHiraganaToKatakanaSelector = 2,
    /// Katakana to hiragana selector.
    kKatakanaToHiraganaSelector = 3,
    /// Kana to romanization selector.
    kKanaToRomanizationSelector = 4,
    /// Romanization to hiragana selector.
    kRomanizationToHiraganaSelector = 5,
    /// Romanization to katakana selector.
    kRomanizationToKatakanaSelector = 6,
    /// Hanja to hangul alt one selector.
    kHanjaToHangulAltOneSelector = 7,
    /// Hanja to hangul alt two selector.
    kHanjaToHangulAltTwoSelector = 8,
    /// Hanja to hangul alt three selector.
    kHanjaToHangulAltThreeSelector = 9
};

/// Constants: no annotation selector and those like it.
enum {
    /// No annotation selector.
    kNoAnnotationSelector = 0,
    /// Box annotation selector.
    kBoxAnnotationSelector = 1,
    /// Rounded box annotation selector.
    kRoundedBoxAnnotationSelector = 2,
    /// Circle annotation selector.
    kCircleAnnotationSelector = 3,
    /// Inverted circle annotation selector.
    kInvertedCircleAnnotationSelector = 4,
    /// Parenthesis annotation selector.
    kParenthesisAnnotationSelector = 5,
    /// Period annotation selector.
    kPeriodAnnotationSelector = 6,
    /// Roman numeral annotation selector.
    kRomanNumeralAnnotationSelector = 7,
    /// Diamond annotation selector.
    kDiamondAnnotationSelector = 8,
    /// Inverted box annotation selector.
    kInvertedBoxAnnotationSelector = 9,
    /// Inverted rounded box annotation selector.
    kInvertedRoundedBoxAnnotationSelector = 10
};

/// Constants: full width kana selector and those like it.
enum {
    /// Full width kana selector.
    kFullWidthKanaSelector = 0,
    /// Proportional kana selector.
    kProportionalKanaSelector = 1
};

/// Constants: full width ideographs selector and those like it.
enum {
    /// Full width ideographs selector.
    kFullWidthIdeographsSelector = 0,
    /// Proportional ideographs selector.
    kProportionalIdeographsSelector = 1,
    /// Half width ideographs selector.
    kHalfWidthIdeographsSelector = 2
};

/// Constants: canonical composition on selector and those like it.
enum {
    /// Canonical composition on selector.
    kCanonicalCompositionOnSelector = 0,
    /// Canonical composition off selector.
    kCanonicalCompositionOffSelector = 1,
    /// Compatibility composition on selector.
    kCompatibilityCompositionOnSelector = 2,
    /// Compatibility composition off selector.
    kCompatibilityCompositionOffSelector = 3,
    /// Transcoding composition on selector.
    kTranscodingCompositionOnSelector = 4,
    /// Transcoding composition off selector.
    kTranscodingCompositionOffSelector = 5
};

/// Constants: no ruby kana selector and those like it.
enum {
    /// No ruby kana selector.
    kNoRubyKanaSelector = 0,
    /// Ruby kana selector.
    kRubyKanaSelector = 1,
    /// Ruby kana on selector.
    kRubyKanaOnSelector = 2,
    /// Ruby kana off selector.
    kRubyKanaOffSelector = 3
};

/// Constants: no CJK symbol alternatives selector and those like it.
enum {
    /// No CJK symbol alternatives selector.
    kNoCJKSymbolAlternativesSelector = 0,
    /// CJK symbol alt one selector.
    kCJKSymbolAltOneSelector = 1,
    /// CJK symbol alt two selector.
    kCJKSymbolAltTwoSelector = 2,
    /// CJK symbol alt three selector.
    kCJKSymbolAltThreeSelector = 3,
    /// CJK symbol alt four selector.
    kCJKSymbolAltFourSelector = 4,
    /// CJK symbol alt five selector.
    kCJKSymbolAltFiveSelector = 5
};

/// Constants: no ideographic alternatives selector and those like it.
enum {
    /// No ideographic alternatives selector.
    kNoIdeographicAlternativesSelector = 0,
    /// Ideographic alt one selector.
    kIdeographicAltOneSelector = 1,
    /// Ideographic alt two selector.
    kIdeographicAltTwoSelector = 2,
    /// Ideographic alt three selector.
    kIdeographicAltThreeSelector = 3,
    /// Ideographic alt four selector.
    kIdeographicAltFourSelector = 4,
    /// Ideographic alt five selector.
    kIdeographicAltFiveSelector = 5
};

/// Constants: CJK vertical roman centered selector and those like it.
enum {
    /// CJK vertical roman centered selector.
    kCJKVerticalRomanCenteredSelector = 0,
    /// CJK vertical roman h baseline selector.
    kCJKVerticalRomanHBaselineSelector = 1
};

/// Constants: no CJK italic roman selector and those like it.
enum {
    /// No CJK italic roman selector.
    kNoCJKItalicRomanSelector = 0,
    /// CJK italic roman selector.
    kCJKItalicRomanSelector = 1,
    /// CJK italic roman on selector.
    kCJKItalicRomanOnSelector = 2,
    /// CJK italic roman off selector.
    kCJKItalicRomanOffSelector = 3
};

/// Constants: case sensitive layout on selector and those like it.
enum {
    /// Case sensitive layout on selector.
    kCaseSensitiveLayoutOnSelector = 0,
    /// Case sensitive layout off selector.
    kCaseSensitiveLayoutOffSelector = 1,
    /// Case sensitive spacing on selector.
    kCaseSensitiveSpacingOnSelector = 2,
    /// Case sensitive spacing off selector.
    kCaseSensitiveSpacingOffSelector = 3
};

/// Constants: alternate horiz kana on selector and those like it.
enum {
    /// Alternate horiz kana on selector.
    kAlternateHorizKanaOnSelector = 0,
    /// Alternate horiz kana off selector.
    kAlternateHorizKanaOffSelector = 1,
    /// Alternate vert kana on selector.
    kAlternateVertKanaOnSelector = 2,
    /// Alternate vert kana off selector.
    kAlternateVertKanaOffSelector = 3
};

/// Constants: no stylistic alternates selector and those like it.
enum {
    /// No stylistic alternates selector.
    kNoStylisticAlternatesSelector = 0,
    /// Stylistic alt one on selector.
    kStylisticAltOneOnSelector = 2,
    /// Stylistic alt one off selector.
    kStylisticAltOneOffSelector = 3,
    /// Stylistic alt two on selector.
    kStylisticAltTwoOnSelector = 4,
    /// Stylistic alt two off selector.
    kStylisticAltTwoOffSelector = 5,
    /// Stylistic alt three on selector.
    kStylisticAltThreeOnSelector = 6,
    /// Stylistic alt three off selector.
    kStylisticAltThreeOffSelector = 7,
    /// Stylistic alt four on selector.
    kStylisticAltFourOnSelector = 8,
    /// Stylistic alt four off selector.
    kStylisticAltFourOffSelector = 9,
    /// Stylistic alt five on selector.
    kStylisticAltFiveOnSelector = 10,
    /// Stylistic alt five off selector.
    kStylisticAltFiveOffSelector = 11,
    /// Stylistic alt six on selector.
    kStylisticAltSixOnSelector = 12,
    /// Stylistic alt six off selector.
    kStylisticAltSixOffSelector = 13,
    /// Stylistic alt seven on selector.
    kStylisticAltSevenOnSelector = 14,
    /// Stylistic alt seven off selector.
    kStylisticAltSevenOffSelector = 15,
    /// Stylistic alt eight on selector.
    kStylisticAltEightOnSelector = 16,
    /// Stylistic alt eight off selector.
    kStylisticAltEightOffSelector = 17,
    /// Stylistic alt nine on selector.
    kStylisticAltNineOnSelector = 18,
    /// Stylistic alt nine off selector.
    kStylisticAltNineOffSelector = 19,
    /// Stylistic alt ten on selector.
    kStylisticAltTenOnSelector = 20,
    /// Stylistic alt ten off selector.
    kStylisticAltTenOffSelector = 21,
    /// Stylistic alt eleven on selector.
    kStylisticAltElevenOnSelector = 22,
    /// Stylistic alt eleven off selector.
    kStylisticAltElevenOffSelector = 23,
    /// Stylistic alt twelve on selector.
    kStylisticAltTwelveOnSelector = 24,
    /// Stylistic alt twelve off selector.
    kStylisticAltTwelveOffSelector = 25,
    /// Stylistic alt thirteen on selector.
    kStylisticAltThirteenOnSelector = 26,
    /// Stylistic alt thirteen off selector.
    kStylisticAltThirteenOffSelector = 27,
    /// Stylistic alt fourteen on selector.
    kStylisticAltFourteenOnSelector = 28,
    /// Stylistic alt fourteen off selector.
    kStylisticAltFourteenOffSelector = 29,
    /// Stylistic alt fifteen on selector.
    kStylisticAltFifteenOnSelector = 30,
    /// Stylistic alt fifteen off selector.
    kStylisticAltFifteenOffSelector = 31,
    /// Stylistic alt sixteen on selector.
    kStylisticAltSixteenOnSelector = 32,
    /// Stylistic alt sixteen off selector.
    kStylisticAltSixteenOffSelector = 33,
    /// Stylistic alt seventeen on selector.
    kStylisticAltSeventeenOnSelector = 34,
    /// Stylistic alt seventeen off selector.
    kStylisticAltSeventeenOffSelector = 35,
    /// Stylistic alt eighteen on selector.
    kStylisticAltEighteenOnSelector = 36,
    /// Stylistic alt eighteen off selector.
    kStylisticAltEighteenOffSelector = 37,
    /// Stylistic alt nineteen on selector.
    kStylisticAltNineteenOnSelector = 38,
    /// Stylistic alt nineteen off selector.
    kStylisticAltNineteenOffSelector = 39,
    /// Stylistic alt twenty on selector.
    kStylisticAltTwentyOnSelector = 40,
    /// Stylistic alt twenty off selector.
    kStylisticAltTwentyOffSelector = 41
};

/// Constants: contextual alternates on selector and those like it.
enum {
    /// Contextual alternates on selector.
    kContextualAlternatesOnSelector = 0,
    /// Contextual alternates off selector.
    kContextualAlternatesOffSelector = 1,
    /// Swash alternates on selector.
    kSwashAlternatesOnSelector = 2,
    /// Swash alternates off selector.
    kSwashAlternatesOffSelector = 3,
    /// Contextual swash alternates on selector.
    kContextualSwashAlternatesOnSelector = 4,
    /// Contextual swash alternates off selector.
    kContextualSwashAlternatesOffSelector = 5
};

/// Constants: default lower case selector and those like it.
enum {
    /// Default lower case selector.
    kDefaultLowerCaseSelector = 0,
    /// Lower case small caps selector.
    kLowerCaseSmallCapsSelector = 1,
    /// Lower case petite caps selector.
    kLowerCasePetiteCapsSelector = 2
};

/// Constants: default upper case selector and those like it.
enum {
    /// Default upper case selector.
    kDefaultUpperCaseSelector = 0,
    /// Upper case small caps selector.
    kUpperCaseSmallCapsSelector = 1,
    /// Upper case petite caps selector.
    kUpperCasePetiteCapsSelector = 2
};

/// Constants: half width CJK roman selector and those like it.
enum {
    /// Half width CJK roman selector.
    kHalfWidthCJKRomanSelector = 0,
    /// Proportional CJK roman selector.
    kProportionalCJKRomanSelector = 1,
    /// Default CJK roman selector.
    kDefaultCJKRomanSelector = 2,
    /// Full width CJK roman selector.
    kFullWidthCJKRomanSelector = 3
};

/// Constants: SFNT lookup simple array and those like it.
enum {
    /// SFNT lookup simple array.
    kSFNTLookupSimpleArray = 0,
    /// SFNT lookup segment single.
    kSFNTLookupSegmentSingle = 2,
    /// SFNT lookup segment array.
    kSFNTLookupSegmentArray = 4,
    /// SFNT lookup single table.
    kSFNTLookupSingleTable = 6,
    /// SFNT lookup trimmed array.
    kSFNTLookupTrimmedArray = 8,
    /// SFNT lookup vector.
    kSFNTLookupVector = 10
};

/// The type of SFNT lookup table format.
typedef UInt16 SFNTLookupTableFormat;

/// The type of SFNT lookup value.
typedef UInt16 SFNTLookupValue;

/// The type of SFNT lookup offset.
typedef UInt16 SFNTLookupOffset;

/// The type of SFNT lookup kind.
typedef UInt32 SFNTLookupKind;

/// The layout of SFNT lookup binary search header.
struct SFNTLookupBinarySearchHeader {
    UInt16 unitSize;
    UInt16 nUnits;
    UInt16 searchRange;
    UInt16 entrySelector;
    UInt16 rangeShift;
};

/// The type of SFNT lookup binary search header.
typedef struct SFNTLookupBinarySearchHeader SFNTLookupBinarySearchHeader;

/// The layout of SFNT lookup array header.
struct SFNTLookupArrayHeader {
    SFNTLookupValue lookupValues[1];
};

/// The type of SFNT lookup array header.
typedef struct SFNTLookupArrayHeader SFNTLookupArrayHeader;

/// The layout of SFNT lookup trimmed array header.
struct SFNTLookupTrimmedArrayHeader {
    UInt16 firstGlyph;
    UInt16 count;
    SFNTLookupValue valueArray[1];
};

/// The type of SFNT lookup trimmed array header.
typedef struct SFNTLookupTrimmedArrayHeader SFNTLookupTrimmedArrayHeader;

/// The layout of SFNT lookup vector header.
struct SFNTLookupVectorHeader {
    UInt16 valueSize;
    UInt16 firstGlyph;
    UInt16 count;
    UInt8 values[1];
};

/// The type of SFNT lookup vector header.
typedef struct SFNTLookupVectorHeader SFNTLookupVectorHeader;

/// The layout of SFNT lookup segment.
struct SFNTLookupSegment {
    UInt16 lastGlyph;
    UInt16 firstGlyph;
    UInt16 value[1];
};

/// The type of SFNT lookup segment.
typedef struct SFNTLookupSegment SFNTLookupSegment;

/// The layout of SFNT lookup segment header.
struct SFNTLookupSegmentHeader {
    SFNTLookupBinarySearchHeader binSearch;
    SFNTLookupSegment segments[1];
};

/// The type of SFNT lookup segment header.
typedef struct SFNTLookupSegmentHeader SFNTLookupSegmentHeader;

/// The layout of SFNT lookup single.
struct SFNTLookupSingle {
    UInt16 glyph;
    UInt16 value[1];
};

/// The type of SFNT lookup single.
typedef struct SFNTLookupSingle SFNTLookupSingle;

/// The layout of SFNT lookup single header.
struct SFNTLookupSingleHeader {
    SFNTLookupBinarySearchHeader binSearch;
    SFNTLookupSingle entries[1];
};

/// The type of SFNT lookup single header.
typedef struct SFNTLookupSingleHeader SFNTLookupSingleHeader;

/// The layout of SFNT lookup format specific header.
union SFNTLookupFormatSpecificHeader {
    SFNTLookupArrayHeader theArray;
    SFNTLookupSegmentHeader segment;
    SFNTLookupSingleHeader single;
    SFNTLookupTrimmedArrayHeader trimmedArray;
    SFNTLookupVectorHeader vector;
};

/// The type of SFNT lookup format specific header.
typedef union SFNTLookupFormatSpecificHeader SFNTLookupFormatSpecificHeader;

/// The layout of SFNT lookup table.
struct SFNTLookupTable {
    SFNTLookupTableFormat format;
    SFNTLookupFormatSpecificHeader fsHeader;
};

/// The type of SFNT lookup table.
typedef struct SFNTLookupTable SFNTLookupTable;

/// The type of SFNT lookup table ptr.
typedef SFNTLookupTable *SFNTLookupTablePtr;

/// The type of SFNT lookup table handle.
typedef SFNTLookupTablePtr *SFNTLookupTableHandle;

/// Constants: ST class end of text and those like it.
enum {
    /// ST class end of text.
    kSTClassEndOfText = 0,
    /// ST class out of bounds.
    kSTClassOutOfBounds = 1,
    /// ST class deleted glyph.
    kSTClassDeletedGlyph = 2,
    /// ST class end of line.
    kSTClassEndOfLine = 3,
    /// ST set mark.
    kSTSetMark = 0x8000,
    /// ST no advance.
    kSTNoAdvance = 0x4000,
    /// ST mark end.
    kSTMarkEnd = 0x2000,
    /// ST lig action mask.
    kSTLigActionMask = 0x3FFF,
    /// ST rearr verb mask.
    kSTRearrVerbMask = 0x000F
};

/// The type of ST class.
typedef UInt8 STClass;

/// The type of ST entry index.
typedef UInt8 STEntryIndex;

/// The layout of ST header.
struct STHeader {
    UInt8 filler;
    STClass nClasses;
    UInt16 classTableOffset;
    UInt16 stateArrayOffset;
    UInt16 entryTableOffset;
};

/// The type of ST header.
typedef struct STHeader STHeader;

/// The layout of ST class table.
struct STClassTable {
    UInt16 firstGlyph;
    UInt16 nGlyphs;
    STClass classes[1];
};

/// The type of ST class table.
typedef struct STClassTable STClassTable;

/// The layout of ST entry zero.
struct STEntryZero {
    UInt16 newState;
    UInt16 flags;
};

/// The type of ST entry zero.
typedef struct STEntryZero STEntryZero;

/// The layout of ST entry one.
struct STEntryOne {
    UInt16 newState;
    UInt16 flags;
    UInt16 offset1;
};

/// The type of ST entry one.
typedef struct STEntryOne STEntryOne;

/// The layout of ST entry two.
struct STEntryTwo {
    UInt16 newState;
    UInt16 flags;
    UInt16 offset1;
    UInt16 offset2;
};

/// The type of ST entry two.
typedef struct STEntryTwo STEntryTwo;

/// A constant for STX has lig action.
enum {
    /// STX has lig action.
    kSTXHasLigAction = 0x2000
};

/// The type of STX class.
typedef UInt16 STXClass;

/// The type of STX state index.
typedef UInt16 STXStateIndex;

/// The type of STX entry index.
typedef UInt16 STXEntryIndex;

/// The layout of STX header.
struct STXHeader {
    UInt32 nClasses;
    UInt32 classTableOffset;
    UInt32 stateArrayOffset;
    UInt32 entryTableOffset;
};

/// The type of STX header.
typedef struct STXHeader STXHeader;

/// The type of STX class table.
typedef SFNTLookupTable STXClassTable;

/// The layout of STX entry zero.
struct STXEntryZero {
    STXStateIndex newState;
    UInt16 flags;
};

/// The type of STX entry zero.
typedef struct STXEntryZero STXEntryZero;

/// The layout of STX entry one.
struct STXEntryOne {
    STXStateIndex newState;
    UInt16 flags;
    UInt16 index1;
};

/// The type of STX entry one.
typedef struct STXEntryOne STXEntryOne;

/// The layout of STX entry two.
struct STXEntryTwo {
    STXStateIndex newState;
    UInt16 flags;
    UInt16 index1;
    UInt16 index2;
};

/// The type of STX entry two.
typedef struct STXEntryTwo STXEntryTwo;

/// A constant for STK cross stream reset.
enum {
    /// STK cross stream reset.
    kSTKCrossStreamReset = 0x2000
};

/// Constants: LCAR tag and those like it.
enum {
    /// LCAR tag.
    kLCARTag = 0x6C636172,
    /// LCAR current version.
    kLCARCurrentVersion = 0x00010000,
    /// LCAR linear format.
    kLCARLinearFormat = 0,
    /// LCAR ctl point format.
    kLCARCtlPointFormat = 1
};

/// The layout of lcar caret class entry.
struct LcarCaretClassEntry {
    UInt16 count;
    UInt16 partials[1];
};

/// The type of lcar caret class entry.
typedef struct LcarCaretClassEntry LcarCaretClassEntry;

/// The layout of lcar caret table.
struct LcarCaretTable {
    Fixed version;
    UInt16 format;
    SFNTLookupTable lookup;
};

/// The type of lcar caret table.
typedef struct LcarCaretTable LcarCaretTable;

/// The type of lcar caret table ptr.
typedef LcarCaretTable *LcarCaretTablePtr;

/// Constants: JUST tag and those like it.
enum {
    /// JUST tag.
    kJUSTTag = 0x6A757374,
    /// JUST current version.
    kJUSTCurrentVersion = 0x00010000,
    /// JUST standard format.
    kJUSTStandardFormat = 0,
    /// JUS tno glyphcode.
    kJUSTnoGlyphcode = 0xFFFF,
    /// JUS tpc decomposition action.
    kJUSTpcDecompositionAction = 0,
    /// JUS tpc unconditional add action.
    kJUSTpcUnconditionalAddAction = 1,
    /// JUS tpc conditional add action.
    kJUSTpcConditionalAddAction = 2,
    /// JUS tpc glyph stretch action.
    kJUSTpcGlyphStretchAction = 3,
    /// JUS tpc ductility action.
    kJUSTpcDuctilityAction = 4,
    /// JUS tpc glyph repeat add action.
    kJUSTpcGlyphRepeatAddAction = 5
};

/// Constants: JUST kashida priority and those like it.
enum {
    /// JUST kashida priority.
    kJUSTKashidaPriority = 0,
    /// JUST space priority.
    kJUSTSpacePriority = 1,
    /// JUST letter priority.
    kJUSTLetterPriority = 2,
    /// JUST null priority.
    kJUSTNullPriority = 3,
    /// JUST priority count.
    kJUSTPriorityCount = 4
};

/// Constants: JUST override priority and those like it.
enum {
    /// JUST override priority.
    kJUSTOverridePriority = 0x8000,
    /// JUST override limits.
    kJUSTOverrideLimits = 0x4000,
    /// JUST override unlimited.
    kJUSTOverrideUnlimited = 0x2000,
    /// JUST unlimited.
    kJUSTUnlimited = 0x1000,
    /// JUST priority mask.
    kJUSTPriorityMask = 0x0003
};

/// The type of just PC action type.
typedef UInt16 JustPCActionType;

/// The type of justification flags.
typedef UInt16 JustificationFlags;

/// The layout of just PC decomposition action.
struct JustPCDecompositionAction {
    Fixed lowerLimit;
    Fixed upperLimit;
    UInt16 order;
    UInt16 count;
    UInt16 glyphs[1];
};

/// The type of just PC decomposition action.
typedef struct JustPCDecompositionAction JustPCDecompositionAction;

/// The type of just PC unconditional add action.
typedef UInt16 JustPCUnconditionalAddAction;

/// The layout of just PC conditional add action.
struct JustPCConditionalAddAction {
    Fixed substThreshold;
    UInt16 addGlyph;
    UInt16 substGlyph;
};

/// The type of just PC conditional add action.
typedef struct JustPCConditionalAddAction JustPCConditionalAddAction;

/// The layout of just PC ductility action.
struct JustPCDuctilityAction {
    UInt32 ductilityAxis;
    Fixed minimumLimit;
    Fixed noStretchValue;
    Fixed maximumLimit;
};

/// The type of just PC ductility action.
typedef struct JustPCDuctilityAction JustPCDuctilityAction;

/// The layout of just PC glyph repeat add action.
struct JustPCGlyphRepeatAddAction {
    UInt16 flags;
    UInt16 glyph;
};

/// The type of just PC glyph repeat add action.
typedef struct JustPCGlyphRepeatAddAction JustPCGlyphRepeatAddAction;

/// The layout of just PC action subrecord.
struct JustPCActionSubrecord {
    UInt16 theClass;
    JustPCActionType theType;
    UInt32 length;
    UInt32 data;
};

/// The type of just PC action subrecord.
typedef struct JustPCActionSubrecord JustPCActionSubrecord;

/// The layout of just PC action.
struct JustPCAction {
    UInt32 actionCount;
    JustPCActionSubrecord actions[1];
};

/// The type of just PC action.
typedef struct JustPCAction JustPCAction;

/// The layout of just width delta entry.
struct JustWidthDeltaEntry {
    UInt32 justClass;
    Fixed beforeGrowLimit;
    Fixed beforeShrinkLimit;
    Fixed afterGrowLimit;
    Fixed afterShrinkLimit;
    JustificationFlags growFlags;
    JustificationFlags shrinkFlags;
};

/// The type of just width delta entry.
typedef struct JustWidthDeltaEntry JustWidthDeltaEntry;

/// The layout of just width delta group.
struct JustWidthDeltaGroup {
    UInt32 count;
    JustWidthDeltaEntry entries[1];
};

/// The type of just width delta group.
typedef struct JustWidthDeltaGroup JustWidthDeltaGroup;

/// The layout of just postcomp table.
struct JustPostcompTable {
    SFNTLookupTable lookupTable;
};

/// The type of just postcomp table.
typedef struct JustPostcompTable JustPostcompTable;

/// The layout of just direction table.
struct JustDirectionTable {
    UInt16 justClass;
    UInt16 widthDeltaClusters;
    UInt16 postcomp;
    SFNTLookupTable lookup;
};

/// The type of just direction table.
typedef struct JustDirectionTable JustDirectionTable;

/// The layout of just table.
struct JustTable {
    Fixed version;
    UInt16 format;
    UInt16 horizHeaderOffset;
    UInt16 vertHeaderOffset;
};

/// The type of just table.
typedef struct JustTable JustTable;

/// Constants: OPBD tag and those like it.
enum {
    /// OPBD tag.
    kOPBDTag = 0x6F706264,
    /// OPBD current version.
    kOPBDCurrentVersion = 0x00010000,
    /// OPBD distance format.
    kOPBDDistanceFormat = 0,
    /// OPBD control point format.
    kOPBDControlPointFormat = 1
};

/// The type of opbd table format.
typedef UInt16 OpbdTableFormat;

/// The layout of opbd side values.
struct OpbdSideValues {
    SInt16 leftSideShift;
    SInt16 topSideShift;
    SInt16 rightSideShift;
    SInt16 bottomSideShift;
};

/// The type of opbd side values.
typedef struct OpbdSideValues OpbdSideValues;

/// The layout of opbd table.
struct OpbdTable {
    Fixed version;
    OpbdTableFormat format;
    SFNTLookupTable lookupTable;
};

/// The type of opbd table.
typedef struct OpbdTable OpbdTable;

/// Constants: MORT tag and those like it.
enum {
    /// MORT tag.
    kMORTTag = 0x6D6F7274,
    /// MORT current version.
    kMORTCurrentVersion = 0x00010000,
    /// MORT cover vertical.
    kMORTCoverVertical = 0x8000,
    /// MORT cover descending.
    kMORTCoverDescending = 0x4000,
    /// MORT cover ignore vertical.
    kMORTCoverIgnoreVertical = 0x2000,
    /// MORT cover type mask.
    kMORTCoverTypeMask = 0x000F,
    /// MORT rearrangement type.
    kMORTRearrangementType = 0,
    /// MORT contextual type.
    kMORTContextualType = 1,
    /// MORT ligature type.
    kMORTLigatureType = 2,
    /// MORT swash type.
    kMORTSwashType = 4,
    /// MORT insertion type.
    kMORTInsertionType = 5,
    /// MORT lig last action.
    kMORTLigLastAction = (int)0x80000000,
    /// MORT lig store ligature.
    kMORTLigStoreLigature = 0x40000000,
    /// MORT lig form offset mask.
    kMORTLigFormOffsetMask = 0x3FFFFFFF,
    /// MORT lig form offset shift.
    kMORTLigFormOffsetShift = 2,
    /// MOR tra no action.
    kMORTraNoAction = 0,
    /// MOR trax a.
    kMORTraxA = 1,
    /// MOR tra dx.
    kMORTraDx = 2,
    /// MOR tra dx a.
    kMORTraDxA = 3,
    /// MOR trax AB.
    kMORTraxAB = 4,
    /// MOR trax BA.
    kMORTraxBA = 5,
    /// MOR tra c dx.
    kMORTraCDx = 6,
    /// MOR tra d cx.
    kMORTraDCx = 7,
    /// MOR tra c dx a.
    kMORTraCDxA = 8,
    /// MOR tra d cx a.
    kMORTraDCxA = 9,
    /// MOR tra dx AB.
    kMORTraDxAB = 10,
    /// MOR tra dx BA.
    kMORTraDxBA = 11,
    /// MOR tra c dx AB.
    kMORTraCDxAB = 12,
    /// MOR tra c dx BA.
    kMORTraCDxBA = 13,
    /// MOR tra d cx AB.
    kMORTraDCxAB = 14,
    /// MOR tra d cx BA.
    kMORTraDCxBA = 15,
    /// MORT do insertions before.
    kMORTDoInsertionsBefore = 0x80,
    /// MORT is split vowel piece.
    kMORTIsSplitVowelPiece = 0x40,
    /// MORT insertions count mask.
    kMORTInsertionsCountMask = 0x3F,
    /// MORT curr insert kashida like.
    kMORTCurrInsertKashidaLike = 0x2000,
    /// MORT mark insert kashida like.
    kMORTMarkInsertKashidaLike = 0x1000,
    /// MORT curr insert before.
    kMORTCurrInsertBefore = 0x0800,
    /// MORT mark insert before.
    kMORTMarkInsertBefore = 0x0400,
    /// MORT mark just table count mask.
    kMORTMarkJustTableCountMask = 0x3F80,
    /// MORT mark just table count shift.
    kMORTMarkJustTableCountShift = 7,
    /// MORT curr just table count mask.
    kMORTCurrJustTableCountMask = 0x007F,
    /// MORT curr just table count shift.
    kMORTCurrJustTableCountShift = 0,
    /// MORT curr insert count mask.
    kMORTCurrInsertCountMask = 0x03E0,
    /// MORT curr insert count shift.
    kMORTCurrInsertCountShift = 5,
    /// MORT mark insert count mask.
    kMORTMarkInsertCountMask = 0x001F,
    /// MORT mark insert count shift.
    kMORTMarkInsertCountShift = 0
};

/// The type of mort subtable mask flags.
typedef UInt32 MortSubtableMaskFlags;

/// The type of mort ligature action entry.
typedef UInt32 MortLigatureActionEntry;

/// The layout of mort rearrangement subtable.
struct MortRearrangementSubtable {
    STHeader header;
};

/// The type of mort rearrangement subtable.
typedef struct MortRearrangementSubtable MortRearrangementSubtable;

/// The layout of mort contextual subtable.
struct MortContextualSubtable {
    STHeader header;
    UInt16 substitutionTableOffset;
};

/// The type of mort contextual subtable.
typedef struct MortContextualSubtable MortContextualSubtable;

/// The layout of mort ligature subtable.
struct MortLigatureSubtable {
    STHeader header;
    UInt16 ligatureActionTableOffset;
    UInt16 componentTableOffset;
    UInt16 ligatureTableOffset;
};

/// The type of mort ligature subtable.
typedef struct MortLigatureSubtable MortLigatureSubtable;

/// The layout of mort swash subtable.
struct MortSwashSubtable {
    SFNTLookupTable lookup;
};

/// The type of mort swash subtable.
typedef struct MortSwashSubtable MortSwashSubtable;

/// The layout of mort insertion subtable.
struct MortInsertionSubtable {
    STHeader header;
};

/// The type of mort insertion subtable.
typedef struct MortInsertionSubtable MortInsertionSubtable;

/// The layout of mort specific subtable.
union MortSpecificSubtable {
    MortRearrangementSubtable rearrangement;
    MortContextualSubtable contextual;
    MortLigatureSubtable ligature;
    MortSwashSubtable swash;
    MortInsertionSubtable insertion;
};

/// The type of mort specific subtable.
typedef union MortSpecificSubtable MortSpecificSubtable;

/// The layout of mort subtable.
struct MortSubtable {
    UInt16 length;
    UInt16 coverage;
    MortSubtableMaskFlags flags;
    MortSpecificSubtable u;
};

/// The type of mort subtable.
typedef struct MortSubtable MortSubtable;

/// The layout of mort feature entry.
struct MortFeatureEntry {
    UInt16 featureType;
    UInt16 featureSelector;
    MortSubtableMaskFlags enableFlags;
    MortSubtableMaskFlags disableFlags;
};

/// The type of mort feature entry.
typedef struct MortFeatureEntry MortFeatureEntry;

/// The layout of mort chain.
struct MortChain {
    MortSubtableMaskFlags defaultFlags;
    UInt32 length;
    UInt16 nFeatures;
    UInt16 nSubtables;
    MortFeatureEntry featureEntries[1];
};

/// The type of mort chain.
typedef struct MortChain MortChain;

/// The layout of mort table.
struct MortTable {
    Fixed version;
    UInt32 nChains;
    MortChain chains[1];
};

/// The type of mort table.
typedef struct MortTable MortTable;

/// Constants: MORX tag and those like it.
enum {
    /// MORX tag.
    kMORXTag = 0x6D6F7278,
    /// MORX current version.
    kMORXCurrentVersion = 0x00020000,
    /// MORX cover vertical.
    kMORXCoverVertical = (int)0x80000000,
    /// MORX cover descending.
    kMORXCoverDescending = 0x40000000,
    /// MORX cover ignore vertical.
    kMORXCoverIgnoreVertical = 0x20000000,
    /// MORX cover logical order.
    kMORXCoverLogicalOrder = 0x10000000,
    /// MORX cover type mask.
    kMORXCoverTypeMask = 0x000000FF
};

/// The layout of morx rearrangement subtable.
struct MorxRearrangementSubtable {
    STXHeader header;
};

/// The type of morx rearrangement subtable.
typedef struct MorxRearrangementSubtable MorxRearrangementSubtable;

/// The layout of morx contextual subtable.
struct MorxContextualSubtable {
    STXHeader header;
    UInt32 substitutionTableOffset;
};

/// The type of morx contextual subtable.
typedef struct MorxContextualSubtable MorxContextualSubtable;

/// The layout of morx ligature subtable.
struct MorxLigatureSubtable {
    STXHeader header;
    UInt32 ligatureActionTableOffset;
    UInt32 componentTableOffset;
    UInt32 ligatureTableOffset;
};

/// The type of morx ligature subtable.
typedef struct MorxLigatureSubtable MorxLigatureSubtable;

/// The layout of morx insertion subtable.
struct MorxInsertionSubtable {
    STXHeader header;
    UInt32 insertionGlyphTableOffset;
};

/// The type of morx insertion subtable.
typedef struct MorxInsertionSubtable MorxInsertionSubtable;

/// The layout of morx specific subtable.
union MorxSpecificSubtable {
    MorxRearrangementSubtable rearrangement;
    MorxContextualSubtable contextual;
    MorxLigatureSubtable ligature;
    MortSwashSubtable swash;
    MorxInsertionSubtable insertion;
};

/// The type of morx specific subtable.
typedef union MorxSpecificSubtable MorxSpecificSubtable;

/// The layout of morx subtable.
struct MorxSubtable {
    UInt32 length;
    UInt32 coverage;
    MortSubtableMaskFlags flags;
    MorxSpecificSubtable u;
};

/// The type of morx subtable.
typedef struct MorxSubtable MorxSubtable;

/// The layout of morx chain.
struct MorxChain {
    MortSubtableMaskFlags defaultFlags;
    UInt32 length;
    UInt32 nFeatures;
    UInt32 nSubtables;
    MortFeatureEntry featureEntries[1];
};

/// The type of morx chain.
typedef struct MorxChain MorxChain;

/// The layout of morx table.
struct MorxTable {
    Fixed version;
    UInt32 nChains;
    MorxChain chains[1];
};

/// The type of morx table.
typedef struct MorxTable MorxTable;

/// Constants: PROP tag and those like it.
enum {
    /// PROP tag.
    kPROPTag = 0x70726F70,
    /// PROP current version.
    kPROPCurrentVersion = 0x00030000,
    /// PROP pair offset shift.
    kPROPPairOffsetShift = 8,
    /// PROP pair offset sign.
    kPROPPairOffsetSign = 7,
    /// PROP is floater mask.
    kPROPIsFloaterMask = 0x8000,
    /// PROP can hang LT mask.
    kPROPCanHangLTMask = 0x4000,
    /// PROP can hang RB mask.
    kPROPCanHangRBMask = 0x2000,
    /// PROP use RL pair mask.
    kPROPUseRLPairMask = 0x1000,
    /// PROP pair offset mask.
    kPROPPairOffsetMask = 0x0F00,
    /// PROP right connect mask.
    kPROPRightConnectMask = 0x0080,
    /// PROP zero reserved.
    kPROPZeroReserved = 0x0060,
    /// PROP direction mask.
    kPROPDirectionMask = 0x001F
};

/// Constants: PROPL direction class and those like it.
enum {
    /// PROPL direction class.
    kPROPLDirectionClass = 0,
    /// PROPR direction class.
    kPROPRDirectionClass = 1,
    /// PROPAL direction class.
    kPROPALDirectionClass = 2,
    /// PROPEN direction class.
    kPROPENDirectionClass = 3,
    /// PROPES direction class.
    kPROPESDirectionClass = 4,
    /// PROPET direction class.
    kPROPETDirectionClass = 5,
    /// PROPAN direction class.
    kPROPANDirectionClass = 6,
    /// PROPCS direction class.
    kPROPCSDirectionClass = 7,
    /// PROPPS direction class.
    kPROPPSDirectionClass = 8,
    /// PROPS direction class.
    kPROPSDirectionClass = 9,
    /// PROPWS direction class.
    kPROPWSDirectionClass = 10,
    /// PROPON direction class.
    kPROPONDirectionClass = 11,
    /// PROPSEN direction class.
    kPROPSENDirectionClass = 12,
    /// PROPLRE direction class.
    kPROPLREDirectionClass = 13,
    /// PROPLRO direction class.
    kPROPLRODirectionClass = 14,
    /// PROPRLE direction class.
    kPROPRLEDirectionClass = 15,
    /// PROPRLO direction class.
    kPROPRLODirectionClass = 16,
    /// PROPPDF direction class.
    kPROPPDFDirectionClass = 17,
    /// PROPNSM direction class.
    kPROPNSMDirectionClass = 18,
    /// PROPBN direction class.
    kPROPBNDirectionClass = 19,
    /// PROP num direction classes.
    kPROPNumDirectionClasses = 20
};

/// The type of prop char properties.
typedef UInt16 PropCharProperties;

/// The layout of prop table.
struct PropTable {
    Fixed version;
    UInt16 format;
    PropCharProperties defaultProps;
    SFNTLookupTable lookup;
};

/// The type of prop table.
typedef struct PropTable PropTable;

/// The layout of prop lookup segment.
struct PropLookupSegment {
    UInt16 lastGlyph;
    UInt16 firstGlyph;
    UInt16 value;
};

/// The type of prop lookup segment.
typedef struct PropLookupSegment PropLookupSegment;

/// The layout of prop lookup single.
struct PropLookupSingle {
    UInt16 glyph;
    PropCharProperties props;
};

/// The type of prop lookup single.
typedef struct PropLookupSingle PropLookupSingle;

/// Constants: TRAK tag and those like it.
enum {
    /// TRAK tag.
    kTRAKTag = 0x7472616B,
    /// TRAK current version.
    kTRAKCurrentVersion = 0x00010000,
    /// TRAK uniform format.
    kTRAKUniformFormat = 0
};

/// The type of trak value.
typedef SInt16 TrakValue;

/// The layout of trak table entry.
struct TrakTableEntry {
    Fixed track;
    UInt16 nameTableIndex;
    UInt16 sizesOffset;
};

/// The type of trak table entry.
typedef struct TrakTableEntry TrakTableEntry;

/// The layout of trak table data.
struct TrakTableData {
    UInt16 nTracks;
    UInt16 nSizes;
    UInt32 sizeTableOffset;
    TrakTableEntry trakTable[1];
};

/// The type of trak table data.
typedef struct TrakTableData TrakTableData;

/// The layout of trak table.
struct TrakTable {
    Fixed version;
    UInt16 format;
    UInt16 horizOffset;
    UInt16 vertOffset;
};

/// The type of trak table.
typedef struct TrakTable TrakTable;

/// Constants: KERN tag and those like it.
enum {
    /// KERN tag.
    kKERNTag = 0x6B65726E,
    /// KERN current version.
    kKERNCurrentVersion = 0x00010000,
    /// KERN vertical.
    kKERNVertical = 0x8000,
    /// KERN reset cross stream.
    kKERNResetCrossStream = 0x8000,
    /// KERN cross stream.
    kKERNCrossStream = 0x4000,
    /// KERN variation.
    kKERNVariation = 0x2000,
    /// KERN unused bits.
    kKERNUnusedBits = 0x1F00,
    /// KERN format mask.
    kKERNFormatMask = 0x00FF
};

/// Constants: KERN ordered list and those like it.
enum {
    /// KERN ordered list.
    kKERNOrderedList = 0,
    /// KERN state table.
    kKERNStateTable = 1,
    /// KERN simple array.
    kKERNSimpleArray = 2,
    /// KERN index array.
    kKERNIndexArray = 3
};

/// Constants: KERN line start and those like it.
enum {
    /// KERN line start.
    kKERNLineStart = 0x00000001,
    /// KERN line end kerning.
    kKERNLineEndKerning = 0x00000002,
    /// KERN no cross kerning.
    kKERNNoCrossKerning = 0x00000004,
    /// KERN notes requested.
    kKERNNotesRequested = 0x00000008,
    /// KERN no stake note.
    kKERNNoStakeNote = 1,
    /// KERN cross stream reset note.
    kKERNCrossStreamResetNote = 2,
    /// KERN not applied.
    kKERNNotApplied = 0x00000001
};

/// The type of kern table format.
typedef UInt8 KernTableFormat;

/// The type of kern subtable info.
typedef UInt16 KernSubtableInfo;

/// The type of kern kerning value.
typedef SInt16 KernKerningValue;

/// The type of kern array offset.
typedef UInt16 KernArrayOffset;

/// The layout of kern version 0 header.
struct KernVersion0Header {
    UInt16 version;
    UInt16 nTables;
    UInt16 firstSubtable[1];
};

/// The type of kern version 0 header.
typedef struct KernVersion0Header KernVersion0Header;

/// The layout of kern table header.
struct KernTableHeader {
    Fixed version;
    SInt32 nTables;
    UInt16 firstSubtable[1];
};

/// The type of kern table header.
typedef struct KernTableHeader KernTableHeader;

/// The type of kern table header ptr.
typedef KernTableHeader *KernTableHeaderPtr;

/// The type of kern table header handle.
typedef KernTableHeaderPtr *KernTableHeaderHandle;

/// The layout of kern kerning pair.
struct KernKerningPair {
    UInt16 left;
    UInt16 right;
};

/// The type of kern kerning pair.
typedef struct KernKerningPair KernKerningPair;

/// The layout of kern ordered list entry.
struct KernOrderedListEntry {
    KernKerningPair pair;
    KernKerningValue value;
};

/// The type of kern ordered list entry.
typedef struct KernOrderedListEntry KernOrderedListEntry;

/// The type of kern ordered list entry ptr.
typedef KernOrderedListEntry *KernOrderedListEntryPtr;

/// The layout of kern ordered list header.
struct KernOrderedListHeader {
    UInt16 nPairs;
    UInt16 searchRange;
    UInt16 entrySelector;
    UInt16 rangeShift;
    UInt16 table[1];
};

/// The type of kern ordered list header.
typedef struct KernOrderedListHeader KernOrderedListHeader;

/// The layout of kern state header.
struct KernStateHeader {
    STHeader header;
    UInt16 valueTable;
    UInt8 firstTable[1];
};

/// The type of kern state header.
typedef struct KernStateHeader KernStateHeader;

/// The layout of kern state entry.
struct KernStateEntry {
    UInt16 newState;
    UInt16 flags;
};

/// The type of kern state entry.
typedef struct KernStateEntry KernStateEntry;

/// The layout of kern offset table.
struct KernOffsetTable {
    UInt16 firstGlyph;
    UInt16 nGlyphs;
    KernArrayOffset offsetTable[1];
};

/// The type of kern offset table.
typedef struct KernOffsetTable KernOffsetTable;

/// The type of kern offset table ptr.
typedef KernOffsetTable *KernOffsetTablePtr;

/// The layout of kern simple array header.
struct KernSimpleArrayHeader {
    UInt16 rowWidth;
    UInt16 leftOffsetTable;
    UInt16 rightOffsetTable;
    KernArrayOffset theArray;
    UInt16 firstTable[1];
};

/// The type of kern simple array header.
typedef struct KernSimpleArrayHeader KernSimpleArrayHeader;

/// The layout of kern index array header.
struct KernIndexArrayHeader {
    UInt16 glyphCount;
    UInt8 kernValueCount;
    UInt8 leftClassCount;
    UInt8 rightClassCount;
    UInt8 flags;
    SInt16 kernValue[1];
    UInt8 leftClass[1];
    UInt8 rightClass[1];
    UInt8 kernIndex[1];
};

/// The type of kern index array header.
typedef struct KernIndexArrayHeader KernIndexArrayHeader;

/// The layout of kern format specific header.
union KernFormatSpecificHeader {
    KernOrderedListHeader orderedList;
    KernStateHeader stateTable;
    KernSimpleArrayHeader simpleArray;
    KernIndexArrayHeader indexArray;
};

/// The type of kern format specific header.
typedef union KernFormatSpecificHeader KernFormatSpecificHeader;

/// The layout of kern version 0 subtable header.
struct KernVersion0SubtableHeader {
    UInt16 version;
    UInt16 length;
    KernSubtableInfo stInfo;
    KernFormatSpecificHeader fsHeader;
};

/// The type of kern version 0 subtable header.
typedef struct KernVersion0SubtableHeader KernVersion0SubtableHeader;

/// The layout of kern subtable header.
struct KernSubtableHeader {
    SInt32 length;
    KernSubtableInfo stInfo;
    SInt16 tupleIndex;
    KernFormatSpecificHeader fsHeader;
};

/// The type of kern subtable header.
typedef struct KernSubtableHeader KernSubtableHeader;

/// The type of kern subtable header ptr.
typedef KernSubtableHeader *KernSubtableHeaderPtr;

/// Constants: KERX tag and those like it.
enum {
    /// KERX tag.
    kKERXTag = 0x6B657278,
    /// KERX current version.
    kKERXCurrentVersion = 0x00020000,
    /// KERX vertical.
    kKERXVertical = (int)0x80000000,
    /// KERX reset cross stream.
    kKERXResetCrossStream = 0x8000,
    /// KERX cross stream.
    kKERXCrossStream = 0x40000000,
    /// KERX variation.
    kKERXVariation = 0x20000000,
    /// KERX descending.
    kKERXDescending = 0x10000000,
    /// KERX unused bits.
    kKERXUnusedBits = 0x0FFFFF00,
    /// KERX format mask.
    kKERXFormatMask = 0x000000FF
};

/// Constants: KERX ordered list and those like it.
enum {
    /// KERX ordered list.
    kKERXOrderedList = 0,
    /// KERX state table.
    kKERXStateTable = 1,
    /// KERX simple array.
    kKERXSimpleArray = 2,
    /// KERX control point.
    kKERXControlPoint = 4,
    /// KERX index array.
    kKERXIndexArray = 6
};

/// Constants: KERX line start and those like it.
enum {
    /// KERX line start.
    kKERXLineStart = 0x00000001,
    /// KERX line end kerning.
    kKERXLineEndKerning = 0x00000002,
    /// KERX no cross kerning.
    kKERXNoCrossKerning = 0x00000004,
    /// KERX notes requested.
    kKERXNotesRequested = 0x00000008,
    /// KERX no stake note.
    kKERXNoStakeNote = 1,
    /// KERX cross stream reset note.
    kKERXCrossStreamResetNote = 2,
    /// KERX not applied.
    kKERXNotApplied = 0x00000001
};

/// Constants: KERX action type mask and those like it.
enum {
    /// KERX action type mask.
    kKERXActionTypeMask = (3U << 30),
    /// KERX action type control points.
    kKERXActionTypeControlPoints = (0U << 30),
    /// KERX action type anchor points.
    kKERXActionTypeAnchorPoints = (1U << 30),
    /// KERX action type coordinates.
    kKERXActionTypeCoordinates = (2U << 30),
    /// KERX unused flags.
    kKERXUnusedFlags = 0x3F000000,
    /// KERX action offset mask.
    kKERXActionOffsetMask = 0x00FFFFFF
};

/// A constant for KERX values are long.
enum {
    /// KERX values are long.
    kKERXValuesAreLong = 0x00000001
};

/// The type of kerx subtable coverage.
typedef UInt32 KerxSubtableCoverage;

/// The type of kerx array offset.
typedef UInt32 KerxArrayOffset;

/// The layout of kerx table header.
struct KerxTableHeader {
    Fixed version;
    UInt32 nTables;
    UInt32 firstSubtable[1];
};

/// The type of kerx table header.
typedef struct KerxTableHeader KerxTableHeader;

/// The type of kerx table header ptr.
typedef KerxTableHeader *KerxTableHeaderPtr;

/// The type of kerx table header handle.
typedef KerxTableHeaderPtr *KerxTableHeaderHandle;

/// The layout of kerx kerning pair.
struct KerxKerningPair {
    UInt16 left;
    UInt16 right;
};

/// The type of kerx kerning pair.
typedef struct KerxKerningPair KerxKerningPair;

/// The layout of kerx ordered list entry.
struct KerxOrderedListEntry {
    KerxKerningPair pair;
    KernKerningValue value;
};

/// The type of kerx ordered list entry.
typedef struct KerxOrderedListEntry KerxOrderedListEntry;

/// The type of kerx ordered list entry ptr.
typedef KerxOrderedListEntry *KerxOrderedListEntryPtr;

/// The layout of kerx ordered list header.
struct KerxOrderedListHeader {
    UInt32 nPairs;
    UInt32 searchRange;
    UInt32 entrySelector;
    UInt32 rangeShift;
    UInt32 table[1];
};

/// The type of kerx ordered list header.
typedef struct KerxOrderedListHeader KerxOrderedListHeader;

/// The layout of kerx state header.
struct KerxStateHeader {
    STXHeader header;
    UInt32 valueTable;
    UInt8 firstTable[1];
};

/// The type of kerx state header.
typedef struct KerxStateHeader KerxStateHeader;

/// The layout of kerx state entry.
struct KerxStateEntry {
    UInt16 newState;
    UInt16 flags;
    UInt16 valueIndex;
};

/// The type of kerx state entry.
typedef struct KerxStateEntry KerxStateEntry;

/// The layout of kerx control point header.
struct KerxControlPointHeader {
    STXHeader header;
    UInt32 flags;
    UInt8 firstTable[1];
};

/// The type of kerx control point header.
typedef struct KerxControlPointHeader KerxControlPointHeader;

/// The layout of kerx control point entry.
struct KerxControlPointEntry {
    UInt16 newState;
    UInt16 flags;
    UInt16 actionIndex;
};

/// The type of kerx control point entry.
typedef struct KerxControlPointEntry KerxControlPointEntry;

/// The layout of kerx control point action.
struct KerxControlPointAction {
    UInt16 markControlPoint;
    UInt16 currControlPoint;
};

/// The type of kerx control point action.
typedef struct KerxControlPointAction KerxControlPointAction;

/// The layout of kerx anchor point action.
struct KerxAnchorPointAction {
    UInt16 markAnchorPoint;
    UInt16 currAnchorPoint;
};

/// The type of kerx anchor point action.
typedef struct KerxAnchorPointAction KerxAnchorPointAction;

/// The layout of kerx coordinate action.
struct KerxCoordinateAction {
    UInt16 markX;
    UInt16 markY;
    UInt16 currX;
    UInt16 currY;
};

/// The type of kerx coordinate action.
typedef struct KerxCoordinateAction KerxCoordinateAction;

/// The layout of kerx simple array header.
struct KerxSimpleArrayHeader {
    UInt32 rowWidth;
    UInt32 leftOffsetTable;
    UInt32 rightOffsetTable;
    KerxArrayOffset theArray;
    UInt32 firstTable[1];
};

/// The type of kerx simple array header.
typedef struct KerxSimpleArrayHeader KerxSimpleArrayHeader;

/// The layout of kerx index array header.
struct KerxIndexArrayHeader {
    UInt32 flags;
    UInt16 rowCount;
    UInt16 columnCount;
    UInt32 rowIndexTableOffset;
    UInt32 columnIndexTableOffset;
    UInt32 kerningArrayOffset;
    UInt32 kerningVectorOffset;
};

/// The type of kerx index array header.
typedef struct KerxIndexArrayHeader KerxIndexArrayHeader;

/// The layout of kerx format specific header.
union KerxFormatSpecificHeader {
    KerxOrderedListHeader orderedList;
    KerxStateHeader stateTable;
    KerxSimpleArrayHeader simpleArray;
    KerxIndexArrayHeader indexArray;
    KerxControlPointHeader controlPoint;
};

/// The type of kerx format specific header.
typedef union KerxFormatSpecificHeader KerxFormatSpecificHeader;

/// The layout of kerx subtable header.
struct KerxSubtableHeader {
    UInt32 length;
    KerxSubtableCoverage stInfo;
    UInt32 tupleCount;
    KerxFormatSpecificHeader fsHeader;
};

/// The type of kerx subtable header.
typedef struct KerxSubtableHeader KerxSubtableHeader;

/// The type of kerx subtable header ptr.
typedef KerxSubtableHeader *KerxSubtableHeaderPtr;

/// Constants: BSLN tag and those like it.
enum {
    /// BSLN tag.
    kBSLNTag = 0x62736C6E,
    /// BSLN current version.
    kBSLNCurrentVersion = 0x00010000,
    /// BSLN distance format no map.
    kBSLNDistanceFormatNoMap = 0,
    /// BSLN distance format with map.
    kBSLNDistanceFormatWithMap = 1,
    /// BSLN control point format no map.
    kBSLNControlPointFormatNoMap = 2,
    /// BSLN control point format with map.
    kBSLNControlPointFormatWithMap = 3
};

/// Constants: BSLN roman baseline and those like it.
enum {
    /// BSLN roman baseline.
    kBSLNRomanBaseline = 0,
    /// BSLN ideographic center baseline.
    kBSLNIdeographicCenterBaseline = 1,
    /// BSLN ideographic low baseline.
    kBSLNIdeographicLowBaseline = 2,
    /// BSLN hanging baseline.
    kBSLNHangingBaseline = 3,
    /// BSLN math baseline.
    kBSLNMathBaseline = 4,
    /// BSLN ideographic high baseline.
    kBSLNIdeographicHighBaseline = 5,
    /// BSLN last baseline.
    kBSLNLastBaseline = 31,
    /// BSLN num baseline classes.
    kBSLNNumBaselineClasses = kBSLNLastBaseline + 1,
    /// BSLN no baseline.
    kBSLNNoBaseline = 255,
    /// BSLN no baseline override.
    kBSLNNoBaselineOverride = 255
};

/// The type of bsln baseline class.
typedef UInt32 BslnBaselineClass;

/// The type of bsln baseline record.
typedef Fixed BslnBaselineRecord[32];

/// The layout of bsln format 0 part.
struct BslnFormat0Part {
    SInt16 deltas[32];
};

/// The type of bsln format 0 part.
typedef struct BslnFormat0Part BslnFormat0Part;

/// The layout of bsln format 1 part.
struct BslnFormat1Part {
    SInt16 deltas[32];
    SFNTLookupTable mappingData;
};

/// The type of bsln format 1 part.
typedef struct BslnFormat1Part BslnFormat1Part;

/// The layout of bsln format 2 part.
struct BslnFormat2Part {
    UInt16 stdGlyph;
    SInt16 ctlPoints[32];
};

/// The type of bsln format 2 part.
typedef struct BslnFormat2Part BslnFormat2Part;

/// The layout of bsln format 3 part.
struct BslnFormat3Part {
    UInt16 stdGlyph;
    SInt16 ctlPoints[32];
    SFNTLookupTable mappingData;
};

/// The type of bsln format 3 part.
typedef struct BslnFormat3Part BslnFormat3Part;

/// The layout of bsln format union.
union BslnFormatUnion {
    BslnFormat0Part fmt0Part;
    BslnFormat1Part fmt1Part;
    BslnFormat2Part fmt2Part;
    BslnFormat3Part fmt3Part;
};

/// The type of bsln format union.
typedef union BslnFormatUnion BslnFormatUnion;

/// The type of bsln table format.
typedef UInt16 BslnTableFormat;

/// The layout of bsln table.
struct BslnTable {
    Fixed version;
    BslnTableFormat format;
    UInt16 defaultBaseline;
    BslnFormatUnion parts;
};

/// The type of bsln table.
typedef struct BslnTable BslnTable;

/// The type of bsln table ptr.
typedef BslnTable *BslnTablePtr;

/// The layout of ALMX header.
struct ALMXHeader {
    Fixed Version;
    UInt16 Flags;
    UInt16 NMasters;
    UInt16 FirstGlyph;
    UInt16 LastGlyph;
    SFNTLookupTable lookup;
};

/// The type of ALMX header.
typedef struct ALMXHeader ALMXHeader
    API_DEPRECATED("Superseded by OpenType", macos(10.0, 12.0), ios(1.0, 15.0), watchos(1.0, 8.0), tvos(1.0, 15.0));

/// The layout of ALMX glyph entry.
struct ALMXGlyphEntry {
    SInt16 GlyphIndexOffset;
    SInt16 HorizontalAdvance;
    SInt16 XOffsetToHOrigin;
    SInt16 VerticalAdvance;
    SInt16 YOffsetToVOrigin;
};

/// The type of ALMX glyph entry.
typedef struct ALMXGlyphEntry ALMXGlyphEntry
    API_DEPRECATED("Superseded by OpenType", macos(10.0, 12.0), ios(1.0, 15.0), watchos(1.0, 8.0), tvos(1.0, 15.0));

/// The layout of ROTA header.
struct ROTAHeader {
    Fixed Version;
    UInt16 Flags;
    UInt16 NMasters;
    UInt16 FirstGlyph;
    UInt16 LastGlyph;
    SFNTLookupTable lookup;
};

/// The type of ROTA header.
typedef struct ROTAHeader ROTAHeader
    API_DEPRECATED("Superseded by OpenType", macos(10.0, 12.0), ios(1.0, 15.0), watchos(1.0, 8.0), tvos(1.0, 15.0));

/// The layout of ROTA glyph entry.
struct ROTAGlyphEntry {
    SInt16 GlyphIndexOffset;
    SInt16 HBaselineOffset;
    SInt16 VBaselineOffset;
};

/// The type of ROTA glyph entry.
typedef struct ROTAGlyphEntry ROTAGlyphEntry
    API_DEPRECATED("Superseded by OpenType", macos(10.0, 12.0), ios(1.0, 15.0), watchos(1.0, 8.0), tvos(1.0, 15.0));

/// A constant for ANKR current version.
enum {
    /// ANKR current version.
    kANKRCurrentVersion = 0
};

/// The layout of anchor point.
struct AnchorPoint {
    SInt16 x;
    SInt16 y;
};

/// The type of anchor point.
typedef struct AnchorPoint AnchorPoint;

/// The layout of anchor point table.
struct AnchorPointTable {
    UInt32 nPoints;
    AnchorPoint points[1];
};

/// The type of anchor point table.
typedef struct AnchorPointTable AnchorPointTable;

/// The layout of ankr table.
struct AnkrTable {
    UInt16 version;
    UInt16 flags;
    UInt32 lookupTableOffset;
    UInt32 anchorPointTableOffset;
};

/// The type of ankr table.
typedef struct AnkrTable AnkrTable;

/// A constant for LTAG current version.
enum {
    /// LTAG current version.
    kLTAGCurrentVersion = 1
};

/// The layout of ltag string range.
struct LtagStringRange {
    UInt16 offset;
    UInt16 length;
};

/// The type of ltag string range.
typedef struct LtagStringRange LtagStringRange;

/// The layout of ltag table.
struct LtagTable {
    UInt32 version;
    UInt32 flags;
    UInt32 numTags;
    LtagStringRange tagRange[1];
};

/// The type of ltag table.
typedef struct LtagTable LtagTable;

#pragma pack(pop)
#ifdef __cplusplus
}
#endif
#endif
