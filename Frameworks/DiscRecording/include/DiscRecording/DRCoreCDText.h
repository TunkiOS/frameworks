#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDRCDTextEncodingISOLatin1Modified = kCFStringEncodingISOLatin1,
    kDRCDTextEncodingASCII = kCFStringEncodingASCII
};

enum {
    kDRCDTextGenreCodeUnknown = 1,
    kDRCDTextGenreCodeAdultContemporary = 2,
    kDRCDTextGenreCodeAlternativeRock = 3,
    kDRCDTextGenreCodeChildrens = 4,
    kDRCDTextGenreCodeClassical = 5,
    kDRCDTextGenreCodeContemporaryChristian = 6,
    kDRCDTextGenreCodeCountry = 7,
    kDRCDTextGenreCodeDance = 8,
    kDRCDTextGenreCodeEasyListening = 9,
    kDRCDTextGenreCodeErotic = 10,
    kDRCDTextGenreCodeFolk = 11,
    kDRCDTextGenreCodeGospel = 12,
    kDRCDTextGenreCodeHipHop = 13,
    kDRCDTextGenreCodeJazz = 14,
    kDRCDTextGenreCodeLatin = 15,
    kDRCDTextGenreCodeMusical = 16,
    kDRCDTextGenreCodeNewAge = 17,
    kDRCDTextGenreCodeOpera = 18,
    kDRCDTextGenreCodeOperetta = 19,
    kDRCDTextGenreCodePop = 20,
    kDRCDTextGenreCodeRap = 21,
    kDRCDTextGenreCodeReggae = 22,
    kDRCDTextGenreCodeRock = 23,
    kDRCDTextGenreCodeRhythmAndBlues = 24,
    kDRCDTextGenreCodeSoundEffects = 25,
    kDRCDTextGenreCodeSoundtrack = 26,
    kDRCDTextGenreCodeSpokenWord = 27,
    kDRCDTextGenreCodeWorldMusic = 28
};
extern CFArrayRef DRCDTextBlockCreateArrayFromPackList(CFDataRef packs) API_AVAILABLE(macos(10.4));
struct __DRCDTextBlock;
typedef const struct __DRCDTextBlock *DRCDTextBlockRef;
extern CFTypeID DRCDTextBlockGetTypeID(void) API_AVAILABLE(macos(10.4));
extern DRCDTextBlockRef DRCDTextBlockCreate(CFStringRef language, CFStringEncoding encoding) API_AVAILABLE(macos(10.4));
extern CFDictionaryRef DRCDTextBlockGetProperties(DRCDTextBlockRef block) API_AVAILABLE(macos(10.4));
extern void DRCDTextBlockSetProperties(DRCDTextBlockRef block, CFDictionaryRef properties) API_AVAILABLE(macos(10.4));
extern CFArrayRef DRCDTextBlockGetTrackDictionaries(DRCDTextBlockRef block) API_AVAILABLE(macos(10.4));
extern void DRCDTextBlockSetTrackDictionaries(DRCDTextBlockRef block, CFArrayRef array) API_AVAILABLE(macos(10.4));
extern CFTypeRef DRCDTextBlockGetValue(DRCDTextBlockRef block, CFIndex trackIndex, CFStringRef key) API_AVAILABLE(macos(10.4));
extern void DRCDTextBlockSetValue(DRCDTextBlockRef block, CFIndex trackIndex, CFStringRef key, CFTypeRef value) API_AVAILABLE(macos(10.4));
extern UInt32 DRCDTextBlockFlatten(DRCDTextBlockRef block) API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextLanguageKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextCharacterCodeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextCFStringEncodingKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextCopyrightAssertedForSpecialMessagesKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextCopyrightAssertedForNamesKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextCopyrightAssertedForTitlesKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextTitleKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextPerformerKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextSongwriterKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextComposerKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextArrangerKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextSpecialMessageKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextDiscIdentKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextGenreKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextGenreCodeKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextClosedKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextMCNISRCKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextTOCKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextTOC2Key API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRCDTextSizeKey API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
