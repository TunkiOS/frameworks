#pragma once
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <CoreFoundation/CFAvailability.h>
#include <ApplicationServices/ApplicationServices.h>
#include <Security/Authorization.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDVDErrorUnknown = -70001,
    kDVDErrorInitializingLib = -70002,
    kDVDErrorUninitializedLib = -70003,
    kDVDErrorNotAllowedDuringPlayback = -70004,
    kDVDErrorUnassignedGrafPort = -70005,
    kDVDErrorAlreadyPlaying = -70006,
    kDVDErrorNoFatalErrCallBack = -70007,
    kDVDErrorIsAlreadySleeping = -70008,
    kDVDErrorDontNeedWakeup = -70009,
    kDVDErrorTimeOutOfRange = -70010,
    kDVDErrorUserActionNoOp = -70011,
    kDVDErrorMissingDrive = -70012,
    kDVDErrorNotSupportedConfiguration = -70013,
    kDVDErrorNotSupportedFunction = -70014,
    kDVDErrorNoValidMedia = -70015,
    kDVDErrorWrongParam = -70016,
    kDVDErrorMissingGraphicsDevice = -70017,
    kDVDErrorGraphicsDevice = -70018,
    kDVDErrorPlaybackOpen = -70019,
    kDVDErrorInvalidRegionCode = -70020,
    kDVDErrorRgnMgrInstall = -70021,
    kDVDErrorMismatchedRegionCode = -70022,
    kDVDErrorNoMoreRegionSets = -70023,
    kDVDErrordRegionCodeUninitialized = -70024,
    kDVDErrorAuthentification = -70025,
    kDVDErrorOutOfVideoMemory = -70026,
    kDVDErrorNoAudioOutputDevice = -70027,
    kDVDErrorSystem = -70028,
    kDVDErrorNavigation = -70029,
    kDVDErrorInvalidBookmarkVersion = -70030,
    kDVDErrorInvalidBookmarkSize = -70031,
    kDVDErrorInvalidBookmarkForMedia = -70032,
    kDVDErrorNoValidBookmarkForLastPlay = -70033,
    kDVDErrorDisplayAuthentification = -70034
};
typedef OSStatus DVDErrorCode;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDState : OSStatus;
typedef enum DVDState DVDState;

enum DVDState : OSStatus {
    kDVDStateUnknown,
    kDVDStatePlaying,
    kDVDStatePlayingStill,
    kDVDStatePaused,
    kDVDStateStopped,
    kDVDStateScanning,
    kDVDStateIdle,
    kDVDStatePlayingSlow
};
#else
typedef OSStatus DVDState;

enum {
    kDVDStateUnknown,
    kDVDStatePlaying,
    kDVDStatePlayingStill,
    kDVDStatePaused,
    kDVDStateStopped,
    kDVDStateScanning,
    kDVDStateIdle,
    kDVDStatePlayingSlow
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDMenu : UInt32;
typedef enum DVDMenu DVDMenu;

enum DVDMenu : UInt32 {
    kDVDMenuTitle,
    kDVDMenuRoot,
    kDVDMenuSubPicture,
    kDVDMenuAudio,
    kDVDMenuAngle,
    kDVDMenuPTT,
    kDVDMenuNone
};
#else
typedef UInt32 DVDMenu;

enum {
    kDVDMenuTitle,
    kDVDMenuRoot,
    kDVDMenuSubPicture,
    kDVDMenuAudio,
    kDVDMenuAngle,
    kDVDMenuPTT,
    kDVDMenuNone
};
#endif

enum {
    kDVDButtonIndexNone = -1
};
typedef SInt32 DVDButtonIndex;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDUserNavigation : UInt32;
typedef enum DVDUserNavigation DVDUserNavigation;

enum DVDUserNavigation : UInt32 {
    kDVDUserNavigationMoveUp = 1,
    kDVDUserNavigationMoveDown,
    kDVDUserNavigationMoveLeft,
    kDVDUserNavigationMoveRight,
    kDVDUserNavigationEnter
};
#else
typedef UInt32 DVDUserNavigation;

enum {
    kDVDUserNavigationMoveUp = 1,
    kDVDUserNavigationMoveDown,
    kDVDUserNavigationMoveLeft,
    kDVDUserNavigationMoveRight,
    kDVDUserNavigationEnter
};
#endif
typedef UInt32 DVDTimePosition;

enum {
    kDVDTimeCodeUninitialized,
    kDVDTimeCodeElapsedSeconds,
    kDVDTimeCodeRemainingSeconds,
    kDVDTimeCodeTitleDurationSeconds,
    kDVDTimeCodeChapterElapsedSeconds,
    kDVDTimeCodeChapterRemainingSeconds,
    kDVDTimeCodeChapterDurationSeconds
};
typedef SInt16 DVDTimeCode;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDScanDirection : SInt8;
typedef enum DVDScanDirection DVDScanDirection;

enum DVDScanDirection : SInt8 {
    kDVDScanDirectionForward,
    kDVDScanDirectionBackward
};
#else
typedef SInt8 DVDScanDirection;

enum {
    kDVDScanDirectionForward,
    kDVDScanDirectionBackward
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDScanRate : SInt16;
typedef enum DVDScanRate DVDScanRate;

enum DVDScanRate : SInt16 {
    kDVDScanRateOneEigth = -8,
    kDVDScanRateOneFourth = -4,
    kDVDScanRateOneHalf = -2,
    kDVDScanRate1x = 1,
    kDVDScanRate2x = 2,
    kDVDScanRate4x = 4,
    kDVDScanRate8x = 8,
    kDVDScanRate16x = 16,
    kDVDScanRate32x = 32
};
#else
typedef SInt16 DVDScanRate;

enum {
    kDVDScanRateOneEigth = -8,
    kDVDScanRateOneFourth = -4,
    kDVDScanRateOneHalf = -2,
    kDVDScanRate1x = 1,
    kDVDScanRate2x = 2,
    kDVDScanRate4x = 4,
    kDVDScanRate8x = 8,
    kDVDScanRate16x = 16,
    kDVDScanRate32x = 32
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDAspectRatio : SInt16;
typedef enum DVDAspectRatio DVDAspectRatio;

enum DVDAspectRatio : SInt16 {
    kDVDAspectRatioUninitialized,
    kDVDAspectRatio4x3,
    kDVDAspectRatio4x3PanAndScan,
    kDVDAspectRatio16x9,
    kDVDAspectRatioLetterBox
};
#else
typedef SInt16 DVDAspectRatio;

enum {
    kDVDAspectRatioUninitialized,
    kDVDAspectRatio4x3,
    kDVDAspectRatio4x3PanAndScan,
    kDVDAspectRatio16x9,
    kDVDAspectRatioLetterBox
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDFormat : SInt16;
typedef enum DVDFormat DVDFormat;

enum DVDFormat : SInt16 {
    kDVDFormatUninitialized,
    kDVDFormatNTSC,
    kDVDFormatPAL,
    kDVDFormatNTSC_HDTV,
    kDVDFormatPAL_HDTV
};
#else
typedef SInt16 DVDFormat;

enum {
    kDVDFormatUninitialized,
    kDVDFormatNTSC,
    kDVDFormatPAL,
    kDVDFormatNTSC_HDTV,
    kDVDFormatPAL_HDTV
};
#endif

enum {
    kDVDAudioModeUninitialized = 0,
    kDVDAudioModeProLogic = 1 << 0,
    kDVDAudioModeSPDIF = 1 << 1
};
typedef SInt32 DVDAudioMode;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDAudioFormat : SInt16;
typedef enum DVDAudioFormat DVDAudioFormat;

enum DVDAudioFormat : SInt16 {
    kDVDAudioUnknownFormat,
    kDVDAudioAC3Format,
    kDVDAudioMPEG1Format,
    kDVDAudioMPEG2Format,
    kDVDAudioPCMFormat,
    kDVDAudioDTSFormat,
    kDVDAudioSDDSFormat,
    kDVDAudioMLPFormat,
    kDVDAudioDDPlusFormat,
    kDVDAudioDTSHDFormat
};
#else
typedef SInt16 DVDAudioFormat;

enum {
    kDVDAudioUnknownFormat,
    kDVDAudioAC3Format,
    kDVDAudioMPEG1Format,
    kDVDAudioMPEG2Format,
    kDVDAudioPCMFormat,
    kDVDAudioDTSFormat,
    kDVDAudioSDDSFormat,
    kDVDAudioMLPFormat,
    kDVDAudioDDPlusFormat,
    kDVDAudioDTSHDFormat
};
#endif

enum {
    kDVDLanguageCodeUninitialized = (0x3f3f2020),
    kDVDLanguageNoPreference = ('**  '),
    kDVDLanguageCodeNone = ('00  '),
    kDVDLanguageCodeAfar = ('aa  '),
    kDVDLanguageCodeAbkhazian = ('ab  '),
    kDVDLanguageCodeAfrikaans = ('af  '),
    kDVDLanguageCodeAmharic = ('am  '),
    kDVDLanguageCodeArabic = ('ar  '),
    kDVDLanguageCodeAssamese = ('as  '),
    kDVDLanguageCodeAymara = ('ay  '),
    kDVDLanguageCodeAzerbaijani = ('az  '),
    kDVDLanguageCodeBashkir = ('ba  '),
    kDVDLanguageCodeByelorussian = ('be  '),
    kDVDLanguageCodeBulgarian = ('bg  '),
    kDVDLanguageCodeBihari = ('bh  '),
    kDVDLanguageCodeBislama = ('bi  '),
    kDVDLanguageCodeBengali = ('bn  '),
    kDVDLanguageCodeTibetan = ('bo  '),
    kDVDLanguageCodeBreton = ('br  '),
    kDVDLanguageCodeCatalan = ('ca  '),
    kDVDLanguageCodeCorsican = ('co  '),
    kDVDLanguageCodeCzech = ('cs  '),
    kDVDLanguageCodeWelsh = ('cy  '),
    kDVDLanguageCodeDanish = ('da  '),
    kDVDLanguageCodeGerman = ('de  '),
    kDVDLanguageCodeBhutani = ('dz  '),
    kDVDLanguageCodeGreek = ('el  '),
    kDVDLanguageCodeEnglish = ('en  '),
    kDVDLanguageCodeEsperanto = ('eo  '),
    kDVDLanguageCodeSpanish = ('es  '),
    kDVDLanguageCodeEstonian = ('et  '),
    kDVDLanguageCodeBasque = ('eu  '),
    kDVDLanguageCodePersian = ('fa  '),
    kDVDLanguageCodeFinnish = ('fi  '),
    kDVDLanguageCodeFiji = ('fj  '),
    kDVDLanguageCodeFaeroese = ('fo  '),
    kDVDLanguageCodeFrench = ('fr  '),
    kDVDLanguageCodeFrisian = ('fy  '),
    kDVDLanguageCodeIrish = ('ga  '),
    kDVDLanguageCodeScotsGaelic = ('gd  '),
    kDVDLanguageCodeGalician = ('gl  '),
    kDVDLanguageCodeGuarani = ('gn  '),
    kDVDLanguageCodeGujarati = ('gu  '),
    kDVDLanguageCodeHausa = ('ha  '),
    kDVDLanguageCodeHindi = ('hi  '),
    kDVDLanguageCodeCroatian = ('hr  '),
    kDVDLanguageCodeHungarian = ('hu  '),
    kDVDLanguageCodeArmenian = ('hy  '),
    kDVDLanguageCodeInterlingua = ('ia  '),
    kDVDLanguageCodeInterlingue = ('ie  '),
    kDVDLanguageCodeInupiak = ('ik  '),
    kDVDLanguageCodeIndonesian = ('in  '),
    kDVDLanguageCodeIcelandic = ('is  '),
    kDVDLanguageCodeItalian = ('it  '),
    kDVDLanguageCodeHebrew = ('iw  '),
    kDVDLanguageCodeJapanese = ('ja  '),
    kDVDLanguageCodeYiddish = ('ji  '),
    kDVDLanguageCodeJavanese = ('jw  '),
    kDVDLanguageCodeGeorgian = ('ka  '),
    kDVDLanguageCodeKazakh = ('kk  '),
    kDVDLanguageCodeGreenlandic = ('kl  '),
    kDVDLanguageCodeCambodian = ('km  '),
    kDVDLanguageCodeKannada = ('kn  '),
    kDVDLanguageCodeKorean = ('ko  '),
    kDVDLanguageCodeKashmiri = ('ks  '),
    kDVDLanguageCodeKurdish = ('ku  '),
    kDVDLanguageCodeKirghiz = ('ky  '),
    kDVDLanguageCodeLatin = ('la  '),
    kDVDLanguageCodeLingala = ('ln  '),
    kDVDLanguageCodeLaothian = ('lo  '),
    kDVDLanguageCodeLithuanian = ('lt  '),
    kDVDLanguageCodeLatvian = ('lv  '),
    kDVDLanguageCodeMalagasy = ('mg  '),
    kDVDLanguageCodeMaori = ('mi  '),
    kDVDLanguageCodeMacedonian = ('mk  '),
    kDVDLanguageCodeMalayalam = ('ml  '),
    kDVDLanguageCodeMongolian = ('mn  '),
    kDVDLanguageCodeMoldavian = ('mo  '),
    kDVDLanguageCodeMarathi = ('mr  '),
    kDVDLanguageCodeMalay = ('ms  '),
    kDVDLanguageCodeMaltese = ('mt  '),
    kDVDLanguageCodeBurmese = ('my  '),
    kDVDLanguageCodeNauru = ('na  '),
    kDVDLanguageCodeNepali = ('ne  '),
    kDVDLanguageCodeDutch = ('nl  '),
    kDVDLanguageCodeNorwegian = ('no  '),
    kDVDLanguageCodeOccitan = ('oc  '),
    kDVDLanguageCodeOromo = ('om  '),
    kDVDLanguageCodeOriya = ('or  '),
    kDVDLanguageCodePunjabi = ('pa  '),
    kDVDLanguageCodePolish = ('pl  '),
    kDVDLanguageCodePashto = ('ps  '),
    kDVDLanguageCodePortugese = ('pt  '),
    kDVDLanguageCodeQuechua = ('qu  '),
    kDVDLanguageCodeRhaetoRomance = ('rm  '),
    kDVDLanguageCodeKirundi = ('rn  '),
    kDVDLanguageCodeRomanian = ('ro  '),
    kDVDLanguageCodeRussian = ('ru  '),
    kDVDLanguageCodeKinyarwanda = ('rw  '),
    kDVDLanguageCodeSanskrit = ('sa  '),
    kDVDLanguageCodeSindhi = ('sd  '),
    kDVDLanguageCodeSangro = ('sg  '),
    kDVDLanguageCodeSerboCroatian = ('sh  '),
    kDVDLanguageCodeSinghalese = ('si  '),
    kDVDLanguageCodeSlovak = ('sk  '),
    kDVDLanguageCodeSlovenian = ('sl  '),
    kDVDLanguageCodeSamoan = ('sm  '),
    kDVDLanguageCodeShona = ('sn  '),
    kDVDLanguageCodeSomali = ('so  '),
    kDVDLanguageCodeAlbanian = ('sq  '),
    kDVDLanguageCodeSerbian = ('sr  '),
    kDVDLanguageCodeSiswati = ('ss  '),
    kDVDLanguageCodeSesotho = ('st  '),
    kDVDLanguageCodeSudanese = ('su  '),
    kDVDLanguageCodeSwedish = ('sv  '),
    kDVDLanguageCodeSwahili = ('sw  '),
    kDVDLanguageCodeTamil = ('ta  '),
    kDVDLanguageCodeTelugu = ('te  '),
    kDVDLanguageCodeTajik = ('tg  '),
    kDVDLanguageCodeThai = ('th  '),
    kDVDLanguageCodeTigrinya = ('ti  '),
    kDVDLanguageCodeTurkmen = ('tk  '),
    kDVDLanguageCodeTagalog = ('tl  '),
    kDVDLanguageCodeSetswana = ('tn  '),
    kDVDLanguageCodeTonga = ('to  '),
    kDVDLanguageCodeTurkish = ('tr  '),
    kDVDLanguageCodeTsonga = ('ts  '),
    kDVDLanguageCodeTatar = ('tt  '),
    kDVDLanguageCodeTwi = ('tw  '),
    kDVDLanguageCodeUkranian = ('uk  '),
    kDVDLanguageCodeUrdu = ('ur  '),
    kDVDLanguageCodeUzbek = ('uz  '),
    kDVDLanguageCodeVietnamese = ('vi  '),
    kDVDLanguageCodeVolapuk = ('vo  '),
    kDVDLanguageCodeWolof = ('wo  '),
    kDVDLanguageCodeXhosa = ('xh  '),
    kDVDLanguageCodeYoruba = ('yo  '),
    kDVDLanguageCodeChinese = ('zh  '),
    kDVDLanguageCodeZulu = ('zu  ')
};
typedef OSType DVDLanguageCode;

enum {
    kDVDAudioExtensionCodeNotSpecified = 0,
    kDVDAudioExtensionCodeNormalCaptions = 1,
    kDVDAudioExtensionCodeNVisualImpaired = 2,
    kDVDAudioExtensionCodeDirectorsComment1 = 3,
    kDVDAudioExtensionCodeDirectorsComment2 = 4
};
typedef OSType DVDAudioExtensionCode;

enum {
    kDVDSubpictureExtensionCodeNotSpecified = 0,
    kDVDSubpictureExtensionCodeCaptionNormalSize = 1,
    kDVDSubpictureExtensionCodeCaptionBiggerSize = 2,
    kDVDSubpictureExtensionCodeCaption4Children = 3,
    kDVDSubpictureExtensionCodeClosedCaptionNormalSize = 5,
    kDVDSubpictureExtensionCodeClosedCaptionBiggerSize = 6,
    kDVDSubpictureExtensionCodeClosedCaption4Children = 7,
    kDVDSubpictureExtensionCodeForcedCaption = 9,
    kDVDSubpictureExtensionDirectorsCommentNormalSize = 13,
    kDVDSubpictureExtensionDirectorsCommentBiggerSize = 14,
    kDVDSubpictureExtensionDirectorsComment4Children = 15
};
typedef OSType DVDSubpictureExtensionCode;
typedef UInt8 DVDDiscID[8];

enum {
    kDVDRegionCodeUninitialized = 255,
    kDVDRegionCode1 = 254,
    kDVDRegionCode2 = 253,
    kDVDRegionCode3 = 251,
    kDVDRegionCode4 = 247,
    kDVDRegionCode5 = 239,
    kDVDRegionCode6 = 223,
    kDVDRegionCode7 = 191,
    kDVDRegionCode8 = 127
};
typedef UInt32 DVDRegionCode;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDDomainCode : UInt32;
typedef enum DVDDomainCode DVDDomainCode;

enum DVDDomainCode : UInt32 {
    kDVDFPDomain = 0,
    kDVDVMGMDomain = 1,
    kDVDVTSMDomain = 2,
    kDVDTTDomain = 3,
    kDVDSTOPDomain = 4,
    kDVDAMGMDomain = 5,
    kDVDTTGRDomain = 6
};
#else
typedef UInt32 DVDDomainCode;

enum {
    kDVDFPDomain = 0,
    kDVDVMGMDomain = 1,
    kDVDVTSMDomain = 2,
    kDVDTTDomain = 3,
    kDVDSTOPDomain = 4,
    kDVDAMGMDomain = 5,
    kDVDTTGRDomain = 6
};
#endif

enum {
    kDVDUOPTimePlaySearch = 1,
    kDVDUOPPTTPlaySearch = 2,
    kDVDUOPTitlePlay = 4,
    kDVDUOPStop = 8,
    kDVDUOPGoUp = 16,
    kDVDUOPTimePTTSearch = 32,
    kDVDUOPPrevTopPGSearch = 64,
    kDVDUOPNextPGSearch = 128,
    kDVDUOPForwardScan = 256,
    kDVDUOPBackwardScan = 512,
    kDVDUOPMenuCallTitle = 1024,
    kDVDUOPMenuCallRoot = 2048,
    kDVDUOPMenuCallSubPicture = 4096,
    kDVDUOPMenuCallAudio = 8192,
    kDVDUOPMenuCallAngle = 16384,
    kDVDUOPMenuCallPTT = 32768,
    kDVDUOPResume = 65536,
    kDVDUOPButton = 131072,
    kDVDUOPStillOff = 262144,
    kDVDUOPPauseOn = 524288,
    kDVDUOPAudioStreamChange = 1048576,
    kDVDUOPSubPictureStreamChange = 2097152,
    kDVDUOPAngleChange = 4194304,
    kDVDUOPKaraokeModeChange = 8388608,
    kDVDUOPVideoModeChange = 16777216,
    kDVDUOPScanOff = 33554432,
    kDVDUOPPauseOff = 67108864
};
typedef UInt32 DVDUOPCode;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) DVDEventCode : UInt32;
typedef enum DVDEventCode DVDEventCode;

enum DVDEventCode : UInt32 {
    kDVDEventTitle = 1,
    kDVDEventPTT = 2,
    kDVDEventValidUOP = 3,
    kDVDEventAngle = 4,
    kDVDEventAudioStream = 5,
    kDVDEventSubpictureStream = 6,
    kDVDEventDisplayMode = 7,
    kDVDEventDomain = 8,
    kDVDEventBitrate = 9,
    kDVDEventStill = 10,
    kDVDEventPlayback = 11,
    kDVDEventVideoStandard = 12,
    kDVDEventStreams = 13,
    kDVDEventScanSpeed = 14,
    kDVDEventMenuCalled = 15,
    kDVDEventParental = 16,
    kDVDEventPGC = 17,
    kDVDEventGPRM = 18,
    kDVDEventRegionMismatch = 19,
    kDVDEventTitleTime = 20,
    kDVDEventSubpictureStreamNumbers = 21,
    kDVDEventAudioStreamNumbers = 22,
    kDVDEventAngleNumbers = 23,
    kDVDEventError = 24,
    kDVDEventCCInfo = 25,
    kDVDEventChapterTime = 26
};
#else
typedef UInt32 DVDEventCode;

enum {
    kDVDEventTitle = 1,
    kDVDEventPTT = 2,
    kDVDEventValidUOP = 3,
    kDVDEventAngle = 4,
    kDVDEventAudioStream = 5,
    kDVDEventSubpictureStream = 6,
    kDVDEventDisplayMode = 7,
    kDVDEventDomain = 8,
    kDVDEventBitrate = 9,
    kDVDEventStill = 10,
    kDVDEventPlayback = 11,
    kDVDEventVideoStandard = 12,
    kDVDEventStreams = 13,
    kDVDEventScanSpeed = 14,
    kDVDEventMenuCalled = 15,
    kDVDEventParental = 16,
    kDVDEventPGC = 17,
    kDVDEventGPRM = 18,
    kDVDEventRegionMismatch = 19,
    kDVDEventTitleTime = 20,
    kDVDEventSubpictureStreamNumbers = 21,
    kDVDEventAudioStreamNumbers = 22,
    kDVDEventAngleNumbers = 23,
    kDVDEventError = 24,
    kDVDEventCCInfo = 25,
    kDVDEventChapterTime = 26
};
#endif
typedef unsigned long DVDEventValue;
typedef void *DVDEventCallBackRef;
typedef void (*DVDFatalErrCallBackFunctionPtr)(DVDErrorCode, void * _Nonnull);
typedef void (*DVDEventCallBackFunctionPtr)(DVDEventCode, DVDEventValue, DVDEventValue, void * _Nonnull);
extern OSStatus DVDInitialize() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDispose() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsValidMediaRef(FSRef * _Nonnull inRef, Boolean * _Nonnull outIsValid) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsValidMediaURL(CFURLRef _Nonnull inRef, Boolean * _Nonnull outIsValid) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDHasMedia(Boolean * _Nonnull outHasMedia) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDOpenMediaFile(FSRef * _Nonnull inFile) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDOpenMediaFileWithURL(CFURLRef _Nonnull inFile) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDCloseMediaFile() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDOpenMediaVolume(FSRef * _Nonnull inVolume) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDOpenMediaVolumeWithURL(CFURLRef _Nonnull inVolume) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDCloseMediaVolume() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsSupportedDisplay(CGDirectDisplayID inDisplay, Boolean * _Nonnull outSupported) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSwitchToDisplay(CGDirectDisplayID newDisplay, Boolean * _Nonnull outSupported) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetVideoDisplay(CGDirectDisplayID inDisplay) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetVideoDisplay(CGDirectDisplayID * _Nonnull outDisplay) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetVideoWindowID(UInt32 inVidWindowID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetVideoWindowID(UInt32 * _Nonnull outVidWindowID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNativeVideoSize(UInt16 * _Nonnull outWidth, UInt16 * _Nonnull outHeight) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAspectRatio(DVDAspectRatio * _Nonnull outRatio) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetAspectRatio(DVDAspectRatio inRatio) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetFormatStandard(DVDFormat * _Nonnull outFormat) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetVideoWindowRef(WindowRef _Nullable inWindowRef) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetVideoWindowRef(WindowRef _Nonnull * _Nonnull outWindowRef) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetVideoCGBounds(CGRect * _Nonnull inRect) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetVideoCGBounds(CGRect * _Nonnull outRect) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioStreamFormat(DVDAudioFormat * _Nullable outFormat, UInt32 * _Nullable outBitsPerSample, UInt32 * _Nullable outSamplesPerSecond, UInt32 * _Nullable outChannels) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioStreamFormatByStream(UInt32 inStreamNum, DVDAudioFormat * _Nullable outFormat, UInt32 * _Nullable outBitsPerSample, UInt32 * _Nullable outSamplesPerSecond, UInt32 * _Nullable outChannels) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioOutputModeCapabilities(DVDAudioMode * _Nonnull outModes) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetAudioOutputMode(DVDAudioMode inMode) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioOutputMode(DVDAudioMode * _Nonnull outMode) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSPDIFDataOutDeviceCount(UInt32 * _Nonnull outCount) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSPDIFDataOutDeviceCFName(UInt32 inIndex, CFStringRef _Nonnull * _Nonnull outName) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetSPDIFDataOutDevice(UInt32 inIndex) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSPDIFDataOutDevice(UInt32 * _Nonnull outIndex) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetTime(DVDTimeCode inTimeCode, DVDTimePosition inTime, UInt16 inFrames) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetTime(DVDTimeCode inTimeCode, DVDTimePosition * _Nonnull outTime, UInt16 * _Nonnull outFrames) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetState(DVDState * _Nonnull outState) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIdle() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDUpdateVideo() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsPlaying(Boolean * _Nonnull outIsPlaying) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsPaused(Boolean * _Nonnull outIsPaused) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDPlay() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDPause() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDResume() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDStop() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDScan(DVDScanRate inRate, DVDScanDirection inDirection) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetScanRate(DVDScanRate * _Nullable outRate, DVDScanDirection * _Nullable outDirection) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDStepFrame(DVDScanDirection inDirection) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsMuted(Boolean * _Nonnull outIsMuted) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDMute(Boolean inMute) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetAudioVolume(UInt16 inVolume) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioVolume(UInt16 * _Nonnull outVolume) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioVolumeInfo(UInt16 * _Nullable outMinVolume, UInt16 * _Nullable outCurVolume, UInt16 * _Nullable outMaxVolume) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDHasMenu(DVDMenu inMenu, Boolean * _Nonnull outHasMenu) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsOnMenu(Boolean * _Nullable outOnMenu, DVDMenu * _Nullable outMenu) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGoToMenu(DVDMenu inMenu) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDReturnToTitle() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGoBackOneLevel() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDoUserNavigation(DVDUserNavigation inNavigation) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDoButtonActivate(SInt32 inIndex) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetButtoninfo(UInt32 * _Nullable numberOfButtons, UInt32 * _Nullable selectedButton, UInt32 * _Nullable forcedActivateButton, UInt32 * _Nullable userButtonOffset, UInt32 * _Nullable numberOfUserButtons) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetButtonPosition(UInt32 index, CGRect * _Nonnull outRect, UInt32 * _Nonnull autoAction) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDoMenuCGClick(CGPoint * _Nonnull inPt, SInt32 * _Nonnull outIndex) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDoMenuCGMouseOver(CGPoint * _Nonnull inPt, SInt32 * _Nonnull outIndex) API_OBSOLETED("No longer supported.", macos(10.5, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetMediaUniqueID(DVDDiscID outDiscID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetMediaVolumeName(char * _Nonnull * _Nonnull outDiscVolumeName) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetMediaVolumeCFName(CFStringRef _Nonnull * _Nonnull outDiscVolumeCFName) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetTitle(UInt16 inTitleNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetTitle(UInt16 * _Nonnull outTitleNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNumTitles(UInt16 * _Nonnull outNumTitles) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDHasPreviousChapter(Boolean * _Nonnull outHasChapter) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDHasNextChapter(Boolean * _Nonnull outHasChapter) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetChapter(UInt16 inChapterNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetChapter(UInt16 * _Nonnull outChapterNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNumChapters(UInt16 inTitleNum, UInt16 * _Nonnull outNumChapters) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDPreviousChapter() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDNextChapter() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetAngle(UInt16 inAngleNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAngle(UInt16 * _Nonnull outAngleNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNumAngles(UInt16 * _Nonnull outNumAngles) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDDisplaySubPicture(Boolean inDisplay) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDIsDisplayingSubPicture(Boolean * _Nonnull outDisplayingSubPicture) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetSubPictureStream(UInt16 inStreamNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSubPictureStream(UInt16 * _Nonnull outStreamNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNumSubPictureStreams(UInt16 * _Nonnull outNumStreams) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetAudioStream(UInt16 inStreamNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioStream(UInt16 * _Nonnull outStreamNum) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetNumAudioStreams(UInt16 * _Nonnull outNumStreams) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetDefaultSubPictureLanguageCode(DVDLanguageCode inCode, DVDSubpictureExtensionCode inExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSubPictureLanguageCode(DVDLanguageCode * _Nullable outCode, DVDSubpictureExtensionCode * _Nullable outExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetSubPictureLanguageCodeByStream(UInt16 inStreamNum, DVDLanguageCode * _Nullable outCode, DVDSubpictureExtensionCode * _Nullable outExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetDefaultAudioLanguageCode(DVDLanguageCode inCode, DVDAudioExtensionCode inExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioLanguageCode(DVDLanguageCode * _Nullable outCode, DVDAudioExtensionCode * _Nullable outExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetAudioLanguageCodeByStream(UInt16 inStreamNum, DVDLanguageCode * _Nullable outCode, DVDAudioExtensionCode * _Nullable outExtension) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetDefaultMenuLanguageCode(DVDLanguageCode inCode) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetMenuLanguageCode(DVDLanguageCode * _Nonnull outCode) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetBookmark(void * _Nullable outBookMarkData, UInt32 * _Nonnull ioBookMarkDataSize) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGotoBookmark(void * _Nonnull inBookMarkData, UInt32 inBookMarkDataSize) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetLastPlayBookmark(void * _Nullable outBookMarkData, UInt32 * _Nonnull ioBookMarkDataSize) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetLastPlayBookmark(void * _Nonnull inBookMarkData, UInt32 inBookMarkDataSize) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDClearLastPlayBookmark() API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetDiscRegionCode(DVDRegionCode * _Nonnull outCode) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetDriveRegionCode(DVDRegionCode * _Nullable outCode, SInt16 * _Nullable outNumberChangesLeft) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetDriveRegionCode(DVDRegionCode inCode, AuthorizationRef _Nonnull inAuthorization) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDEnableWebAccess(Boolean inEnable) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetGPRMValue(UInt32 index, UInt32 * _Nonnull value) API_OBSOLETED("No longer supported.", macos(10.4, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetFatalErrorCallBack(DVDFatalErrCallBackFunctionPtr _Nonnull inCallBackProc, void * _Nullable inRefCon) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDRegisterEventCallBack(DVDEventCallBackFunctionPtr _Nonnull inCallBackProc, DVDEventCode * _Nonnull inCode, UInt32 inCodeCount, void * _Nullable inRefCon, DVDEventCallBackRef _Nonnull * _Nonnull outCallBackID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDUnregisterEventCallBack(DVDEventCallBackRef _Nonnull inCallBackID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern Boolean DVDIsRegisteredEventCallBack(DVDEventCallBackRef _Nonnull inCallBackID) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSetTimeEventRate(UInt32 inMilliseconds) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDGetTimeEventRate(UInt32 * _Nonnull outMilliseconds) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDSleep(void) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus DVDWakeUp(void) API_OBSOLETED("No longer supported.", macos(10.3, 10.15, 27.0)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
