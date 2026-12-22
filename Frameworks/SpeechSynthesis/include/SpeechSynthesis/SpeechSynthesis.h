#pragma once
#include <os/availability.h>
#include <CoreServices/CoreServices.h>
#include <stdint.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    kTextToSpeechSynthType = 'ttsc',
    kTextToSpeechVoiceType = 'ttvd',
    kTextToSpeechVoiceFileType = 'ttvf',
    kTextToSpeechVoiceBundleType = 'ttvb'
};
#else

enum {
    kTextToSpeechSynthType = 'ttsc',
    kTextToSpeechVoiceType = 'ttvd',
    kTextToSpeechVoiceFileType = 'ttvf',
    kTextToSpeechVoiceBundleType = 'ttvb'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SInt32 {
    kNoEndingProsody = 1,
    kNoSpeechInterrupt = 2,
    kPreflightThenPause = 4
};
#else

enum {
    kNoEndingProsody = 1,
    kNoSpeechInterrupt = 2,
    kPreflightThenPause = 4
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SInt32 {
    kImmediate = 0,
    kEndOfWord = 1,
    kEndOfSentence = 2
};
#else

enum {
    kImmediate = 0,
    kEndOfWord = 1,
    kEndOfSentence = 2
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    soStatus = 'stat',
    soErrors = 'erro',
    soInputMode = 'inpt',
    soCharacterMode = 'char',
    soNumberMode = 'nmbr',
    soRate = 'rate',
    soPitchBase = 'pbas',
    soPitchMod = 'pmod',
    soVolume = 'volm',
    soSynthType = 'vers',
    soRecentSync = 'sync',
    soPhonemeSymbols = 'phsy',
    soCurrentVoice = 'cvox',
    soCommandDelimiter = 'dlim',
    soReset = 'rset',
    soCurrentA5 = 'myA5',
    soRefCon = 'refc',
    soTextDoneCallBack = 'tdcb',
    soSpeechDoneCallBack = 'sdcb',
    soSyncCallBack = 'sycb',
    soErrorCallBack = 'ercb',
    soPhonemeCallBack = 'phcb',
    soWordCallBack = 'wdcb',
    soSynthExtension = 'xtnd',
    soSoundOutput = 'sndo',
    soOutputToFileWithCFURL = 'opaf',
    soOutputToExtAudioFile = 'opax',
    soOutputToAudioDevice = 'opad',
    soPhonemeOptions = 'popt'
};
#else

enum {
    soStatus = 'stat',
    soErrors = 'erro',
    soInputMode = 'inpt',
    soCharacterMode = 'char',
    soNumberMode = 'nmbr',
    soRate = 'rate',
    soPitchBase = 'pbas',
    soPitchMod = 'pmod',
    soVolume = 'volm',
    soSynthType = 'vers',
    soRecentSync = 'sync',
    soPhonemeSymbols = 'phsy',
    soCurrentVoice = 'cvox',
    soCommandDelimiter = 'dlim',
    soReset = 'rset',
    soCurrentA5 = 'myA5',
    soRefCon = 'refc',
    soTextDoneCallBack = 'tdcb',
    soSpeechDoneCallBack = 'sdcb',
    soSyncCallBack = 'sycb',
    soErrorCallBack = 'ercb',
    soPhonemeCallBack = 'phcb',
    soWordCallBack = 'wdcb',
    soSynthExtension = 'xtnd',
    soSoundOutput = 'sndo',
    soOutputToFileWithCFURL = 'opaf',
    soOutputToExtAudioFile = 'opax',
    soOutputToAudioDevice = 'opad',
    soPhonemeOptions = 'popt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    modeText = 'TEXT',
    modePhonemes = 'PHON',
    modeTune = 'TUNE',
    modeNormal = 'NORM',
    modeLiteral = 'LTRL'
};
#else

enum {
    modeText = 'TEXT',
    modePhonemes = 'PHON',
    modeTune = 'TUNE',
    modeNormal = 'NORM',
    modeLiteral = 'LTRL'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSType {
    soVoiceDescription = 'info',
    soVoiceFile = 'fref'
};
#else

enum {
    soVoiceDescription = 'info',
    soVoiceFile = 'fref'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SInt32 {
    kSpeechGenerateTune = 1,
    kSpeechRelativePitch = 2,
    kSpeechRelativeDuration = 4,
    kSpeechShowSyllables = 8
};
#else

enum {
    kSpeechGenerateTune = 1,
    kSpeechRelativePitch = 2,
    kSpeechRelativeDuration = 4,
    kSpeechShowSyllables = 8
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_SpeechSynthesis = 'ttsp',
    kAudioUnitProperty_Voice = 3330,
    kAudioUnitProperty_SpeechChannel = 3331
};
#else

enum {
    kAudioUnitSubType_SpeechSynthesis = 'ttsp',
    kAudioUnitProperty_Voice = 3330,
    kAudioUnitProperty_SpeechChannel = 3331
};
#endif

#pragma pack(push, 2)
struct SpeechChannelRecord {
    long data[1];
};
#pragma pack(pop)
typedef struct SpeechChannelRecord SpeechChannelRecord;
typedef SpeechChannelRecord *SpeechChannel;

#pragma pack(push, 2)
struct VoiceSpec {
    OSType creator;
    OSType id;
};
#pragma pack(pop)
typedef struct VoiceSpec VoiceSpec;
typedef VoiceSpec *VoiceSpecPtr;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : SInt16 {
    kNeuter = 0,
    kMale = 1,
    kFemale = 2
};
#else

enum {
    kNeuter = 0,
    kMale = 1,
    kFemale = 2
};
#endif

#pragma pack(push, 2)
struct VoiceDescription {
    SInt32 length;
    VoiceSpec voice;
    SInt32 version;
    Str63 name;
    Str255 comment;
    SInt16 gender;
    SInt16 age;
    SInt16 script;
    SInt16 language;
    SInt16 region;
    SInt32 reserved[4];
};
#pragma pack(pop)
typedef struct VoiceDescription VoiceDescription;

struct VoiceFileInfo {
    FSSpec fileSpec;
    SInt16 resID;
};
typedef struct VoiceFileInfo VoiceFileInfo;

#pragma pack(push, 2)
struct SpeechStatusInfo {
    Boolean outputBusy;
    Boolean outputPaused;
    long inputBytesLeft;
    SInt16 phonemeCode;
};
#pragma pack(pop)
typedef struct SpeechStatusInfo SpeechStatusInfo;

#pragma pack(push, 2)
struct SpeechErrorInfo {
    SInt16 count;
    OSErr oldest;
    long oldPos;
    OSErr newest;
    long newPos;
};
#pragma pack(pop)
typedef struct SpeechErrorInfo SpeechErrorInfo;

#pragma pack(push, 2)
struct SpeechVersionInfo {
    OSType synthType;
    OSType synthSubType;
    OSType synthManufacturer;
    SInt32 synthFlags;
    NumVersion synthVersion;
};
#pragma pack(pop)
typedef struct SpeechVersionInfo SpeechVersionInfo;

struct PhonemeInfo {
    SInt16 opcode;
    Str15 phStr;
    Str31 exampleStr;
    SInt16 hiliteStart;
    SInt16 hiliteEnd;
};
typedef struct PhonemeInfo PhonemeInfo;

struct PhonemeDescriptor {
    SInt16 phonemeCount;
    PhonemeInfo thePhonemes[1];
};
typedef struct PhonemeDescriptor PhonemeDescriptor;

#pragma pack(push, 2)
struct SpeechXtndData {
    OSType synthCreator;
    Byte synthData[2];
};
#pragma pack(pop)
typedef struct SpeechXtndData SpeechXtndData;

struct DelimiterInfo {
    Byte startDelimiter[2];
    Byte endDelimiter[2];
};
typedef struct DelimiterInfo DelimiterInfo;
extern const CFStringRef kSpeechStatusProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorsProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechInputModeProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechCharacterModeProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechNumberModeProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechRateProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPitchBaseProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPitchModProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechVolumeProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSynthesizerInfoProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechRecentSyncProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeSymbolsProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechCurrentVoiceProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechCommandDelimiterProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechResetProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechOutputToFileURLProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechOutputToExtAudioFileProperty API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechOutputToAudioDeviceProperty API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechOutputToFileDescriptorProperty API_AVAILABLE(macos(10.9));
extern const CFStringRef kSpeechAudioOutputFormatProperty API_AVAILABLE(macos(10.9));
extern const CFStringRef kSpeechOutputChannelMapProperty API_AVAILABLE(macos(10.9));
extern const CFStringRef kSpeechRefConProperty API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechTextDoneCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSpeechDoneCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSyncCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorCFCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechWordCFCallBack API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeOptionsProperty API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechAudioUnitProperty API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechAudioGraphProperty API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechSynthExtensionProperty API_AVAILABLE(macos(10.9));
extern const CFStringRef kSpeechModeText API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechModePhoneme API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechModeTune API_AVAILABLE(macos(10.6));
extern const CFStringRef kSpeechModeNormal API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechModeLiteral API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechNoEndingProsody API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechNoSpeechInterrupt API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPreflightThenPause API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechStatusOutputBusy API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechStatusOutputPaused API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechStatusNumberOfCharactersLeft API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechStatusPhonemeCode API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorCount API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorOldest API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorOldestCharacterOffset API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorNewest API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorNewestCharacterOffset API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSynthesizerInfoIdentifier API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSynthesizerInfoManufacturer API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechSynthesizerInfoVersion API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeInfoOpcode API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeInfoSymbol API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeInfoExample API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeInfoHiliteStart API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechPhonemeInfoHiliteEnd API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechVoiceCreator API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechVoiceID API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechCommandPrefix API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechCommandSuffix API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryLocaleIdentifier API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryModificationDate API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryPronunciations API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryAbbreviations API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryEntrySpelling API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechDictionaryEntryPhonemes API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorCallbackSpokenString API_AVAILABLE(macos(10.5));
extern const CFStringRef kSpeechErrorCallbackCharacterOffset API_AVAILABLE(macos(10.5));
typedef void (*SpeechTextDoneProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, const void * _Nullable * _Nullable, unsigned long * _Nonnull, SInt32 * _Nonnull);
typedef void (*SpeechDoneProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull);
typedef void (*SpeechSyncProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, OSType);
typedef void (*SpeechErrorProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, OSErr, long);
typedef void (*SpeechPhonemeProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, SInt16);
typedef void (*SpeechWordProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, unsigned long, UInt16);
typedef SpeechTextDoneProcPtr SpeechTextDoneUPP;
typedef SpeechDoneProcPtr SpeechDoneUPP;
typedef SpeechSyncProcPtr SpeechSyncUPP;
typedef SpeechErrorProcPtr SpeechErrorUPP;
typedef SpeechPhonemeProcPtr SpeechPhonemeUPP;
typedef SpeechWordProcPtr SpeechWordUPP;
extern SpeechTextDoneUPP _Nonnull NewSpeechTextDoneUPP(SpeechTextDoneProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SpeechDoneUPP _Nonnull NewSpeechDoneUPP(SpeechDoneProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SpeechSyncUPP _Nonnull NewSpeechSyncUPP(SpeechSyncProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SpeechErrorUPP _Nonnull NewSpeechErrorUPP(SpeechErrorProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SpeechPhonemeUPP _Nonnull NewSpeechPhonemeUPP(SpeechPhonemeProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SpeechWordUPP _Nonnull NewSpeechWordUPP(SpeechWordProcPtr _Nonnull userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechTextDoneUPP(SpeechTextDoneUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechDoneUPP(SpeechDoneUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechSyncUPP(SpeechSyncUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechErrorUPP(SpeechErrorUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechPhonemeUPP(SpeechPhonemeUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeSpeechWordUPP(SpeechWordUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechTextDoneUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, const void * _Nullable * _Nullable nextBuf, unsigned long * _Nonnull byteLen, SInt32 * _Nonnull controlFlags, SpeechTextDoneUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechDoneUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, SpeechDoneUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechSyncUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, OSType syncMessage, SpeechSyncUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechErrorUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, OSErr theError, long bytePos, SpeechErrorUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechPhonemeUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, SInt16 phonemeOpcode, SpeechPhonemeUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeSpeechWordUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, unsigned long wordPos, UInt16 wordLen, SpeechWordUPP _Nonnull userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
typedef void (*SpeechErrorCFProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, CFErrorRef _Nonnull);
typedef void (*SpeechWordCFProcPtr)(SpeechChannel _Nonnull, SRefCon _Nonnull, CFStringRef _Nonnull, CFRange);
extern NumVersion SpeechManagerVersion(void) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr MakeVoiceSpec(OSType creator, OSType id, VoiceSpec * _Nonnull voice) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr CountVoices(SInt16 * _Nonnull numVoices) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr GetIndVoice(SInt16 index, VoiceSpec * _Nonnull voice) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr GetVoiceDescription(const VoiceSpec * _Nullable voice, VoiceDescription * _Nullable info, long infoLength) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr GetVoiceInfo(const VoiceSpec * _Nullable voice, OSType selector, void * _Nonnull voiceInfo) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr NewSpeechChannel(VoiceSpec * _Nullable voice, SpeechChannel _Nullable * _Nonnull chan) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr DisposeSpeechChannel(SpeechChannel _Nonnull chan) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr SpeakString(ConstStr255Param _Nonnull textToBeSpoken) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SpeakText(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SpeakBuffer(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes, SInt32 controlFlags) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr StopSpeech(SpeechChannel _Nonnull chan) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr StopSpeechAt(SpeechChannel _Nonnull chan, SInt32 whereToStop) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr PauseSpeechAt(SpeechChannel _Nonnull chan, SInt32 whereToPause) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr ContinueSpeech(SpeechChannel _Nonnull chan) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern SInt16 SpeechBusy(void) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern SInt16 SpeechBusySystemWide(void) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr SetSpeechRate(SpeechChannel _Nonnull chan, Fixed rate) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr GetSpeechRate(SpeechChannel _Nonnull chan, Fixed * _Nonnull rate) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr SetSpeechPitch(SpeechChannel _Nonnull chan, Fixed pitch) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr GetSpeechPitch(SpeechChannel _Nonnull chan, Fixed * _Nonnull pitch) API_DEPRECATED("No longer supported.", macos(10.0, 13.0));
extern OSErr SetSpeechInfo(SpeechChannel _Nonnull chan, OSType selector, const void * _Nullable speechInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr GetSpeechInfo(SpeechChannel _Nonnull chan, OSType selector, void * _Nonnull speechInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr TextToPhonemes(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes, Handle _Nonnull phonemeBuf, long * _Nonnull phonemeBytes) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr UseDictionary(SpeechChannel _Nonnull chan, Handle _Nonnull dictionary) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSErr SpeakCFString(SpeechChannel _Nonnull chan, CFStringRef _Nonnull aString, CFDictionaryRef _Nullable options) API_DEPRECATED("No longer supported.", macos(10.5, 13.0));
extern OSErr UseSpeechDictionary(SpeechChannel _Nonnull chan, CFDictionaryRef _Nonnull speechDictionary) API_DEPRECATED("No longer supported.", macos(10.5, 13.0));
extern OSErr CopyPhonemesFromText(SpeechChannel _Nonnull chan, CFStringRef _Nonnull text, __attribute__((cf_returns_retained)) CFStringRef _Nullable *phonemes) API_DEPRECATED("No longer supported.", macos(10.5, 13.0));
extern OSErr CopySpeechProperty(SpeechChannel _Nonnull chan, CFStringRef _Nonnull property, __attribute__((cf_returns_retained)) CFTypeRef _Nullable *object) API_DEPRECATED("No longer supported.", macos(10.5, 13.0));
extern OSErr SetSpeechProperty(SpeechChannel _Nonnull chan, CFStringRef _Nonnull property, CFTypeRef _Nullable object) API_DEPRECATED("No longer supported.", macos(10.5, 13.0));
extern OSErr SpeechSynthesisRegisterModuleURL(CFURLRef _Nonnull url) API_DEPRECATED("No longer supported.", macos(10.6, 13.0));
extern OSErr SpeechSynthesisUnregisterModuleURL(CFURLRef _Nonnull url) API_DEPRECATED("No longer supported.", macos(10.6, 13.0));

#ifdef __cplusplus
}
#endif
