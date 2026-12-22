#pragma once
#include <os/availability.h>
#include <CoreServices/CoreServices.h>
#include <stdint.h>
#include <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSRNotAvailable = -5100,
    kSRInternalError = -5101,
    kSRComponentNotFound = -5102,
    kSROutOfMemory = -5103,
    kSRNotASpeechObject = -5104,
    kSRBadParameter = -5105,
    kSRParamOutOfRange = -5106,
    kSRBadSelector = -5107,
    kSRBufferTooSmall = -5108,
    kSRNotARecSystem = -5109,
    kSRFeedbackNotAvail = -5110,
    kSRCantSetProperty = -5111,
    kSRCantGetProperty = -5112,
    kSRCantSetDuringRecognition = -5113,
    kSRAlreadyListening = -5114,
    kSRNotListeningState = -5115,
    kSRModelMismatch = -5116,
    kSRNoClientLanguageModel = -5117,
    kSRNoPendingUtterances = -5118,
    kSRRecognitionCanceled = -5119,
    kSRRecognitionDone = -5120,
    kSROtherRecAlreadyModal = -5121,
    kSRHasNoSubItems = -5122,
    kSRSubItemNotFound = -5123,
    kSRLanguageModelTooBig = -5124,
    kSRAlreadyReleased = -5125,
    kSRAlreadyFinished = -5126,
    kSRWordNotFound = -5127,
    kSRNotFinishedWithRejection = -5128,
    kSRExpansionTooDeep = -5129,
    kSRTooManyElements = -5130,
    kSRCantAdd = -5131,
    kSRSndInSourceDisconnected = -5132,
    kSRCantReadLanguageObject = -5133,
    kSRNotImplementedYet = -5199
};
struct OpaqueSRSpeechObject;
typedef struct OpaqueSRSpeechObject *SRSpeechObject;
typedef SRSpeechObject SRRecognitionSystem;
typedef SRSpeechObject SRRecognizer;
typedef SRSpeechObject SRSpeechSource;
typedef SRSpeechSource SRRecognitionResult;
typedef SRSpeechObject SRLanguageObject;
typedef SRLanguageObject SRLanguageModel;
typedef SRLanguageObject SRPath;
typedef SRLanguageObject SRPhrase;
typedef SRLanguageObject SRWord;
typedef UInt16 SRSpeedSetting;
typedef UInt16 SRRejectionLevel;

#pragma pack(push, 2)
struct SRCallBackStruct {
    UInt32 what;
    long message;
    SRRecognizer instance;
    OSErr status;
    SInt16 flags;
    SRefCon refCon;
};
#pragma pack(pop)
typedef struct SRCallBackStruct SRCallBackStruct;
typedef void (*SRCallBackProcPtr)(SRCallBackStruct *);
typedef SRCallBackProcPtr SRCallBackUPP;
extern SRCallBackUPP NewSRCallBackUPP(SRCallBackProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern void DisposeSRCallBackUPP(SRCallBackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern void InvokeSRCallBackUPP(SRCallBackStruct *param, SRCallBackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));

#pragma pack(push, 2)
struct SRCallBackParam {
    SRCallBackUPP callBack;
    SRefCon refCon;
};
#pragma pack(pop)
typedef struct SRCallBackParam SRCallBackParam;

enum {
    kSRDefaultRecognitionSystemID = 0
};

enum {
    kSRFeedbackAndListeningModes = 'fbwn',
    kSRRejectedWord = 'rejq',
    kSRCleanupOnClientExit = 'clup'
};

enum {
    kSRNoFeedbackNoListenModes = 0,
    kSRHasFeedbackHasListenModes = 1,
    kSRNoFeedbackHasListenModes = 2
};

enum {
    kSRDefaultSpeechSource = 0,
    kSRLiveDesktopSpeechSource = 'dklv',
    kSRCanned22kHzSpeechSource = 'ca22'
};

enum {
    kSRNotifyRecognitionBeginning = 1L << 0,
    kSRNotifyRecognitionDone = 1L << 1
};

enum {
    kAESpeechSuite = 'sprc'
};

enum {
    kAESpeechDone = 'srsd',
    kAESpeechDetected = 'srbd'
};

enum {
    keySRRecognizer = 'krec',
    keySRSpeechResult = 'kspr',
    keySRSpeechStatus = 'ksst'
};

enum {
    typeSRRecognizer = 'trec',
    typeSRSpeechResult = 'tspr'
};

enum {
    kSRNotificationParam = 'noti',
    kSRCallBackParam = 'call',
    kSRSearchStatusParam = 'stat',
    kSRAutoFinishingParam = 'afin',
    kSRForegroundOnly = 'fgon',
    kSRBlockBackground = 'blbg',
    kSRBlockModally = 'blmd',
    kSRWantsResultTextDrawn = 'txfb',
    kSRWantsAutoFBGestures = 'dfbr',
    kSRSoundInVolume = 'volu',
    kSRReadAudioFSSpec = 'aurd',
    kSRReadAudioURL = 'aurl',
    kSRCancelOnSoundOut = 'caso',
    kSRSpeedVsAccuracyParam = 'sped'
};

enum {
    kSRUseToggleListen = 0,
    kSRUsePushToTalk = 1
};

enum {
    kSRListenKeyMode = 'lkmd',
    kSRListenKeyCombo = 'lkey',
    kSRListenKeyName = 'lnam',
    kSRKeyWord = 'kwrd',
    kSRKeyExpected = 'kexp'
};

enum {
    kSRIdleRecognizer = 1L << 0,
    kSRSearchInProgress = 1L << 1,
    kSRSearchWaitForAllClients = 1L << 2,
    kSRMustCancelSearch = 1L << 3,
    kSRPendingSearch = 1L << 4
};

enum {
    kSRTEXTFormat = 'TEXT',
    kSRPhraseFormat = 'lmph',
    kSRPathFormat = 'lmpt',
    kSRLanguageModelFormat = 'lmfm'
};

enum {
    kSRSpelling = 'spel',
    kSRLMObjType = 'lmtp',
    kSRRefCon = 'refc',
    kSROptional = 'optl',
    kSREnabled = 'enbl',
    kSRRepeatable = 'rptb',
    kSRRejectable = 'rjbl',
    kSRRejectionLevel = 'rjct'
};

enum {
    kSRLanguageModelType = 'lmob',
    kSRPathType = 'path',
    kSRPhraseType = 'phra',
    kSRWordType = 'word'
};

enum {
    kSRDefaultRejectionLevel = 50
};
extern OSErr SROpenRecognitionSystem(SRRecognitionSystem *system, OSType systemID) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRCloseRecognitionSystem(SRRecognitionSystem system) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRSetProperty(SRSpeechObject srObject, OSType selector, const void *property, Size propertyLen) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRGetProperty(SRSpeechObject srObject, OSType selector, void *property, Size *propertyLen) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRReleaseObject(SRSpeechObject srObject) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRGetReference(SRSpeechObject srObject, SRSpeechObject *newObjectRef) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewRecognizer(SRRecognitionSystem system, SRRecognizer *recognizer, OSType sourceID) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRStartListening(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRStopListening(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRSetLanguageModel(SRRecognizer recognizer, SRLanguageModel languageModel) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRGetLanguageModel(SRRecognizer recognizer, SRLanguageModel *languageModel) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRContinueRecognition(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRCancelRecognition(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRIdle(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewLanguageModel(SRRecognitionSystem system, SRLanguageModel *model, const void *name, SInt32 nameLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewPath(SRRecognitionSystem system, SRPath *path) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewPhrase(SRRecognitionSystem system, SRPhrase *phrase, const void *text, SInt32 textLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewWord(SRRecognitionSystem system, SRWord *word, const void *text, SInt32 textLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRPutLanguageObjectIntoHandle(SRLanguageObject languageObject, Handle lobjHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRPutLanguageObjectIntoDataFile(SRLanguageObject languageObject, short fRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewLanguageObjectFromHandle(SRRecognitionSystem system, SRLanguageObject *languageObject, Handle lObjHandle) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRNewLanguageObjectFromDataFile(SRRecognitionSystem system, SRLanguageObject *languageObject, short fRefNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SREmptyLanguageObject(SRLanguageObject languageObject) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRChangeLanguageObject(SRLanguageObject languageObject, const void *text, SInt32 textLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRAddLanguageObject(SRLanguageObject base, SRLanguageObject addon) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRAddText(SRLanguageObject base, const void *text, SInt32 textLength, SRefCon refCon) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRRemoveLanguageObject(SRLanguageObject base, SRLanguageObject toRemove) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRCountItems(SRSpeechObject container, long *count) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRGetIndexedItem(SRSpeechObject container, SRSpeechObject *item, long index) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRSetIndexedItem(SRSpeechObject container, SRSpeechObject item, long index) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRRemoveIndexedItem(SRSpeechObject container, long index) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRDrawText(SRRecognizer recognizer, const void *dispText, SInt32 dispLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRDrawRecognizedText(SRRecognizer recognizer, const void *dispText, SInt32 dispLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRSpeakText(SRRecognizer recognizer, const void *speakText, SInt32 speakLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRSpeakAndDrawText(SRRecognizer recognizer, const void *text, SInt32 textLength) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRStopSpeech(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern Boolean SRSpeechBusy(SRRecognizer recognizer) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRProcessBegin(SRRecognizer recognizer, Boolean failed) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));
extern OSErr SRProcessEnd(SRRecognizer recognizer, Boolean failed) API_DEPRECATED("No longer supported.", macos(10.0, 10.13));

#ifdef __cplusplus
}
#endif
