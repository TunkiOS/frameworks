/// SFNTTypes: the structure of font files.
#ifndef __SFNTTYPES__
#define __SFNTTYPES__
#include <TargetConditionals.h>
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
/// The layout of sfnt directory entry.
struct sfntDirectoryEntry {
    FourCharCode tableTag;
    UInt32 checkSum;
    UInt32 offset;
    UInt32 length;
};

/// The type of sfnt directory entry.
typedef struct sfntDirectoryEntry sfntDirectoryEntry;

/// The layout of sfnt directory.
struct sfntDirectory {
    FourCharCode format;
    UInt16 numOffsets;
    UInt16 searchRange;
    UInt16 entrySelector;
    UInt16 rangeShift;
    sfntDirectoryEntry table[1];
};

/// The type of sfnt directory.
typedef struct sfntDirectory sfntDirectory;

/// A constant for sizeof sfnt directory.
enum {
    /// Sizeof sfnt directory.
    sizeof_sfntDirectory = 12
};

/// A constant for cmap font table tag.
enum {
    /// Cmap font table tag.
    cmapFontTableTag = 0x636D6170
};

/// Constants: font unicode platform and those like it.
enum {
    /// Font unicode platform.
    kFontUnicodePlatform = 0,
    /// Font macintosh platform.
    kFontMacintoshPlatform = 1,
    /// Font reserved platform.
    kFontReservedPlatform = 2,
    /// Font microsoft platform.
    kFontMicrosoftPlatform = 3,
    /// Font custom platform.
    kFontCustomPlatform = 4
};

/// Constants: font unicode default semantics and those like it.
enum {
    /// Font unicode default semantics.
    kFontUnicodeDefaultSemantics = 0,
    /// Font unicode v 1 1 semantics.
    kFontUnicodeV1_1Semantics = 1,
    /// Font ISO 10646 1993 semantics.
    kFontISO10646_1993Semantics = 2,
    /// Font unicode v 2 0 BMP only semantics.
    kFontUnicodeV2_0BMPOnlySemantics = 3,
    /// Font unicode v 2 0 full coverage semantics.
    kFontUnicodeV2_0FullCoverageSemantics = 4,
    /// Font unicode v 4 0 variation sequence semantics.
    kFontUnicodeV4_0VariationSequenceSemantics = 5,
    /// Font unicode full repertoire.
    kFontUnicode_FullRepertoire = 6
};

/// Constants: font roman script and those like it.
enum {
    /// Font roman script.
    kFontRomanScript = 0,
    /// Font japanese script.
    kFontJapaneseScript = 1,
    /// Font traditional chinese script.
    kFontTraditionalChineseScript = 2,
    /// Font chinese script.
    kFontChineseScript = kFontTraditionalChineseScript,
    /// Font korean script.
    kFontKoreanScript = 3,
    /// Font arabic script.
    kFontArabicScript = 4,
    /// Font hebrew script.
    kFontHebrewScript = 5,
    /// Font greek script.
    kFontGreekScript = 6,
    /// Font cyrillic script.
    kFontCyrillicScript = 7,
    /// Font russian.
    kFontRussian = kFontCyrillicScript,
    /// Font r symbol script.
    kFontRSymbolScript = 8,
    /// Font devanagari script.
    kFontDevanagariScript = 9,
    /// Font gurmukhi script.
    kFontGurmukhiScript = 10,
    /// Font gujarati script.
    kFontGujaratiScript = 11,
    /// Font oriya script.
    kFontOriyaScript = 12,
    /// Font bengali script.
    kFontBengaliScript = 13,
    /// Font tamil script.
    kFontTamilScript = 14,
    /// Font telugu script.
    kFontTeluguScript = 15,
    /// Font kannada script.
    kFontKannadaScript = 16,
    /// Font malayalam script.
    kFontMalayalamScript = 17,
    /// Font sinhalese script.
    kFontSinhaleseScript = 18,
    /// Font burmese script.
    kFontBurmeseScript = 19,
    /// Font khmer script.
    kFontKhmerScript = 20,
    /// Font thai script.
    kFontThaiScript = 21,
    /// Font laotian script.
    kFontLaotianScript = 22,
    /// Font georgian script.
    kFontGeorgianScript = 23,
    /// Font armenian script.
    kFontArmenianScript = 24,
    /// Font simple chinese script.
    kFontSimpleChineseScript = 25,
    /// Font tibetan script.
    kFontTibetanScript = 26,
    /// Font mongolian script.
    kFontMongolianScript = 27,
    /// Font geez script.
    kFontGeezScript = 28,
    /// Font ethiopic script.
    kFontEthiopicScript = kFontGeezScript,
    /// Font amharic script.
    kFontAmharicScript = kFontGeezScript,
    /// Font slavic script.
    kFontSlavicScript = 29,
    /// Font east european roman script.
    kFontEastEuropeanRomanScript = kFontSlavicScript,
    /// Font vietnamese script.
    kFontVietnameseScript = 30,
    /// Font extended arabic script.
    kFontExtendedArabicScript = 31,
    /// Font sindhi script.
    kFontSindhiScript = kFontExtendedArabicScript,
    /// Font uninterpreted script.
    kFontUninterpretedScript = 32
};

/// Constants: font microsoft symbol script and those like it.
enum {
    /// Font microsoft symbol script.
    kFontMicrosoftSymbolScript = 0,
    /// Font microsoft standard script.
    kFontMicrosoftStandardScript = 1,
    /// Font microsoft UCS 4 script.
    kFontMicrosoftUCS4Script = 10
};

/// Constants: font custom 8 bit script and those like it.
enum {
    /// Font custom 8 bit script.
    kFontCustom8BitScript = 0,
    /// Font custom 816 bit script.
    kFontCustom816BitScript = 1,
    /// Font custom 16 bit script.
    kFontCustom16BitScript = 2
};

/// Constants: font english language and those like it.
enum {
    /// Font english language.
    kFontEnglishLanguage = 0,
    /// Font french language.
    kFontFrenchLanguage = 1,
    /// Font german language.
    kFontGermanLanguage = 2,
    /// Font italian language.
    kFontItalianLanguage = 3,
    /// Font dutch language.
    kFontDutchLanguage = 4,
    /// Font swedish language.
    kFontSwedishLanguage = 5,
    /// Font spanish language.
    kFontSpanishLanguage = 6,
    /// Font danish language.
    kFontDanishLanguage = 7,
    /// Font portuguese language.
    kFontPortugueseLanguage = 8,
    /// Font norwegian language.
    kFontNorwegianLanguage = 9,
    /// Font hebrew language.
    kFontHebrewLanguage = 10,
    /// Font japanese language.
    kFontJapaneseLanguage = 11,
    /// Font arabic language.
    kFontArabicLanguage = 12,
    /// Font finnish language.
    kFontFinnishLanguage = 13,
    /// Font greek language.
    kFontGreekLanguage = 14,
    /// Font icelandic language.
    kFontIcelandicLanguage = 15,
    /// Font maltese language.
    kFontMalteseLanguage = 16,
    /// Font turkish language.
    kFontTurkishLanguage = 17,
    /// Font croatian language.
    kFontCroatianLanguage = 18,
    /// Font trad chinese language.
    kFontTradChineseLanguage = 19,
    /// Font urdu language.
    kFontUrduLanguage = 20,
    /// Font hindi language.
    kFontHindiLanguage = 21,
    /// Font thai language.
    kFontThaiLanguage = 22,
    /// Font korean language.
    kFontKoreanLanguage = 23,
    /// Font lithuanian language.
    kFontLithuanianLanguage = 24,
    /// Font polish language.
    kFontPolishLanguage = 25,
    /// Font hungarian language.
    kFontHungarianLanguage = 26,
    /// Font estonian language.
    kFontEstonianLanguage = 27,
    /// Font lettish language.
    kFontLettishLanguage = 28,
    /// Font latvian language.
    kFontLatvianLanguage = kFontLettishLanguage,
    /// Font saamisk language.
    kFontSaamiskLanguage = 29,
    /// Font lappish language.
    kFontLappishLanguage = kFontSaamiskLanguage,
    /// Font faeroese language.
    kFontFaeroeseLanguage = 30,
    /// Font farsi language.
    kFontFarsiLanguage = 31,
    /// Font persian language.
    kFontPersianLanguage = kFontFarsiLanguage,
    /// Font russian language.
    kFontRussianLanguage = 32,
    /// Font simp chinese language.
    kFontSimpChineseLanguage = 33,
    /// Font flemish language.
    kFontFlemishLanguage = 34,
    /// Font irish language.
    kFontIrishLanguage = 35,
    /// Font albanian language.
    kFontAlbanianLanguage = 36,
    /// Font romanian language.
    kFontRomanianLanguage = 37,
    /// Font czech language.
    kFontCzechLanguage = 38,
    /// Font slovak language.
    kFontSlovakLanguage = 39,
    /// Font slovenian language.
    kFontSlovenianLanguage = 40,
    /// Font yiddish language.
    kFontYiddishLanguage = 41,
    /// Font serbian language.
    kFontSerbianLanguage = 42,
    /// Font macedonian language.
    kFontMacedonianLanguage = 43,
    /// Font bulgarian language.
    kFontBulgarianLanguage = 44,
    /// Font ukrainian language.
    kFontUkrainianLanguage = 45,
    /// Font byelorussian language.
    kFontByelorussianLanguage = 46,
    /// Font uzbek language.
    kFontUzbekLanguage = 47,
    /// Font kazakh language.
    kFontKazakhLanguage = 48,
    /// Font azerbaijani language.
    kFontAzerbaijaniLanguage = 49,
    /// Font azerbaijan ar language.
    kFontAzerbaijanArLanguage = 50,
    /// Font armenian language.
    kFontArmenianLanguage = 51,
    /// Font georgian language.
    kFontGeorgianLanguage = 52,
    /// Font moldavian language.
    kFontMoldavianLanguage = 53,
    /// Font kirghiz language.
    kFontKirghizLanguage = 54,
    /// Font tajiki language.
    kFontTajikiLanguage = 55,
    /// Font turkmen language.
    kFontTurkmenLanguage = 56,
    /// Font mongolian language.
    kFontMongolianLanguage = 57,
    /// Font mongolian cyr language.
    kFontMongolianCyrLanguage = 58,
    /// Font pashto language.
    kFontPashtoLanguage = 59,
    /// Font kurdish language.
    kFontKurdishLanguage = 60,
    /// Font kashmiri language.
    kFontKashmiriLanguage = 61,
    /// Font sindhi language.
    kFontSindhiLanguage = 62,
    /// Font tibetan language.
    kFontTibetanLanguage = 63,
    /// Font nepali language.
    kFontNepaliLanguage = 64,
    /// Font sanskrit language.
    kFontSanskritLanguage = 65,
    /// Font marathi language.
    kFontMarathiLanguage = 66,
    /// Font bengali language.
    kFontBengaliLanguage = 67,
    /// Font assamese language.
    kFontAssameseLanguage = 68,
    /// Font gujarati language.
    kFontGujaratiLanguage = 69,
    /// Font punjabi language.
    kFontPunjabiLanguage = 70,
    /// Font oriya language.
    kFontOriyaLanguage = 71,
    /// Font malayalam language.
    kFontMalayalamLanguage = 72,
    /// Font kannada language.
    kFontKannadaLanguage = 73,
    /// Font tamil language.
    kFontTamilLanguage = 74,
    /// Font telugu language.
    kFontTeluguLanguage = 75,
    /// Font sinhalese language.
    kFontSinhaleseLanguage = 76,
    /// Font burmese language.
    kFontBurmeseLanguage = 77,
    /// Font khmer language.
    kFontKhmerLanguage = 78,
    /// Font lao language.
    kFontLaoLanguage = 79,
    /// Font vietnamese language.
    kFontVietnameseLanguage = 80,
    /// Font indonesian language.
    kFontIndonesianLanguage = 81,
    /// Font tagalog language.
    kFontTagalogLanguage = 82,
    /// Font malay roman language.
    kFontMalayRomanLanguage = 83,
    /// Font malay arabic language.
    kFontMalayArabicLanguage = 84,
    /// Font amharic language.
    kFontAmharicLanguage = 85,
    /// Font tigrinya language.
    kFontTigrinyaLanguage = 86,
    /// Font galla language.
    kFontGallaLanguage = 87,
    /// Font oromo language.
    kFontOromoLanguage = kFontGallaLanguage,
    /// Font somali language.
    kFontSomaliLanguage = 88,
    /// Font swahili language.
    kFontSwahiliLanguage = 89,
    /// Font ruanda language.
    kFontRuandaLanguage = 90,
    /// Font rundi language.
    kFontRundiLanguage = 91,
    /// Font chewa language.
    kFontChewaLanguage = 92,
    /// Font malagasy language.
    kFontMalagasyLanguage = 93,
    /// Font esperanto language.
    kFontEsperantoLanguage = 94,
    /// Font welsh language.
    kFontWelshLanguage = 128,
    /// Font basque language.
    kFontBasqueLanguage = 129,
    /// Font catalan language.
    kFontCatalanLanguage = 130,
    /// Font latin language.
    kFontLatinLanguage = 131,
    /// Font quechua language.
    kFontQuechuaLanguage = 132,
    /// Font guarani language.
    kFontGuaraniLanguage = 133,
    /// Font aymara language.
    kFontAymaraLanguage = 134,
    /// Font tatar language.
    kFontTatarLanguage = 135,
    /// Font uighur language.
    kFontUighurLanguage = 136,
    /// Font dzongkha language.
    kFontDzongkhaLanguage = 137,
    /// Font javanese rom language.
    kFontJavaneseRomLanguage = 138,
    /// Font sundanese rom language.
    kFontSundaneseRomLanguage = 139
};

/// Constants: font no platform code and those like it.
enum {
    /// Font no platform code.
    kFontNoPlatformCode = (unsigned int)(~0),
    /// Font no script code.
    kFontNoScriptCode = (unsigned int)(~0),
    /// Font no language code.
    kFontNoLanguageCode = (unsigned int)(~0)
};

/// The layout of sfnt c map sub header.
struct sfntCMapSubHeader {
    UInt16 format;
    UInt16 length;
    UInt16 languageID;
};

/// The type of sfnt c map sub header.
typedef struct sfntCMapSubHeader sfntCMapSubHeader;

/// A constant for sizeof sfnt c map sub header.
enum {
    /// Sizeof sfnt c map sub header.
    sizeof_sfntCMapSubHeader = 6
};

/// The layout of sfnt c map extended sub header.
struct sfntCMapExtendedSubHeader {
    UInt16 format;
    UInt16 reserved;
    UInt32 length;
    UInt32 language;
};

/// The type of sfnt c map extended sub header.
typedef struct sfntCMapExtendedSubHeader sfntCMapExtendedSubHeader;

/// A constant for sizeof sfnt c map extended sub header.
enum {
    /// Sizeof sfnt c map extended sub header.
    sizeof_sfntCMapExtendedSubHeader = 12
};

/// The layout of sfnt c map encoding.
struct sfntCMapEncoding {
    UInt16 platformID;
    UInt16 scriptID;
    UInt32 offset;
};

/// The type of sfnt c map encoding.
typedef struct sfntCMapEncoding sfntCMapEncoding;

/// A constant for sizeof sfnt c map encoding.
enum {
    /// Sizeof sfnt c map encoding.
    sizeof_sfntCMapEncoding = 8
};

/// The layout of sfnt c map header.
struct sfntCMapHeader {
    UInt16 version;
    UInt16 numTables;
    sfntCMapEncoding encoding[1];
};

/// The type of sfnt c map header.
typedef struct sfntCMapHeader sfntCMapHeader;

/// A constant for sizeof sfnt c map header.
enum {
    /// Sizeof sfnt c map header.
    sizeof_sfntCMapHeader = 4
};

/// A constant for name font table tag.
enum {
    /// Name font table tag.
    nameFontTableTag = 0x6E616D65
};

/// Constants: font copyright name and those like it.
enum {
    /// Font copyright name.
    kFontCopyrightName = 0,
    /// Font family name.
    kFontFamilyName = 1,
    /// Font style name.
    kFontStyleName = 2,
    /// Font unique name.
    kFontUniqueName = 3,
    /// Font full name.
    kFontFullName = 4,
    /// Font version name.
    kFontVersionName = 5,
    /// Font postscript name.
    kFontPostscriptName = 6,
    /// Font trademark name.
    kFontTrademarkName = 7,
    /// Font manufacturer name.
    kFontManufacturerName = 8,
    /// Font designer name.
    kFontDesignerName = 9,
    /// Font description name.
    kFontDescriptionName = 10,
    /// Font vendor URL name.
    kFontVendorURLName = 11,
    /// Font designer URL name.
    kFontDesignerURLName = 12,
    /// Font license description name.
    kFontLicenseDescriptionName = 13,
    /// Font license info URL name.
    kFontLicenseInfoURLName = 14,
    /// Font preferred family name.
    kFontPreferredFamilyName = 16,
    /// Font preferred subfamily name.
    kFontPreferredSubfamilyName = 17,
    /// Font mac compatible full name.
    kFontMacCompatibleFullName = 18,
    /// Font sample text name.
    kFontSampleTextName = 19,
    /// Font post script CID name.
    kFontPostScriptCIDName = 20,
    /// Font last reserved name.
    kFontLastReservedName = 255
};

/// A constant for font no name code.
enum {
    /// Font no name code.
    kFontNoNameCode = (unsigned int)(~0)
};

/// The layout of sfnt name record.
struct sfntNameRecord {
    UInt16 platformID;
    UInt16 scriptID;
    UInt16 languageID;
    UInt16 nameID;
    UInt16 length;
    UInt16 offset;
};

/// The type of sfnt name record.
typedef struct sfntNameRecord sfntNameRecord;

/// A constant for sizeof sfnt name record.
enum {
    /// Sizeof sfnt name record.
    sizeof_sfntNameRecord = 12
};

/// The layout of sfnt name header.
struct sfntNameHeader {
    UInt16 format;
    UInt16 count;
    UInt16 stringOffset;
    sfntNameRecord rec[1];
};

/// The type of sfnt name header.
typedef struct sfntNameHeader sfntNameHeader;

/// A constant for sizeof sfnt name header.
enum {
    /// Sizeof sfnt name header.
    sizeof_sfntNameHeader = 6
};

/// A constant for variation font table tag.
enum {
    /// Variation font table tag.
    variationFontTableTag = 0x66766172
};

/// The layout of sfnt variation axis.
struct sfntVariationAxis {
    FourCharCode axisTag;
    Fixed minValue;
    Fixed defaultValue;
    Fixed maxValue;
    SInt16 flags;
    SInt16 nameID;
};

/// The type of sfnt variation axis.
typedef struct sfntVariationAxis sfntVariationAxis;

/// A constant for sizeof sfnt variation axis.
enum {
    /// Sizeof sfnt variation axis.
    sizeof_sfntVariationAxis = 20
};

/// The layout of sfnt instance.
struct sfntInstance {
    SInt16 nameID;
    SInt16 flags;
    Fixed coord[1];
};

/// The type of sfnt instance.
typedef struct sfntInstance sfntInstance;

/// A constant for sizeof sfnt instance.
enum {
    /// Sizeof sfnt instance.
    sizeof_sfntInstance = 4
};

/// The layout of sfnt variation header.
struct sfntVariationHeader {
    Fixed version;
    UInt16 offsetToData;
    UInt16 countSizePairs;
    UInt16 axisCount;
    UInt16 axisSize;
    UInt16 instanceCount;
    UInt16 instanceSize;
    sfntVariationAxis axis[1];
    sfntInstance instance[1];
};

/// The type of sfnt variation header.
typedef struct sfntVariationHeader sfntVariationHeader;

/// A constant for sizeof sfnt variation header.
enum {
    /// Sizeof sfnt variation header.
    sizeof_sfntVariationHeader = 16
};

/// A constant for descriptor font table tag.
enum {
    /// Descriptor font table tag.
    descriptorFontTableTag = 0x66647363
};

/// The layout of sfnt font descriptor.
struct sfntFontDescriptor {
    FourCharCode name;
    Fixed value;
};

/// The type of sfnt font descriptor.
typedef struct sfntFontDescriptor sfntFontDescriptor;

/// The layout of sfnt descriptor header.
struct sfntDescriptorHeader {
    Fixed version;
    SInt32 descriptorCount;
    sfntFontDescriptor descriptor[1];
};

/// The type of sfnt descriptor header.
typedef struct sfntDescriptorHeader sfntDescriptorHeader;

/// A constant for sizeof sfnt descriptor header.
enum {
    /// Sizeof sfnt descriptor header.
    sizeof_sfntDescriptorHeader = 8
};

/// A constant for feature font table tag.
enum {
    /// Feature font table tag.
    featureFontTableTag = 0x66656174
};

/// The layout of sfnt feature name.
struct sfntFeatureName {
    UInt16 featureType;
    UInt16 settingCount;
    SInt32 offsetToSettings;
    UInt16 featureFlags;
    SInt16 nameID;
};

/// The type of sfnt feature name.
typedef struct sfntFeatureName sfntFeatureName;

/// The layout of sfnt font feature setting.
struct sfntFontFeatureSetting {
    UInt16 setting;
    SInt16 nameID;
};

/// The type of sfnt font feature setting.
typedef struct sfntFontFeatureSetting sfntFontFeatureSetting;

/// The layout of sfnt font run feature.
struct sfntFontRunFeature {
    UInt16 featureType;
    UInt16 setting;
};

/// The type of sfnt font run feature.
typedef struct sfntFontRunFeature sfntFontRunFeature;

/// The layout of sfnt feature header.
struct sfntFeatureHeader {
    SInt32 version;
    UInt16 featureNameCount;
    UInt16 featureSetCount;
    SInt32 reserved;
    sfntFeatureName names[1];
    sfntFontFeatureSetting settings[1];
    sfntFontRunFeature runs[1];
};

/// The type of sfnt feature header.
typedef struct sfntFeatureHeader sfntFeatureHeader;

/// A constant for os 2 font table tag.
enum {
    /// Os 2 font table tag.
    os2FontTableTag = 0x4F532F32
};

/// A constant for non glyph ID.
enum {
    /// Non glyph ID.
    nonGlyphID = 65535
};

/// The type of font name code.
typedef UInt32 FontNameCode;

/// The type of font platform code.
typedef UInt32 FontPlatformCode;

/// The type of font script code.
typedef UInt32 FontScriptCode;

/// The type of font language code.
typedef UInt32 FontLanguageCode;

/// The layout of font variation.
struct FontVariation {
    FourCharCode name;
    Fixed value;
};

/// The type of font variation.
typedef struct FontVariation FontVariation;

#pragma pack(pop)
#ifdef __cplusplus
}
#endif
#endif
