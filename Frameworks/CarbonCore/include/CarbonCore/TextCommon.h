#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kTextFlushDefault = 0,
    kTextCenter = 1,
    kTextFlushRight = -1,
    kTextFlushLeft = -2
};
typedef UInt32 TextEncodingBase;

enum {
    kTextEncodingMacRoman = 0,
    kTextEncodingMacJapanese = 1,
    kTextEncodingMacChineseTrad = 2,
    kTextEncodingMacKorean = 3,
    kTextEncodingMacArabic = 4,
    kTextEncodingMacHebrew = 5,
    kTextEncodingMacGreek = 6,
    kTextEncodingMacCyrillic = 7,
    kTextEncodingMacDevanagari = 9,
    kTextEncodingMacGurmukhi = 10,
    kTextEncodingMacGujarati = 11,
    kTextEncodingMacOriya = 12,
    kTextEncodingMacBengali = 13,
    kTextEncodingMacTamil = 14,
    kTextEncodingMacTelugu = 15,
    kTextEncodingMacKannada = 16,
    kTextEncodingMacMalayalam = 17,
    kTextEncodingMacSinhalese = 18,
    kTextEncodingMacBurmese = 19,
    kTextEncodingMacKhmer = 20,
    kTextEncodingMacThai = 21,
    kTextEncodingMacLaotian = 22,
    kTextEncodingMacGeorgian = 23,
    kTextEncodingMacArmenian = 24,
    kTextEncodingMacChineseSimp = 25,
    kTextEncodingMacTibetan = 26,
    kTextEncodingMacMongolian = 27,
    kTextEncodingMacEthiopic = 28,
    kTextEncodingMacCentralEurRoman = 29,
    kTextEncodingMacVietnamese = 30,
    kTextEncodingMacExtArabic = 31,
    kTextEncodingMacSymbol = 33,
    kTextEncodingMacDingbats = 34,
    kTextEncodingMacTurkish = 35,
    kTextEncodingMacCroatian = 36,
    kTextEncodingMacIcelandic = 37,
    kTextEncodingMacRomanian = 38,
    kTextEncodingMacCeltic = 39,
    kTextEncodingMacGaelic = 40,
    kTextEncodingMacKeyboardGlyphs = 41
};

enum {
    kTextEncodingMacTradChinese = kTextEncodingMacChineseTrad,
    kTextEncodingMacRSymbol = 8,
    kTextEncodingMacSimpChinese = kTextEncodingMacChineseSimp,
    kTextEncodingMacGeez = kTextEncodingMacEthiopic,
    kTextEncodingMacEastEurRoman = kTextEncodingMacCentralEurRoman,
    kTextEncodingMacUninterp = 32
};

enum {
    kTextEncodingMacUnicode = 126
};

enum {
    kTextEncodingMacFarsi = 140,
    kTextEncodingMacUkrainian = 152,
    kTextEncodingMacInuit = 236,
    kTextEncodingMacVT100 = 252
};

enum {
    kTextEncodingMacHFS = 255
};

enum {
    kTextEncodingUnicodeDefault = 256,
    kTextEncodingUnicodeV1_1 = 257,
    kTextEncodingISO10646_1993 = 257,
    kTextEncodingUnicodeV2_0 = 259,
    kTextEncodingUnicodeV2_1 = 259,
    kTextEncodingUnicodeV3_0 = 260,
    kTextEncodingUnicodeV3_1 = 261,
    kTextEncodingUnicodeV3_2 = 262,
    kTextEncodingUnicodeV4_0 = 264,
    kTextEncodingUnicodeV5_0 = 266,
    kTextEncodingUnicodeV5_1 = 267,
    kTextEncodingUnicodeV6_0 = 269,
    kTextEncodingUnicodeV6_1 = 270,
    kTextEncodingUnicodeV6_3 = 272,
    kTextEncodingUnicodeV7_0 = 273,
    kTextEncodingUnicodeV8_0 = 274,
    kTextEncodingUnicodeV9_0 = 275,
    kTextEncodingUnicodeV10_0 = 276,
    kTextEncodingUnicodeV11_0 = 277,
    kTextEncodingUnicodeV12_1 = 278,
    kTextEncodingUnicodeV13_0 = 279,
    kTextEncodingUnicodeV14_0 = 280,
    kTextEncodingUnicodeV15_0 = 281,
    kTextEncodingUnicodeV15_1 = 282
};

enum {
    kTextEncodingISOLatin1 = 513,
    kTextEncodingISOLatin2 = 514,
    kTextEncodingISOLatin3 = 515,
    kTextEncodingISOLatin4 = 516,
    kTextEncodingISOLatinCyrillic = 517,
    kTextEncodingISOLatinArabic = 518,
    kTextEncodingISOLatinGreek = 519,
    kTextEncodingISOLatinHebrew = 520,
    kTextEncodingISOLatin5 = 521,
    kTextEncodingISOLatin6 = 522,
    kTextEncodingISOLatin7 = 525,
    kTextEncodingISOLatin8 = 526,
    kTextEncodingISOLatin9 = 527,
    kTextEncodingISOLatin10 = 528
};

enum {
    kTextEncodingDOSLatinUS = 1024,
    kTextEncodingDOSGreek = 1029,
    kTextEncodingDOSBalticRim = 1030,
    kTextEncodingDOSLatin1 = 1040,
    kTextEncodingDOSGreek1 = 1041,
    kTextEncodingDOSLatin2 = 1042,
    kTextEncodingDOSCyrillic = 1043,
    kTextEncodingDOSTurkish = 1044,
    kTextEncodingDOSPortuguese = 1045,
    kTextEncodingDOSIcelandic = 1046,
    kTextEncodingDOSHebrew = 1047,
    kTextEncodingDOSCanadianFrench = 1048,
    kTextEncodingDOSArabic = 1049,
    kTextEncodingDOSNordic = 1050,
    kTextEncodingDOSRussian = 1051,
    kTextEncodingDOSGreek2 = 1052,
    kTextEncodingDOSThai = 1053,
    kTextEncodingDOSJapanese = 1056,
    kTextEncodingDOSChineseSimplif = 1057,
    kTextEncodingDOSKorean = 1058,
    kTextEncodingDOSChineseTrad = 1059,
    kTextEncodingWindowsLatin1 = 1280,
    kTextEncodingWindowsANSI = 1280,
    kTextEncodingWindowsLatin2 = 1281,
    kTextEncodingWindowsCyrillic = 1282,
    kTextEncodingWindowsGreek = 1283,
    kTextEncodingWindowsLatin5 = 1284,
    kTextEncodingWindowsHebrew = 1285,
    kTextEncodingWindowsArabic = 1286,
    kTextEncodingWindowsBalticRim = 1287,
    kTextEncodingWindowsVietnamese = 1288,
    kTextEncodingWindowsKoreanJohab = 1296
};

enum {
    kTextEncodingUS_ASCII = 1536,
    kTextEncodingANSEL = 1537,
    kTextEncodingJIS_X0201_76 = 1568,
    kTextEncodingJIS_X0208_83 = 1569,
    kTextEncodingJIS_X0208_90 = 1570,
    kTextEncodingJIS_X0212_90 = 1571,
    kTextEncodingJIS_C6226_78 = 1572,
    kTextEncodingShiftJIS_X0213 = 1576,
    kTextEncodingJIS_X0213_MenKuTen = 1577,
    kTextEncodingGB_2312_80 = 1584,
    kTextEncodingGBK_95 = 1585,
    kTextEncodingGB_18030_2000 = 1586,
    kTextEncodingGB_18030_2005 = 1586,
    kTextEncodingKSC_5601_87 = 1600,
    kTextEncodingKSC_5601_92_Johab = 1601,
    kTextEncodingCNS_11643_92_P1 = 1617,
    kTextEncodingCNS_11643_92_P2 = 1618,
    kTextEncodingCNS_11643_92_P3 = 1619
};

enum {
    kTextEncodingISO_2022_JP = 2080,
    kTextEncodingISO_2022_JP_2 = 2081,
    kTextEncodingISO_2022_JP_1 = 2082,
    kTextEncodingISO_2022_JP_3 = 2083,
    kTextEncodingISO_2022_CN = 2096,
    kTextEncodingISO_2022_CN_EXT = 2097,
    kTextEncodingISO_2022_KR = 2112
};

enum {
    kTextEncodingEUC_JP = 2336,
    kTextEncodingEUC_CN = 2352,
    kTextEncodingEUC_TW = 2353,
    kTextEncodingEUC_KR = 2368
};

enum {
    kTextEncodingShiftJIS = 2561,
    kTextEncodingKOI8_R = 2562,
    kTextEncodingBig5 = 2563,
    kTextEncodingMacRomanLatin1 = 2564,
    kTextEncodingHZ_GB_2312 = 2565,
    kTextEncodingBig5_HKSCS_1999 = 2566,
    kTextEncodingVISCII = 2567,
    kTextEncodingKOI8_U = 2568,
    kTextEncodingBig5_E = 2569
};

enum {
    kTextEncodingNextStepLatin = 2817,
    kTextEncodingNextStepJapanese = 2818
};

enum {
    kTextEncodingEBCDIC_LatinCore = 3073,
    kTextEncodingEBCDIC_CP037 = 3074
};

enum {
    kTextEncodingMultiRun = 4095,
    kTextEncodingUnknown = 65535
};

enum {
    kTextEncodingEBCDIC_US = 3073
};
typedef UInt32 TextEncodingVariant;

enum {
    kTextEncodingDefaultVariant = 0
};

enum {
    kMacRomanDefaultVariant = 0,
    kMacRomanCurrencySignVariant = 1,
    kMacRomanEuroSignVariant = 2
};

enum {
    kMacCyrillicDefaultVariant = 0,
    kMacCyrillicCurrSignStdVariant = 1,
    kMacCyrillicCurrSignUkrVariant = 2,
    kMacCyrillicEuroSignVariant = 3
};

enum {
    kMacIcelandicStdDefaultVariant = 0,
    kMacIcelandicTTDefaultVariant = 1,
    kMacIcelandicStdCurrSignVariant = 2,
    kMacIcelandicTTCurrSignVariant = 3,
    kMacIcelandicStdEuroSignVariant = 4,
    kMacIcelandicTTEuroSignVariant = 5
};

enum {
    kMacCroatianDefaultVariant = 0,
    kMacCroatianCurrencySignVariant = 1,
    kMacCroatianEuroSignVariant = 2
};

enum {
    kMacRomanianDefaultVariant = 0,
    kMacRomanianCurrencySignVariant = 1,
    kMacRomanianEuroSignVariant = 2
};

enum {
    kMacJapaneseStandardVariant = 0,
    kMacJapaneseStdNoVerticalsVariant = 1,
    kMacJapaneseBasicVariant = 2,
    kMacJapanesePostScriptScrnVariant = 3,
    kMacJapanesePostScriptPrintVariant = 4,
    kMacJapaneseVertAtKuPlusTenVariant = 5
};

enum {
    kMacArabicStandardVariant = 0,
    kMacArabicTrueTypeVariant = 1,
    kMacArabicThuluthVariant = 2,
    kMacArabicAlBayanVariant = 3
};

enum {
    kMacFarsiStandardVariant = 0,
    kMacFarsiTrueTypeVariant = 1
};

enum {
    kMacHebrewStandardVariant = 0,
    kMacHebrewFigureSpaceVariant = 1
};

enum {
    kMacGreekDefaultVariant = 0,
    kMacGreekNoEuroSignVariant = 1,
    kMacGreekEuroSignVariant = 2
};

enum {
    kMacVT100DefaultVariant = 0,
    kMacVT100CurrencySignVariant = 1,
    kMacVT100EuroSignVariant = 2
};

enum {
    kUnicodeNoSubset = 0,
    kUnicodeNormalizationFormD = 5,
    kUnicodeNormalizationFormC = 3,
    kUnicodeHFSPlusDecompVariant = 8,
    kUnicodeHFSPlusCompVariant = 9
};

enum {
    kISOLatin1StandardVariant = 0,
    kISOLatin1MusicCDVariant = 1
};

enum {
    kISOLatinArabicImplicitOrderVariant = 0,
    kISOLatinArabicVisualOrderVariant = 1,
    kISOLatinArabicExplicitOrderVariant = 2
};

enum {
    kISOLatinHebrewImplicitOrderVariant = 0,
    kISOLatinHebrewVisualOrderVariant = 1,
    kISOLatinHebrewExplicitOrderVariant = 2
};

enum {
    kWindowsLatin1StandardVariant = 0,
    kWindowsLatin1PalmVariant = 1
};

enum {
    kDOSJapaneseStandardVariant = 0,
    kDOSJapanesePalmVariant = 1
};

enum {
    kEUC_CN_BasicVariant = 0,
    kEUC_CN_DOSVariant = 1
};

enum {
    kEUC_KR_BasicVariant = 0,
    kEUC_KR_DOSVariant = 1
};

enum {
    kShiftJIS_BasicVariant = 0,
    kShiftJIS_DOSVariant = 1,
    kShiftJIS_MusicCDVariant = 2
};

enum {
    kBig5_BasicVariant = 0,
    kBig5_StandardVariant = 1,
    kBig5_ETenVariant = 2,
    kBig5_DOSVariant = 3
};

enum {
    kMacRomanLatin1DefaultVariant = 0,
    kMacRomanLatin1StandardVariant = 2,
    kMacRomanLatin1TurkishVariant = 6,
    kMacRomanLatin1CroatianVariant = 8,
    kMacRomanLatin1IcelandicVariant = 11,
    kMacRomanLatin1RomanianVariant = 14
};

enum {
    kUnicodeNoCompatibilityVariant = 1,
    kUnicodeNoCorporateVariant = 4
};

enum {
    kMacRomanStandardVariant = 0,
    kMacIcelandicStandardVariant = 0,
    kMacIcelandicTrueTypeVariant = 1,
    kJapaneseStandardVariant = 0,
    kJapaneseStdNoVerticalsVariant = 1,
    kJapaneseBasicVariant = 2,
    kJapanesePostScriptScrnVariant = 3,
    kJapanesePostScriptPrintVariant = 4,
    kJapaneseVertAtKuPlusTenVariant = 5,
    kTextEncodingShiftJIS_X0213_00 = 1576,
    kHebrewStandardVariant = 0,
    kHebrewFigureSpaceVariant = 1,
    kUnicodeCanonicalDecompVariant = 2,
    kUnicodeMaxDecomposedVariant = 2,
    kUnicodeCanonicalCompVariant = 3,
    kUnicodeNoComposedVariant = 3
};
typedef UInt32 TextEncodingFormat;

enum {
    kTextEncodingDefaultFormat = 0,
    kUnicodeUTF16Format = 0,
    kUnicodeUTF7Format = 1,
    kUnicodeUTF8Format = 2,
    kUnicodeUTF32Format = 3,
    kUnicodeUTF16BEFormat = 4,
    kUnicodeUTF16LEFormat = 5,
    kUnicodeUTF32BEFormat = 6,
    kUnicodeUTF32LEFormat = 7,
    kUnicodeSCSUFormat = 8,
    kUnicode16BitFormat = 0,
    kUnicode32BitFormat = 3
};
typedef UInt32 TextEncoding;
typedef UInt32 TextEncodingNameSelector;

enum {
    kTextEncodingFullName = 0,
    kTextEncodingBaseName = 1,
    kTextEncodingVariantName = 2,
    kTextEncodingFormatName = 3
};

#pragma pack(push, 2)
struct TextEncodingRun {
    ByteOffset offset;
    TextEncoding textEncoding;
};
#pragma pack(pop)
typedef struct TextEncodingRun TextEncodingRun;
typedef TextEncodingRun *TextEncodingRunPtr;
typedef const TextEncodingRun *ConstTextEncodingRunPtr;

#pragma pack(push, 2)
struct ScriptCodeRun {
    ByteOffset offset;
    ScriptCode script;
};
#pragma pack(pop)
typedef struct ScriptCodeRun ScriptCodeRun;
typedef ScriptCodeRun *ScriptCodeRunPtr;
typedef const ScriptCodeRun *ConstScriptCodeRunPtr;
typedef UInt8 *TextPtr;
typedef const UInt8 *ConstTextPtr;
typedef UniChar *UniCharArrayPtr;
typedef const UniChar *ConstUniCharArrayPtr;
typedef UniCharArrayPtr *UniCharArrayHandle;
typedef unsigned long UniCharArrayOffset;

enum {
    kTextScriptDontCare = -128,
    kTextLanguageDontCare = -128,
    kTextRegionDontCare = -128
};

#pragma pack(push, 2)
struct TECInfo {
    UInt16 format;
    UInt16 tecVersion;
    UInt32 tecTextConverterFeatures;
    UInt32 tecUnicodeConverterFeatures;
    UInt32 tecTextCommonFeatures;
    Str31 tecTextEncodingsFolderName;
    Str31 tecExtensionFileName;
    UInt16 tecLowestTEFileVersion;
    UInt16 tecHighestTEFileVersion;
};
#pragma pack(pop)
typedef struct TECInfo TECInfo;
typedef TECInfo *TECInfoPtr;
typedef TECInfoPtr *TECInfoHandle;

enum {
    kTECInfoCurrentFormat = 2
};

enum {
    kTECKeepInfoFixBit = 0,
    kTECFallbackTextLengthFixBit = 1,
    kTECTextRunBitClearFixBit = 2,
    kTECTextToUnicodeScanFixBit = 3,
    kTECAddForceASCIIChangesBit = 4,
    kTECPreferredEncodingFixBit = 5,
    kTECAddTextRunHeuristicsBit = 6,
    kTECAddFallbackInterruptBit = 7
};

enum {
    kTECKeepInfoFixMask = 1L << kTECKeepInfoFixBit,
    kTECFallbackTextLengthFixMask = 1L << kTECFallbackTextLengthFixBit,
    kTECTextRunBitClearFixMask = 1L << kTECTextRunBitClearFixBit,
    kTECTextToUnicodeScanFixMask = 1L << kTECTextToUnicodeScanFixBit,
    kTECAddForceASCIIChangesMask = 1L << kTECAddForceASCIIChangesBit,
    kTECPreferredEncodingFixMask = 1L << kTECPreferredEncodingFixBit,
    kTECAddTextRunHeuristicsMask = 1L << kTECAddTextRunHeuristicsBit,
    kTECAddFallbackInterruptMask = 1L << kTECAddFallbackInterruptBit
};

enum {
    kUnicodeByteOrderMark = 65279,
    kUnicodeObjectReplacement = 65532,
    kUnicodeReplacementChar = 65533,
    kUnicodeSwappedByteOrderMark = 65534,
    kUnicodeNotAChar = 65535
};
typedef SInt32 UCCharPropertyType;

enum {
    kUCCharPropTypeGenlCategory = 1,
    kUCCharPropTypeCombiningClass = 2,
    kUCCharPropTypeBidiCategory = 3,
    kUCCharPropTypeDecimalDigitValue = 4
};
typedef UInt32 UCCharPropertyValue;

enum {
    kUCGenlCatOtherNotAssigned = 0,
    kUCGenlCatOtherControl = 1,
    kUCGenlCatOtherFormat = 2,
    kUCGenlCatOtherSurrogate = 3,
    kUCGenlCatOtherPrivateUse = 4,
    kUCGenlCatMarkNonSpacing = 5,
    kUCGenlCatMarkSpacingCombining = 6,
    kUCGenlCatMarkEnclosing = 7,
    kUCGenlCatNumberDecimalDigit = 8,
    kUCGenlCatNumberLetter = 9,
    kUCGenlCatNumberOther = 10,
    kUCGenlCatSeparatorSpace = 11,
    kUCGenlCatSeparatorLine = 12,
    kUCGenlCatSeparatorParagraph = 13,
    kUCGenlCatLetterUppercase = 14,
    kUCGenlCatLetterLowercase = 15,
    kUCGenlCatLetterTitlecase = 16,
    kUCGenlCatLetterModifier = 17,
    kUCGenlCatLetterOther = 18,
    kUCGenlCatPunctConnector = 20,
    kUCGenlCatPunctDash = 21,
    kUCGenlCatPunctOpen = 22,
    kUCGenlCatPunctClose = 23,
    kUCGenlCatPunctInitialQuote = 24,
    kUCGenlCatPunctFinalQuote = 25,
    kUCGenlCatPunctOther = 26,
    kUCGenlCatSymbolMath = 28,
    kUCGenlCatSymbolCurrency = 29,
    kUCGenlCatSymbolModifier = 30,
    kUCGenlCatSymbolOther = 31
};

enum {
    kUCBidiCatNotApplicable = 0,
    kUCBidiCatLeftRight = 1,
    kUCBidiCatRightLeft = 2,
    kUCBidiCatEuroNumber = 3,
    kUCBidiCatEuroNumberSeparator = 4,
    kUCBidiCatEuroNumberTerminator = 5,
    kUCBidiCatArabicNumber = 6,
    kUCBidiCatCommonNumberSeparator = 7,
    kUCBidiCatBlockSeparator = 8,
    kUCBidiCatSegmentSeparator = 9,
    kUCBidiCatWhitespace = 10,
    kUCBidiCatOtherNeutral = 11,
    kUCBidiCatRightLeftArabic = 12,
    kUCBidiCatLeftRightEmbedding = 13,
    kUCBidiCatRightLeftEmbedding = 14,
    kUCBidiCatLeftRightOverride = 15,
    kUCBidiCatRightLeftOverride = 16,
    kUCBidiCatPopDirectionalFormat = 17,
    kUCBidiCatNonSpacingMark = 18,
    kUCBidiCatBoundaryNeutral = 19,
    kUCBidiCatLeftRightIsolate = 20,
    kUCBidiCatRightLeftIsolate = 21,
    kUCBidiCatFirstStrongIsolate = 22,
    kUCBidiCatPopDirectionalIsolate = 23
};
extern TextEncoding CreateTextEncoding(TextEncodingBase encodingBase, TextEncodingVariant encodingVariant, TextEncodingFormat encodingFormat) API_AVAILABLE(macos(10.0));
extern TextEncodingBase GetTextEncodingBase(TextEncoding encoding) API_AVAILABLE(macos(10.0));
extern TextEncodingVariant GetTextEncodingVariant(TextEncoding encoding) API_AVAILABLE(macos(10.0));
extern TextEncodingFormat GetTextEncodingFormat(TextEncoding encoding) API_AVAILABLE(macos(10.0));
extern TextEncoding ResolveDefaultTextEncoding(TextEncoding encoding) API_AVAILABLE(macos(10.0));
extern OSStatus GetTextEncodingName(TextEncoding iEncoding, TextEncodingNameSelector iNamePartSelector, RegionCode iPreferredRegion, TextEncoding iPreferredEncoding, ByteCount iOutputBufLen, ByteCount *oNameLength, RegionCode *oActualRegion, TextEncoding *oActualEncoding, TextPtr oEncodingName) API_AVAILABLE(macos(10.0));
extern OSStatus TECGetInfo(TECInfoHandle *tecInfo) API_AVAILABLE(macos(10.0));
extern OSStatus UpgradeScriptInfoToTextEncoding(ScriptCode iTextScriptID, LangCode iTextLanguageID, RegionCode iRegionID, ConstStr255Param iTextFontname, TextEncoding *oEncoding) API_AVAILABLE(macos(10.0));
extern OSStatus RevertTextEncodingToScriptInfo(TextEncoding iEncoding, ScriptCode *oTextScriptID, LangCode *oTextLanguageID, Str255 oTextFontname) API_AVAILABLE(macos(10.0));
extern OSStatus GetTextEncodingFromScriptInfo(ScriptCode iTextScriptID, LangCode iTextLanguageID, RegionCode iTextRegionID, TextEncoding *oEncoding) API_AVAILABLE(macos(10.2));
extern OSStatus GetScriptInfoFromTextEncoding(TextEncoding iEncoding, ScriptCode *oTextScriptID, LangCode *oTextLanguageID) API_AVAILABLE(macos(10.2));
extern OSStatus NearestMacTextEncodings(TextEncoding generalEncoding, TextEncoding *bestMacEncoding, TextEncoding *alternateMacEncoding) API_AVAILABLE(macos(10.0));
extern OSStatus UCGetCharProperty(const UniChar *charPtr, UniCharCount textLength, UCCharPropertyType propType, UCCharPropertyValue *propValue) API_AVAILABLE(macos(10.0));

enum {
    kUCHighSurrogateRangeStart = 55296,
    kUCHighSurrogateRangeEnd = 56319,
    kUCLowSurrogateRangeStart = 56320,
    kUCLowSurrogateRangeEnd = 57343
};

#ifdef __cplusplus
}
#endif
