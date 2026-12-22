#pragma once
#include <os/availability.h>
#include <CarbonCore/IntlResources.h>
#include <Availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smSystemScript = -1,
    smCurrentScript = -2,
    smAllScripts = -3
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smRoman = 0,
    smJapanese = 1,
    smTradChinese = 2,
    smKorean = 3,
    smArabic = 4,
    smHebrew = 5,
    smGreek = 6,
    smCyrillic = 7,
    smRSymbol = 8,
    smDevanagari = 9,
    smGurmukhi = 10,
    smGujarati = 11,
    smOriya = 12,
    smBengali = 13,
    smTamil = 14,
    smTelugu = 15,
    smKannada = 16,
    smMalayalam = 17,
    smSinhalese = 18,
    smBurmese = 19,
    smKhmer = 20,
    smThai = 21,
    smLao = 22,
    smGeorgian = 23,
    smArmenian = 24,
    smSimpChinese = 25,
    smTibetan = 26,
    smMongolian = 27,
    smEthiopic = 28,
    smGeez = 28,
    smCentralEuroRoman = 29,
    smVietnamese = 30,
    smExtArabic = 31,
    smUninterp = 32
};

enum {
    smUnicodeScript = 126
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smChinese = 2,
    smRussian = 7,
    smLaotian = 22,
    smAmharic = 28,
    smSlavic = 29,
    smEastEurRoman = 29,
    smSindhi = 31,
    smKlingon = 32
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langEnglish = 0,
    langFrench = 1,
    langGerman = 2,
    langItalian = 3,
    langDutch = 4,
    langSwedish = 5,
    langSpanish = 6,
    langDanish = 7,
    langPortuguese = 8,
    langNorwegian = 9,
    langHebrew = 10,
    langJapanese = 11,
    langArabic = 12,
    langFinnish = 13,
    langGreek = 14,
    langIcelandic = 15,
    langMaltese = 16,
    langTurkish = 17,
    langCroatian = 18,
    langTradChinese = 19,
    langUrdu = 20,
    langHindi = 21,
    langThai = 22,
    langKorean = 23
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langLithuanian = 24,
    langPolish = 25,
    langHungarian = 26,
    langEstonian = 27,
    langLatvian = 28,
    langSami = 29,
    langFaroese = 30,
    langFarsi = 31,
    langPersian = 31,
    langRussian = 32,
    langSimpChinese = 33,
    langFlemish = 34,
    langIrishGaelic = 35,
    langAlbanian = 36,
    langRomanian = 37,
    langCzech = 38,
    langSlovak = 39,
    langSlovenian = 40,
    langYiddish = 41,
    langSerbian = 42,
    langMacedonian = 43,
    langBulgarian = 44,
    langUkrainian = 45,
    langByelorussian = 46,
    langBelorussian = 46
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langUzbek = 47,
    langKazakh = 48,
    langAzerbaijani = 49,
    langAzerbaijanAr = 50,
    langArmenian = 51,
    langGeorgian = 52,
    langMoldavian = 53,
    langKirghiz = 54,
    langTajiki = 55,
    langTurkmen = 56,
    langMongolian = 57,
    langMongolianCyr = 58,
    langPashto = 59,
    langKurdish = 60,
    langKashmiri = 61,
    langSindhi = 62,
    langTibetan = 63,
    langNepali = 64,
    langSanskrit = 65,
    langMarathi = 66,
    langBengali = 67,
    langAssamese = 68,
    langGujarati = 69,
    langPunjabi = 70
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langOriya = 71,
    langMalayalam = 72,
    langKannada = 73,
    langTamil = 74,
    langTelugu = 75,
    langSinhalese = 76,
    langBurmese = 77,
    langKhmer = 78,
    langLao = 79,
    langVietnamese = 80,
    langIndonesian = 81,
    langTagalog = 82,
    langMalayRoman = 83,
    langMalayArabic = 84,
    langAmharic = 85,
    langTigrinya = 86,
    langOromo = 87,
    langSomali = 88,
    langSwahili = 89,
    langKinyarwanda = 90,
    langRuanda = 90,
    langRundi = 91,
    langNyanja = 92,
    langChewa = 92,
    langMalagasy = 93,
    langEsperanto = 94
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langWelsh = 128,
    langBasque = 129,
    langCatalan = 130,
    langLatin = 131,
    langQuechua = 132,
    langGuarani = 133,
    langAymara = 134,
    langTatar = 135,
    langUighur = 136,
    langDzongkha = 137,
    langJavaneseRom = 138,
    langSundaneseRom = 139,
    langGalician = 140,
    langAfrikaans = 141
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langBreton = 142,
    langInuktitut = 143,
    langScottishGaelic = 144,
    langManxGaelic = 145,
    langIrishGaelicScript = 146,
    langTongan = 147,
    langGreekAncient = 148,
    langGreenlandic = 149,
    langAzerbaijanRoman = 150,
    langNynorsk = 151
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langUnspecified = 32767
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    langPortugese = 8,
    langMalta = 16,
    langYugoslavian = 18,
    langChinese = 19,
    langLettish = 28,
    langLapponian = 29,
    langLappish = 29,
    langSaamisk = 29,
    langFaeroese = 30,
    langIrish = 35,
    langGalla = 87,
    langAfricaans = 141,
    langGreekPoly = 148
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verUS = 0,
    verFrance = 1,
    verBritain = 2,
    verGermany = 3,
    verItaly = 4,
    verNetherlands = 5,
    verFlemish = 6,
    verSweden = 7,
    verSpain = 8,
    verDenmark = 9,
    verPortugal = 10,
    verFrCanada = 11,
    verNorway = 12,
    verIsrael = 13,
    verJapan = 14,
    verAustralia = 15,
    verArabic = 16,
    verFinland = 17,
    verFrSwiss = 18,
    verGrSwiss = 19,
    verGreece = 20,
    verIceland = 21,
    verMalta = 22,
    verCyprus = 23,
    verTurkey = 24,
    verYugoCroatian = 25
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verNetherlandsComma = 26,
    verFlemishPoint = 27,
    verCanadaComma = 28,
    verCanadaPoint = 29,
    vervariantPortugal = 30,
    vervariantNorway = 31,
    vervariantDenmark = 32
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verIndiaHindi = 33,
    verPakistanUrdu = 34,
    verTurkishModified = 35,
    verItalianSwiss = 36,
    verInternational = 37,
    verRomania = 39,
    verGreekAncient = 40,
    verLithuania = 41,
    verPoland = 42,
    verHungary = 43,
    verEstonia = 44,
    verLatvia = 45,
    verSami = 46,
    verFaroeIsl = 47,
    verIran = 48,
    verRussia = 49,
    verIreland = 50,
    verKorea = 51,
    verChina = 52,
    verTaiwan = 53,
    verThailand = 54,
    verScriptGeneric = 55,
    verCzech = 56,
    verSlovak = 57,
    verEastAsiaGeneric = 58,
    verMagyar = 59,
    verBengali = 60,
    verBelarus = 61
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verUkraine = 62,
    verGreeceAlt = 64,
    verSerbian = 65,
    verSlovenian = 66,
    verMacedonian = 67,
    verCroatia = 68,
    verGermanReformed = 70,
    verBrazil = 71,
    verBulgaria = 72,
    verCatalonia = 73,
    verMultilingual = 74,
    verScottishGaelic = 75,
    verManxGaelic = 76,
    verBreton = 77,
    verNunavut = 78,
    verWelsh = 79,
    verIrishGaelicScript = 81,
    verEngCanada = 82,
    verBhutan = 83,
    verArmenian = 84,
    verGeorgian = 85,
    verSpLatinAmerica = 86,
    verTonga = 88,
    verFrenchUniversal = 91,
    verAustria = 92,
    verGujarati = 94,
    verPunjabi = 95,
    verIndiaUrdu = 96,
    verVietnam = 97
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verFrBelgium = 98,
    verUzbek = 99,
    verSingapore = 100,
    verNynorsk = 101,
    verAfrikaans = 102,
    verEsperanto = 103,
    verMarathi = 104,
    verTibetan = 105,
    verNepal = 106,
    verGreenland = 107,
    verIrelandEnglish = 108
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    verFrBelgiumLux = 6,
    verBelgiumLux = 6,
    verArabia = 16,
    verYugoslavia = 25,
    verBelgiumLuxPoint = 27,
    verIndia = 33,
    verPakistan = 34,
    verRumania = 39,
    verGreecePoly = 40,
    verLapland = 46,
    verFaeroeIsl = 47,
    verGenericFE = 58,
    verFarEastGeneric = 58,
    verByeloRussian = 61,
    verUkrania = 62,
    verAlternateGr = 64,
    verSerbia = 65,
    verSlovenia = 66,
    verMacedonia = 67,
    verBrittany = 77,
    verWales = 79,
    verArmenia = 84,
    verGeorgia = 85,
    verAustriaGerman = 92,
    verTibet = 105
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 13.0)) {
    minCountry = verUS,
    maxCountry = verIrelandEnglish
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    calGregorian = 0,
    calArabicCivil = 1,
    calArabicLunar = 2,
    calJapanese = 3,
    calJewish = 4,
    calCoptic = 5,
    calPersian = 6
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    intWestern = 0,
    intArabic = 1,
    intRoman = 2,
    intJapanese = 3,
    intEuropean = 4,
    intOutputMask = 32768
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smSingleByte = 0,
    smFirstByte = -1,
    smLastByte = 1,
    smMiddleByte = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smcTypeMask = 15,
    smcReserved = 240,
    smcClassMask = 3840,
    smcOrientationMask = 4096,
    smcRightMask = 8192,
    smcUpperMask = 16384,
    smcDoubleMask = 32768
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smCharPunct = 0,
    smCharAscii = 1,
    smCharEuro = 7,
    smCharExtAscii = 7,
    smCharKatakana = 2,
    smCharHiragana = 3,
    smCharIdeographic = 4,
    smCharTwoByteGreek = 5,
    smCharTwoByteRussian = 6,
    smCharBidirect = 8,
    smCharContextualLR = 9,
    smCharNonContextualLR = 10,
    smCharHangul = 12,
    smCharJamo = 13,
    smCharBopomofo = 14,
    smCharGanaKana = 15,
    smCharFISKana = 2,
    smCharFISGana = 3,
    smCharFISIdeo = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smCharFISGreek = 5,
    smCharFISRussian = 6,
    smPunctNormal = 0,
    smPunctNumber = 256,
    smPunctSymbol = 512,
    smPunctBlank = 768,
    smPunctRepeat = 1024,
    smPunctGraphic = 1280,
    smKanaSmall = 256,
    smKanaHardOK = 512,
    smKanaSoftOK = 768,
    smIdeographicLevel1 = 0,
    smIdeographicLevel2 = 256,
    smIdeographicUser = 512,
    smFISClassLvl1 = 0,
    smFISClassLvl2 = 256,
    smFISClassUser = 512,
    smJamoJaeum = 0,
    smJamoBogJaeum = 256,
    smJamoMoeum = 512,
    smJamoBogMoeum = 768
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smCharHorizontal = 0,
    smCharVertical = 4096,
    smCharLeft = 0,
    smCharRight = 8192,
    smCharLower = 0,
    smCharUpper = 16384,
    smChar1byte = 0,
    smChar2byte = 32768
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smTransAscii = 0,
    smTransNative = 1,
    smTransCase = 254,
    smTransSystem = 255,
    smTransAscii1 = 2,
    smTransAscii2 = 3,
    smTransKana1 = 4,
    smTransKana2 = 5
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smTransGana2 = 7,
    smTransHangul2 = 8,
    smTransJamo2 = 9,
    smTransBopomofo2 = 10,
    smTransLower = 16384,
    smTransUpper = 32768,
    smTransRuleBaseFormat = 1,
    smTransHangulFormat = 2,
    smTransPreDoubleByting = 1,
    smTransPreLowerCasing = 2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smMaskAll = (int)4294967295U,
    smMaskAscii = 1,
    smMaskNative = 2,
    smMaskAscii1 = 4,
    smMaskAscii2 = 8,
    smMaskKana1 = 16,
    smMaskKana2 = 32,
    smMaskGana2 = 128,
    smMaskHangul2 = 256,
    smMaskJamo2 = 512,
    smMaskBopomofo2 = 1024
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    iuSystemScript = -1,
    iuCurrentScript = -2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smKeyNextScript = -1,
    smKeySysScript = -2,
    smKeySwapScript = -3,
    smKeyNextKybd = -4,
    smKeySwapKybd = -5,
    smKeyDisableKybds = -6,
    smKeyEnableKybds = -7,
    smKeyToggleInline = -8,
    smKeyToggleDirection = -9,
    smKeyNextInputMethod = -10,
    smKeySwapInputMethod = -11,
    smKeyDisableKybdSwitch = -12,
    smKeySetDirLeftRight = -15,
    smKeySetDirRightLeft = -16,
    smKeyRoman = -17
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smKeyForceKeyScriptBit = 7,
    smKeyForceKeyScriptMask = 1 << smKeyForceKeyScriptBit
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    romanSysFond = 16383,
    romanAppFond = 3,
    romanFlags = 7,
    smFondStart = 16384,
    smFondEnd = 49152,
    smUprHalfCharSet = 128
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    diaeresisUprY = 217,
    fraction = 218,
    intlCurrency = 219,
    leftSingGuillemet = 220,
    rightSingGuillemet = 221,
    fiLigature = 222,
    flLigature = 223,
    dblDagger = 224,
    centeredDot = 225,
    baseSingQuote = 226,
    baseDblQuote = 227,
    perThousand = 228,
    circumflexUprA = 229,
    circumflexUprE = 230,
    acuteUprA = 231,
    diaeresisUprE = 232,
    graveUprE = 233,
    acuteUprI = 234,
    circumflexUprI = 235,
    diaeresisUprI = 236,
    graveUprI = 237,
    acuteUprO = 238,
    circumflexUprO = 239,
    appleLogo = 240,
    graveUprO = 241,
    acuteUprU = 242,
    circumflexUprU = 243,
    graveUprU = 244,
    dotlessLwrI = 245,
    circumflex = 246,
    tilde = 247,
    macron = 248,
    breveMark = 249,
    overDot = 250,
    ringMark = 251,
    cedilla = 252,
    doubleAcute = 253,
    ogonek = 254,
    hachek = 255
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenIntl = 4,
    tokenEmpty = -1
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenUnknown = 0,
    tokenWhite = 1,
    tokenLeftLit = 2,
    tokenRightLit = 3,
    tokenAlpha = 4,
    tokenNumeric = 5,
    tokenNewLine = 6,
    tokenLeftComment = 7,
    tokenRightComment = 8,
    tokenLiteral = 9,
    tokenEscape = 10,
    tokenAltNum = 11,
    tokenRealNum = 12,
    tokenAltReal = 13,
    tokenReserve1 = 14,
    tokenReserve2 = 15,
    tokenLeftParen = 16,
    tokenRightParen = 17,
    tokenLeftBracket = 18,
    tokenRightBracket = 19
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenLeftCurly = 20,
    tokenRightCurly = 21,
    tokenLeftEnclose = 22,
    tokenRightEnclose = 23,
    tokenPlus = 24,
    tokenMinus = 25,
    tokenAsterisk = 26,
    tokenDivide = 27,
    tokenPlusMinus = 28,
    tokenSlash = 29,
    tokenBackSlash = 30,
    tokenLess = 31,
    tokenGreat = 32,
    tokenEqual = 33,
    tokenLessEqual2 = 34,
    tokenLessEqual1 = 35,
    tokenGreatEqual2 = 36,
    tokenGreatEqual1 = 37,
    token2Equal = 38,
    tokenColonEqual = 39
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenNotEqual = 40,
    tokenLessGreat = 41,
    tokenExclamEqual = 42,
    tokenExclam = 43,
    tokenTilde = 44,
    tokenComma = 45,
    tokenPeriod = 46,
    tokenLeft2Quote = 47,
    tokenRight2Quote = 48,
    tokenLeft1Quote = 49,
    tokenRight1Quote = 50,
    token2Quote = 51,
    token1Quote = 52,
    tokenSemicolon = 53,
    tokenPercent = 54,
    tokenCaret = 55,
    tokenUnderline = 56,
    tokenAmpersand = 57,
    tokenAtSign = 58,
    tokenBar = 59
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenQuestion = 60,
    tokenPi = 61,
    tokenRoot = 62,
    tokenSigma = 63,
    tokenIntegral = 64,
    tokenMicro = 65,
    tokenCapPi = 66,
    tokenInfinity = 67,
    tokenColon = 68,
    tokenHash = 69,
    tokenDollar = 70,
    tokenNoBreakSpace = 71,
    tokenFraction = 72,
    tokenIntlCurrency = 73,
    tokenLeftSingGuillemet = 74,
    tokenRightSingGuillemet = 75,
    tokenPerThousand = 76,
    tokenEllipsis = 77,
    tokenCenterDot = 78,
    tokenNil = 127
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    delimPad = -2,
    tokenTilda = 44,
    tokenCarat = 55
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smWordSelectTable = 0,
    smWordWrapTable = 1,
    smNumberPartsTable = 2,
    smUnTokenTable = 3,
    smWhiteSpaceList = 4,
    iuWordSelectTable = 0,
    iuWordWrapTable = 1,
    iuNumberPartsTable = 2,
    iuUnTokenTable = 3,
    iuWhiteSpaceList = 4
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    tokenOK = 0,
    tokenOverflow = 1,
    stringOverflow = 2,
    badDelim = 3,
    badEnding = 4,
    crash = 5
};
typedef SInt8 TokenResults API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef char CharByteTable[256] API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef short ScriptTokenType API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef ScriptTokenType DelimType[2] API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef ScriptTokenType CommentType[4] API_DEPRECATED("No longer supported.", macos(10.0, 13.0));

#pragma pack(push, 2)
struct API_DEPRECATED("No longer supported.", macos(10.0, 13.0)) TokenRec {
    ScriptTokenType theToken;
    Ptr position;
    long length;
    StringPtr stringPosition;
};
#pragma pack(pop)
typedef struct TokenRec TokenRec API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef TokenRec *TokenRecPtr API_DEPRECATED("No longer supported.", macos(10.0, 13.0));

#pragma pack(push, 2)
struct API_DEPRECATED("No longer supported.", macos(10.0, 13.0)) TokenBlock {
    Ptr source;
    long sourceLength;
    Ptr tokenList;
    long tokenLength;
    long tokenCount;
    Ptr stringList;
    long stringLength;
    long stringCount;
    Boolean doString;
    Boolean doAppend;
    Boolean doAlphanumeric;
    Boolean doNest;
    ScriptTokenType leftDelims[2];
    ScriptTokenType rightDelims[2];
    ScriptTokenType leftComment[4];
    ScriptTokenType rightComment[4];
    ScriptTokenType escapeCode;
    ScriptTokenType decimalCode;
    Handle itlResource;
    long reserved[8];
};
#pragma pack(pop)
typedef struct TokenBlock TokenBlock API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
typedef TokenBlock *TokenBlockPtr API_DEPRECATED("No longer supported.", macos(10.0, 13.0));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smNotInstalled = 0,
    smBadVerb = -1,
    smBadScript = -2
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smfShowIcon = 31,
    smfDualCaret = 30,
    smfNameTagEnab = 29,
    smfUseAssocFontInfo = 28,
    smfDisableKeyScriptSync = 27
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smfDisableKeyScriptSyncMask = 1L << smfDisableKeyScriptSync
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smSysScript = 18,
    smKeyScript = 22,
    smKCHRCache = 38,
    smRegionCode = 40
};
extern long GetScriptManagerVariable(short selector) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));
extern OSErr SetScriptManagerVariable(short selector, long param) API_DEPRECATED("No longer supported.", macos(10.0, 10.5));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) {
    smsfIntellCP = 0,
    smsfSingByte = 1,
    smsfNatCase = 2,
    smsfContext = 3,
    smsfNoForceFont = 4,
    smsfB0Digits = 5,
    smsfAutoInit = 6,
    smsfUnivExt = 7,
    smsfSynchUnstyledTE = 8,
    smsfForms = 13,
    smsfLigatures = 14,
    smsfReverse = 15
};

#ifdef __cplusplus
}
#endif
