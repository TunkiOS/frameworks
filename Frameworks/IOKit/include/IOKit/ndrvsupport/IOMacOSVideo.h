#pragma once
#include <os/availability.h>

#define PRAGMA_STRUCT_ALIGN 1

#include <IOKit/ndrvsupport/IOMacOSTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    mBaseOffset = 1,
    mRowBytes = 2,
    mBounds = 3,
    mVersion = 4,
    mHRes = 5,
    mVRes = 6,
    mPixelType = 7,
    mPixelSize = 8,
    mCmpCount = 9,
    mCmpSize = 10,
    mPlaneBytes = 11,
    mVertRefRate = 14,
    mVidParams = 1,
    mTable = 2,
    mPageCnt = 3,
    mDevType = 4,
    oneBitMode = 128,
    twoBitMode = 129,
    fourBitMode = 130,
    eightBitMode = 131
};

enum {
    sixteenBitMode = 132,
    thirtyTwoBitMode = 133,
    firstVidMode = 128,
    secondVidMode = 129,
    thirdVidMode = 130,
    fourthVidMode = 131,
    fifthVidMode = 132,
    sixthVidMode = 133,
    spGammaDir = 64,
    spVidNamesDir = 65
};
typedef UInt32 AVIDType;
typedef AVIDType DisplayIDType;
typedef IODisplayModeID DisplayModeID;
typedef UInt16 DepthMode;
typedef UInt32 VideoDeviceType;
typedef UInt32 GammaTableID;

enum {
    kDeclROMtables = ('decl'),
    kDetailedTimingFormat = ('arba')
};

enum {
    kDDCBlockSize = 128
};

enum {
    kDDCBlockTypeEDID = 0
};

enum {
    kDDCForceReadBit = 0,
    kDDCForceReadMask = (1 << kDDCForceReadBit)
};

enum {
    timingInvalid = 0,
    timingInvalid_SM_T24 = 8,
    timingApple_FixedRateLCD = 42,
    timingApple_512x384_60hz = 130,
    timingApple_560x384_60hz = 135,
    timingApple_640x480_67hz = 140,
    timingApple_640x400_67hz = 145,
    timingVESA_640x480_60hz = 150,
    timingVESA_640x480_72hz = 152,
    timingVESA_640x480_75hz = 154,
    timingVESA_640x480_85hz = 158,
    timingGTF_640x480_120hz = 159,
    timingApple_640x870_75hz = 160,
    timingApple_640x818_75hz = 165,
    timingApple_832x624_75hz = 170,
    timingVESA_800x600_56hz = 180,
    timingVESA_800x600_60hz = 182,
    timingVESA_800x600_72hz = 184,
    timingVESA_800x600_75hz = 186,
    timingVESA_800x600_85hz = 188,
    timingVESA_1024x768_60hz = 190,
    timingVESA_1024x768_70hz = 200,
    timingVESA_1024x768_75hz = 204,
    timingVESA_1024x768_85hz = 208,
    timingApple_1024x768_75hz = 210,
    timingApple_1152x870_75hz = 220,
    timingAppleNTSC_ST = 230,
    timingAppleNTSC_FF = 232,
    timingAppleNTSC_STconv = 234,
    timingAppleNTSC_FFconv = 236,
    timingApplePAL_ST = 238,
    timingApplePAL_FF = 240,
    timingApplePAL_STconv = 242,
    timingApplePAL_FFconv = 244,
    timingVESA_1280x960_75hz = 250,
    timingVESA_1280x960_60hz = 252,
    timingVESA_1280x960_85hz = 254,
    timingVESA_1280x1024_60hz = 260,
    timingVESA_1280x1024_75hz = 262,
    timingVESA_1280x1024_85hz = 268,
    timingVESA_1600x1200_60hz = 280,
    timingVESA_1600x1200_65hz = 282,
    timingVESA_1600x1200_70hz = 284,
    timingVESA_1600x1200_75hz = 286,
    timingVESA_1600x1200_80hz = 288,
    timingVESA_1600x1200_85hz = 289,
    timingVESA_1792x1344_60hz = 296,
    timingVESA_1792x1344_75hz = 298,
    timingVESA_1856x1392_60hz = 300,
    timingVESA_1856x1392_75hz = 302,
    timingVESA_1920x1440_60hz = 304,
    timingVESA_1920x1440_75hz = 306,
    timingSMPTE240M_60hz = 400,
    timingFilmRate_48hz = 410,
    timingSony_1600x1024_76hz = 500,
    timingSony_1920x1080_60hz = 510,
    timingSony_1920x1080_72hz = 520,
    timingSony_1920x1200_76hz = 540,
    timingApple_0x0_0hz_Offline = 550
};

enum {
    timingApple12 = timingApple_512x384_60hz,
    timingApple12x = timingApple_560x384_60hz,
    timingApple13 = timingApple_640x480_67hz,
    timingApple13x = timingApple_640x400_67hz,
    timingAppleVGA = timingVESA_640x480_60hz,
    timingApple15 = timingApple_640x870_75hz,
    timingApple15x = timingApple_640x818_75hz,
    timingApple16 = timingApple_832x624_75hz,
    timingAppleSVGA = timingVESA_800x600_56hz,
    timingApple1Ka = timingVESA_1024x768_60hz,
    timingApple1Kb = timingVESA_1024x768_70hz,
    timingApple19 = timingApple_1024x768_75hz,
    timingApple21 = timingApple_1152x870_75hz,
    timingSony_1900x1200_74hz = 530,
    timingSony_1900x1200_76hz = timingSony_1920x1200_76hz
};

enum {
    kAllModesValid = 0,
    kAllModesSafe = 1,
    kReportsTagging = 2,
    kHasDirectConnection = 3,
    kIsMonoDev = 4,
    kUncertainConnection = 5,
    kTaggingInfoNonStandard = 6,
    kReportsDDCConnection = 7,
    kHasDDCConnection = 8,
    kConnectionInactive = 9,
    kDependentConnection = 10,
    kBuiltInConnection = 11,
    kOverrideConnection = 12,
    kFastCheckForDDC = 13,
    kReportsHotPlugging = 14,
    kStereoSyncConnection = 15
};

enum {
    kUnknownConnect = 1,
    kPanelConnect = 2,
    kPanelTFTConnect = 2,
    kFixedModeCRTConnect = 3,
    kMultiModeCRT1Connect = 4,
    kMultiModeCRT2Connect = 5,
    kMultiModeCRT3Connect = 6,
    kMultiModeCRT4Connect = 7,
    kModelessConnect = 8,
    kFullPageConnect = 9,
    kVGAConnect = 10,
    kNTSCConnect = 11,
    kPALConnect = 12,
    kHRConnect = 13,
    kPanelFSTNConnect = 14,
    kMonoTwoPageConnect = 15,
    kColorTwoPageConnect = 16,
    kColor16Connect = 17,
    kColor19Connect = 18,
    kGenericCRT = 19,
    kGenericLCD = 20,
    kDDCConnect = 21,
    kNoConnect = 22
};

enum {
    kModeValid = 0,
    kModeSafe = 1,
    kModeDefault = 2,
    kModeShowNow = 3,
    kModeNotResize = 4,
    kModeRequiresPan = 5,
    kModeInterlaced = 6,
    kModeShowNever = 7,
    kModeSimulscan = 8,
    kModeNotPreset = 9,
    kModeBuiltIn = 10,
    kModeStretched = 11,
    kModeNotGraphicsQuality = 12,
    kModeValidateAgainstDisplay = 13
};

enum {
    kDepthDependent = 0,
    kDepthDependentMask = (1 << kDepthDependent)
};

enum {
    kResolutionHasMultipleDepthSizes = 0
};

enum {
    kAVPowerOff = 0,
    kAVPowerStandby = 1,
    kAVPowerSuspend = 2,
    kAVPowerOn = 3,
    kHardwareSleep = 128,
    kHardwareWake = 129,
    kHardwareWakeFromSuspend = 130,
    kHardwareWakeToDoze = 131,
    kHardwareWakeToDozeFromSuspend = 132,
    kHardwarePark = 133,
    kHardwareDrive = 134
};

enum {
    kPowerStateReducedPowerMask = 768,
    kPowerStateFullPower = 0,
    kPowerStateReducedPower1 = 256,
    kPowerStateReducedPower2 = 512,
    kPowerStateReducedPower3 = 768
};

enum {
    kPowerStateNeedsRefresh = 0,
    kPowerStateSleepAwareBit = 1,
    kPowerStateSleepForbiddenBit = 2,
    kPowerStateSleepCanPowerOffBit = 3,
    kPowerStateSleepNoDPMSBit = 4,
    kPowerStateSleepWaketoDozeBit = 5,
    kPowerStateSleepWakeNeedsProbeBit = 6,
    kPowerStateNeedsRefreshMask = (1 << kPowerStateNeedsRefresh),
    kPowerStateSleepAwareMask = (1 << kPowerStateSleepAwareBit),
    kPowerStateSleepForbiddenMask = (1 << kPowerStateSleepForbiddenBit),
    kPowerStateSleepCanPowerOffMask = (1 << kPowerStateSleepCanPowerOffBit),
    kPowerStateSleepNoDPMSMask = (1 << kPowerStateSleepNoDPMSBit),
    kPowerStateSleepWaketoDozeMask = (1 << kPowerStateSleepWaketoDozeBit),
    kPowerStateSleepWakeNeedsProbeMask = (1 << kPowerStateSleepWakeNeedsProbeBit),
    kPowerStateSupportsReducedPower1Bit = 10,
    kPowerStateSupportsReducedPower2Bit = 11,
    kPowerStateSupportsReducedPower3Bit = 12,
    kPowerStateSupportsReducedPower1BitMask = (1 << 10),
    kPowerStateSupportsReducedPower2BitMask = (1 << 11),
    kPowerStateSupportsReducedPower3BitMask = (1 << 12)
};

enum {
    cscReset = 0,
    cscKillIO = 1,
    cscSetMode = 2,
    cscSetEntries = 3,
    cscSetGamma = 4,
    cscGrayPage = 5,
    cscGrayScreen = 5,
    cscSetGray = 6,
    cscSetInterrupt = 7,
    cscDirectSetEntries = 8,
    cscSetDefaultMode = 9,
    cscSwitchMode = 10,
    cscSetSync = 11,
    cscSavePreferredConfiguration = 16,
    cscSetHardwareCursor = 22,
    cscDrawHardwareCursor = 23,
    cscSetConvolution = 24,
    cscSetPowerState = 25,
    cscPrivateControlCall = 26,
    cscSetMultiConnect = 28,
    cscSetClutBehavior = 29,
    cscSetDetailedTiming = 31,
    cscDoCommunication = 33,
    cscProbeConnection = 34,
    cscSetScaler = 36,
    cscSetMirror = 37,
    cscSetFeatureConfiguration = 38,
    cscUnusedCall = 127
};

enum {
    cscGetMode = 2,
    cscGetEntries = 3,
    cscGetPageCnt = 4,
    cscGetPages = 4,
    cscGetPageBase = 5,
    cscGetBaseAddr = 5,
    cscGetGray = 6,
    cscGetInterrupt = 7,
    cscGetGamma = 8,
    cscGetDefaultMode = 9,
    cscGetCurMode = 10,
    cscGetSync = 11,
    cscGetConnection = 12,
    cscGetModeTiming = 13,
    cscGetModeBaseAddress = 14,
    cscGetScanProc = 15,
    cscGetPreferredConfiguration = 16,
    cscGetNextResolution = 17,
    cscGetVideoParameters = 18,
    cscGetGammaInfoList = 20,
    cscRetrieveGammaTable = 21,
    cscSupportsHardwareCursor = 22,
    cscGetHardwareCursorDrawState = 23,
    cscGetConvolution = 24,
    cscGetPowerState = 25,
    cscPrivateStatusCall = 26,
    cscGetDDCBlock = 27,
    cscGetMultiConnect = 28,
    cscGetClutBehavior = 29,
    cscGetTimingRanges = 30,
    cscGetDetailedTiming = 31,
    cscGetCommunicationInfo = 32,
    cscGetScalerInfo = 35,
    cscGetScaler = 36,
    cscGetMirror = 37,
    cscGetFeatureConfiguration = 38,
    cscGetFeatureList = 39
};

enum {
    kDisableHorizontalSyncBit = 0,
    kDisableVerticalSyncBit = 1,
    kDisableCompositeSyncBit = 2,
    kEnableSyncOnBlue = 3,
    kEnableSyncOnGreen = 4,
    kEnableSyncOnRed = 5,
    kNoSeparateSyncControlBit = 6,
    kTriStateSyncBit = 7,
    kHorizontalSyncMask = 1,
    kVerticalSyncMask = 2,
    kCompositeSyncMask = 4,
    kDPMSSyncMask = 7,
    kTriStateSyncMask = 128,
    kSyncOnBlueMask = 8,
    kSyncOnGreenMask = 16,
    kSyncOnRedMask = 32,
    kSyncOnMask = 56
};

enum {
    kDPMSSyncOn = 0,
    kDPMSSyncStandby = 1,
    kDPMSSyncSuspend = 2,
    kDPMSSyncOff = 7
};

enum {
    kConvolved = 0,
    kLiveVideoPassThru = 1,
    kConvolvedMask = 1,
    kLiveVideoPassThruMask = 2
};

struct VPBlock {
    UInt32 vpBaseOffset;
    UInt32 vpRowBytes;
    Rect vpBounds;
    SInt16 vpVersion;
    SInt16 vpPackType;
    UInt32 vpPackSize;
    UInt32 vpHRes;
    UInt32 vpVRes;
    SInt16 vpPixelType;
    SInt16 vpPixelSize;
    SInt16 vpCmpCount;
    SInt16 vpCmpSize;
    UInt32 vpPlaneBytes;
};
typedef struct VPBlock VPBlock;
typedef VPBlock *VPBlockPtr;

struct VDEntryRecord {
    Ptr csTable;
};
typedef struct VDEntryRecord VDEntryRecord;
typedef VDEntryRecord *VDEntRecPtr;

struct VDGrayRecord {
    Boolean csMode;
    SInt8 filler;
};
typedef struct VDGrayRecord VDGrayRecord;
typedef VDGrayRecord *VDGrayPtr;

struct VDFlagRecord {
    SInt8 csMode;
    SInt8 filler;
};
typedef struct VDFlagRecord VDFlagRecord;
typedef VDFlagRecord *VDFlagRecPtr;

struct VDSetEntryRecord {
    ColorSpec *csTable;
    SInt16 csStart;
    SInt16 csCount;
};
typedef struct VDSetEntryRecord VDSetEntryRecord;
typedef VDSetEntryRecord *VDSetEntryPtr;

struct VDGammaRecord {
    Ptr csGTable;
};
typedef struct VDGammaRecord VDGammaRecord;
typedef VDGammaRecord *VDGamRecPtr;

struct VDSwitchInfoRec {
    DepthMode csMode;
    DisplayModeID csData;
    UInt16 csPage;
    Ptr csBaseAddr;
    uintptr_t csReserved;
};
typedef struct VDSwitchInfoRec VDSwitchInfoRec;
typedef VDSwitchInfoRec *VDSwitchInfoPtr;

struct VDTimingInfoRec {
    DisplayModeID csTimingMode;
    uintptr_t csTimingReserved;
    UInt32 csTimingFormat;
    UInt32 csTimingData;
    UInt32 csTimingFlags;
};
typedef struct VDTimingInfoRec VDTimingInfoRec;
typedef VDTimingInfoRec *VDTimingInfoPtr;

struct VDDisplayConnectInfoRec {
    UInt16 csDisplayType;
    UInt8 csConnectTaggedType;
    UInt8 csConnectTaggedData;
    UInt32 csConnectFlags;
    uintptr_t csDisplayComponent;
    uintptr_t csConnectReserved;
};
typedef struct VDDisplayConnectInfoRec VDDisplayConnectInfoRec;
typedef VDDisplayConnectInfoRec *VDDisplayConnectInfoPtr;

struct VDMultiConnectInfoRec {
    UInt32 csDisplayCountOrNumber;
    VDDisplayConnectInfoRec csConnectInfo;
};
typedef struct VDMultiConnectInfoRec VDMultiConnectInfoRec;
typedef VDMultiConnectInfoRec *VDMultiConnectInfoPtr;
typedef UInt8 RawSenseCode;

enum {
    kRSCZero = 0,
    kRSCOne = 1,
    kRSCTwo = 2,
    kRSCThree = 3,
    kRSCFour = 4,
    kRSCFive = 5,
    kRSCSix = 6,
    kRSCSeven = 7
};
typedef UInt8 ExtendedSenseCode;

enum {
    kESCZero21Inch = 0,
    kESCOnePortraitMono = 20,
    kESCTwo12Inch = 33,
    kESCThree21InchRadius = 49,
    kESCThree21InchMonoRadius = 52,
    kESCThree21InchMono = 53,
    kESCFourNTSC = 10,
    kESCFivePortrait = 30,
    kESCSixMSB1 = 3,
    kESCSixMSB2 = 11,
    kESCSixMSB3 = 35,
    kESCSixStandard = 43,
    kESCSevenPAL = 0,
    kESCSevenNTSC = 20,
    kESCSevenVGA = 23,
    kESCSeven16Inch = 45,
    kESCSevenPALAlternate = 48,
    kESCSeven19Inch = 58,
    kESCSevenDDC = 62,
    kESCSevenNoDisplay = 63
};

enum {
    kDepthMode1 = 128,
    kDepthMode2 = 129,
    kDepthMode3 = 130,
    kDepthMode4 = 131,
    kDepthMode5 = 132,
    kDepthMode6 = 133
};

enum {
    kFirstDepthMode = 128,
    kSecondDepthMode = 129,
    kThirdDepthMode = 130,
    kFourthDepthMode = 131,
    kFifthDepthMode = 132,
    kSixthDepthMode = 133
};

struct VDPageInfo {
    DepthMode csMode;
    DisplayModeID csData;
    SInt16 csPage;
    Ptr csBaseAddr;
};
typedef struct VDPageInfo VDPageInfo;
typedef VDPageInfo *VDPgInfoPtr;

struct VDSizeInfo {
    SInt16 csHSize;
    SInt16 csHPos;
    SInt16 csVSize;
    SInt16 csVPos;
};
typedef struct VDSizeInfo VDSizeInfo;
typedef VDSizeInfo *VDSzInfoPtr;

struct VDSettings {
    SInt16 csParamCnt;
    SInt16 csBrightMax;
    SInt16 csBrightDef;
    SInt16 csBrightVal;
    SInt16 csCntrstMax;
    SInt16 csCntrstDef;
    SInt16 csCntrstVal;
    SInt16 csTintMax;
    SInt16 csTintDef;
    SInt16 csTintVal;
    SInt16 csHueMax;
    SInt16 csHueDef;
    SInt16 csHueVal;
    SInt16 csHorizDef;
    SInt16 csHorizVal;
    SInt16 csHorizMax;
    SInt16 csVertDef;
    SInt16 csVertVal;
    SInt16 csVertMax;
};
typedef struct VDSettings VDSettings;
typedef VDSettings *VDSettingsPtr;

struct VDDefMode {
    UInt8 csID;
    SInt8 filler;
};
typedef struct VDDefMode VDDefMode;
typedef VDDefMode *VDDefModePtr;

struct VDSyncInfoRec {
    UInt8 csMode;
    UInt8 csFlags;
};
typedef struct VDSyncInfoRec VDSyncInfoRec;
typedef VDSyncInfoRec *VDSyncInfoPtr;

enum {
    kDisplayModeIDCurrent = 0,
    kDisplayModeIDInvalid = (IODisplayModeID)4294967295U,
    kDisplayModeIDFindFirstResolution = (IODisplayModeID)4294967294U,
    kDisplayModeIDNoMoreResolutions = (IODisplayModeID)4294967293U,
    kDisplayModeIDFindFirstProgrammable = (IODisplayModeID)4294967292U,
    kDisplayModeIDBootProgrammable = (IODisplayModeID)4294967291U,
    kDisplayModeIDReservedBase = (IODisplayModeID)2147483648U
};

enum {
    kGammaTableIDFindFirst = (GammaTableID)4294967294U,
    kGammaTableIDNoMoreTables = (GammaTableID)4294967293U,
    kGammaTableIDSpecific = 0
};

enum {
    kGetConnectionCount = 4294967295U,
    kActivateConnection = (0 << kConnectionInactive),
    kDeactivateConnection = (1 << kConnectionInactive)
};

enum {
    kVideoDefaultBus = 0
};

enum {
    kVideoBusTypeInvalid = 0,
    kVideoBusTypeI2C = 1,
    kVideoBusTypeDisplayPort = 2
};

enum {
    kVideoNoTransactionType = 0,
    kVideoNoTransactionTypeMask = (1 << kVideoNoTransactionType),
    kVideoSimpleI2CType = 1,
    kVideoSimpleI2CTypeMask = (1 << kVideoSimpleI2CType),
    kVideoDDCciReplyType = 2,
    kVideoDDCciReplyTypeMask = (1 << kVideoDDCciReplyType),
    kVideoCombinedI2CType = 3,
    kVideoCombinedI2CTypeMask = (1 << kVideoCombinedI2CType),
    kVideoDisplayPortNativeType = 4,
    kVideoDisplayPortNativeTypeMask = (1 << kVideoDisplayPortNativeType)
};

enum {
    kVideoReplyMicroSecDelayBit = 0,
    kVideoReplyMicroSecDelayMask = (1 << kVideoReplyMicroSecDelayBit),
    kVideoUsageAddrSubAddrBit = 1,
    kVideoUsageAddrSubAddrMask = (1 << kVideoUsageAddrSubAddrBit)
};

struct VDResolutionInfoRec {
    DisplayModeID csPreviousDisplayModeID;
    DisplayModeID csDisplayModeID;
    UInt32 csHorizontalPixels;
    UInt32 csVerticalLines;
    Fixed csRefreshRate;
    DepthMode csMaxDepthMode;
    UInt32 csResolutionFlags;
    uintptr_t csReserved;
};
typedef struct VDResolutionInfoRec VDResolutionInfoRec;
typedef VDResolutionInfoRec *VDResolutionInfoPtr;

struct VDVideoParametersInfoRec {
    DisplayModeID csDisplayModeID;
    DepthMode csDepthMode;
    VPBlockPtr csVPBlockPtr;
    UInt32 csPageCount;
    VideoDeviceType csDeviceType;
    UInt32 csDepthFlags;
};
typedef struct VDVideoParametersInfoRec VDVideoParametersInfoRec;
typedef VDVideoParametersInfoRec *VDVideoParametersInfoPtr;

struct VDGammaInfoRec {
    GammaTableID csLastGammaID;
    GammaTableID csNextGammaID;
    Ptr csGammaPtr;
    uintptr_t csReserved;
};
typedef struct VDGammaInfoRec VDGammaInfoRec;
typedef VDGammaInfoRec *VDGammaInfoPtr;

struct VDGetGammaListRec {
    GammaTableID csPreviousGammaTableID;
    GammaTableID csGammaTableID;
    UInt32 csGammaTableSize;
    char *csGammaTableName;
};
typedef struct VDGetGammaListRec VDGetGammaListRec;
typedef VDGetGammaListRec *VDGetGammaListPtr;

struct VDRetrieveGammaRec {
    GammaTableID csGammaTableID;
    GammaTbl *csGammaTablePtr;
};
typedef struct VDRetrieveGammaRec VDRetrieveGammaRec;
typedef VDRetrieveGammaRec *VDRetrieveGammaPtr;

struct VDSetHardwareCursorRec {
    void *csCursorRef;
    UInt32 csReserved1;
    UInt32 csReserved2;
};
typedef struct VDSetHardwareCursorRec VDSetHardwareCursorRec;
typedef VDSetHardwareCursorRec *VDSetHardwareCursorPtr;

struct VDDrawHardwareCursorRec {
    SInt32 csCursorX;
    SInt32 csCursorY;
    UInt32 csCursorVisible;
    UInt32 csReserved1;
    UInt32 csReserved2;
};
typedef struct VDDrawHardwareCursorRec VDDrawHardwareCursorRec;
typedef VDDrawHardwareCursorRec *VDDrawHardwareCursorPtr;

struct VDSupportsHardwareCursorRec {
    UInt32 csSupportsHardwareCursor;
    UInt32 csReserved1;
    UInt32 csReserved2;
};
typedef struct VDSupportsHardwareCursorRec VDSupportsHardwareCursorRec;
typedef VDSupportsHardwareCursorRec *VDSupportsHardwareCursorPtr;

struct VDHardwareCursorDrawStateRec {
    SInt32 csCursorX;
    SInt32 csCursorY;
    UInt32 csCursorVisible;
    UInt32 csCursorSet;
    UInt32 csReserved1;
    UInt32 csReserved2;
};
typedef struct VDHardwareCursorDrawStateRec VDHardwareCursorDrawStateRec;
typedef VDHardwareCursorDrawStateRec *VDHardwareCursorDrawStatePtr;

struct VDConvolutionInfoRec {
    DisplayModeID csDisplayModeID;
    DepthMode csDepthMode;
    UInt32 csPage;
    UInt32 csFlags;
    UInt32 csReserved;
};
typedef struct VDConvolutionInfoRec VDConvolutionInfoRec;
typedef VDConvolutionInfoRec *VDConvolutionInfoPtr;

struct VDPowerStateRec {
    UInt32 powerState;
    UInt32 powerFlags;
    uintptr_t powerReserved1;
    uintptr_t powerReserved2;
};
typedef struct VDPowerStateRec VDPowerStateRec;
typedef VDPowerStateRec *VDPowerStatePtr;

struct VDPrivateSelectorDataRec {
    LogicalAddress privateParameters;
    ByteCount privateParametersSize;
    LogicalAddress privateResults;
    ByteCount privateResultsSize;
};
typedef struct VDPrivateSelectorDataRec VDPrivateSelectorDataRec;

struct VDPrivateSelectorRec {
    UInt32 reserved;
    VDPrivateSelectorDataRec data[1];
};
typedef struct VDPrivateSelectorRec VDPrivateSelectorRec;

struct VDDDCBlockRec {
    UInt32 ddcBlockNumber;
    ResType ddcBlockType;
    UInt32 ddcFlags;
    UInt32 ddcReserved;
    Byte ddcBlockData[128];
};
typedef struct VDDDCBlockRec VDDDCBlockRec;
typedef VDDDCBlockRec *VDDDCBlockPtr;

enum {
    kSyncInterlaceMask = (1 << 7),
    kSyncAnalogCompositeMask = 0,
    kSyncAnalogCompositeSerrateMask = (1 << 2),
    kSyncAnalogCompositeRGBSyncMask = (1 << 1),
    kSyncAnalogBipolarMask = (1 << 3),
    kSyncAnalogBipolarSerrateMask = (1 << 2),
    kSyncAnalogBipolarSRGBSyncMask = (1 << 1),
    kSyncDigitalCompositeMask = (1 << 4),
    kSyncDigitalCompositeSerrateMask = (1 << 2),
    kSyncDigitalCompositeMatchHSyncMask = (1 << 2),
    kSyncDigitalSeperateMask = (1 << 4) + (1 << 3),
    kSyncDigitalVSyncPositiveMask = (1 << 2),
    kSyncDigitalHSyncPositiveMask = (1 << 1)
};

struct VDDisplayTimingRangeRec {
    UInt32 csRangeSize;
    UInt32 csRangeType;
    UInt32 csRangeVersion;
    UInt32 csRangeReserved;
    UInt32 csRangeBlockIndex;
    UInt32 csRangeGroup;
    UInt32 csRangeBlockCount;
    UInt32 csRangeFlags;
    UInt64 csMinPixelClock;
    UInt64 csMaxPixelClock;
    UInt32 csMaxPixelError;
    UInt32 csTimingRangeSyncFlags;
    UInt32 csTimingRangeSignalLevels;
    UInt32 csTimingRangeSupportedSignalConfigs;
    UInt32 csMinFrameRate;
    UInt32 csMaxFrameRate;
    UInt32 csMinLineRate;
    UInt32 csMaxLineRate;
    UInt32 csMaxHorizontalTotal;
    UInt32 csMaxVerticalTotal;
    UInt32 csMaxTotalReserved1;
    UInt32 csMaxTotalReserved2;
    UInt8 csCharSizeHorizontalActive;
    UInt8 csCharSizeHorizontalBlanking;
    UInt8 csCharSizeHorizontalSyncOffset;
    UInt8 csCharSizeHorizontalSyncPulse;
    UInt8 csCharSizeVerticalActive;
    UInt8 csCharSizeVerticalBlanking;
    UInt8 csCharSizeVerticalSyncOffset;
    UInt8 csCharSizeVerticalSyncPulse;
    UInt8 csCharSizeHorizontalBorderLeft;
    UInt8 csCharSizeHorizontalBorderRight;
    UInt8 csCharSizeVerticalBorderTop;
    UInt8 csCharSizeVerticalBorderBottom;
    UInt8 csCharSizeHorizontalTotal;
    UInt8 csCharSizeVerticalTotal;
    UInt16 csCharSizeReserved1;
    UInt32 csMinHorizontalActiveClocks;
    UInt32 csMaxHorizontalActiveClocks;
    UInt32 csMinHorizontalBlankingClocks;
    UInt32 csMaxHorizontalBlankingClocks;
    UInt32 csMinHorizontalSyncOffsetClocks;
    UInt32 csMaxHorizontalSyncOffsetClocks;
    UInt32 csMinHorizontalPulseWidthClocks;
    UInt32 csMaxHorizontalPulseWidthClocks;
    UInt32 csMinVerticalActiveClocks;
    UInt32 csMaxVerticalActiveClocks;
    UInt32 csMinVerticalBlankingClocks;
    UInt32 csMaxVerticalBlankingClocks;
    UInt32 csMinVerticalSyncOffsetClocks;
    UInt32 csMaxVerticalSyncOffsetClocks;
    UInt32 csMinVerticalPulseWidthClocks;
    UInt32 csMaxVerticalPulseWidthClocks;
    UInt32 csMinHorizontalBorderLeft;
    UInt32 csMaxHorizontalBorderLeft;
    UInt32 csMinHorizontalBorderRight;
    UInt32 csMaxHorizontalBorderRight;
    UInt32 csMinVerticalBorderTop;
    UInt32 csMaxVerticalBorderTop;
    UInt32 csMinVerticalBorderBottom;
    UInt32 csMaxVerticalBorderBottom;
    UInt32 csMaxNumLinks;
    UInt32 csMinLink0PixelClock;
    UInt32 csMaxLink0PixelClock;
    UInt32 csMinLink1PixelClock;
    UInt32 csMaxLink1PixelClock;
    UInt32 csReserved6;
    UInt32 csReserved7;
    UInt32 csReserved8;
};
typedef struct VDDisplayTimingRangeRec VDDisplayTimingRangeRec;
typedef VDDisplayTimingRangeRec *VDDisplayTimingRangePtr;

enum {
    kDMSModeReady = 0,
    kDMSModeNotReady = 1,
    kDMSModeFree = 2
};

enum {
    kTimingChangeRestrictedErr = -10930,
    kVideoI2CReplyPendingErr = -10931,
    kVideoI2CTransactionErr = -10932,
    kVideoI2CBusyErr = -10933,
    kVideoI2CTransactionTypeErr = -10934,
    kVideoBufferSizeErr = -10935,
    kVideoCannotMirrorErr = -10936
};

enum {
    kRangeSupportsSignal_0700_0300_Bit = 0,
    kRangeSupportsSignal_0714_0286_Bit = 1,
    kRangeSupportsSignal_1000_0400_Bit = 2,
    kRangeSupportsSignal_0700_0000_Bit = 3,
    kRangeSupportsSignal_0700_0300_Mask = (1 << kRangeSupportsSignal_0700_0300_Bit),
    kRangeSupportsSignal_0714_0286_Mask = (1 << kRangeSupportsSignal_0714_0286_Bit),
    kRangeSupportsSignal_1000_0400_Mask = (1 << kRangeSupportsSignal_1000_0400_Bit),
    kRangeSupportsSignal_0700_0000_Mask = (1 << kRangeSupportsSignal_0700_0000_Bit)
};

enum {
    kDigitalSignalBit = 0,
    kAnalogSetupExpectedBit = 1,
    kInterlacedCEA861SyncModeBit = 2,
    kDigitalSignalMask = (1 << kDigitalSignalBit),
    kAnalogSetupExpectedMask = (1 << kAnalogSetupExpectedBit),
    kInterlacedCEA861SyncModeMask = (1 << kInterlacedCEA861SyncModeBit)
};

enum {
    kAnalogSignalLevel_0700_0300 = 0,
    kAnalogSignalLevel_0714_0286 = 1,
    kAnalogSignalLevel_1000_0400 = 2,
    kAnalogSignalLevel_0700_0000 = 3
};

enum {
    kRangeSupportsSeperateSyncsBit = 0,
    kRangeSupportsSyncOnGreenBit = 1,
    kRangeSupportsCompositeSyncBit = 2,
    kRangeSupportsVSyncSerrationBit = 3,
    kRangeSupportsSeperateSyncsMask = (1 << kRangeSupportsSeperateSyncsBit),
    kRangeSupportsSyncOnGreenMask = (1 << kRangeSupportsSyncOnGreenBit),
    kRangeSupportsCompositeSyncMask = (1 << kRangeSupportsCompositeSyncBit),
    kRangeSupportsVSyncSerrationMask = (1 << kRangeSupportsVSyncSerrationBit)
};

enum {
    kSyncPositivePolarityBit = 0,
    kSyncPositivePolarityMask = (1 << kSyncPositivePolarityBit)
};

struct VDDetailedTimingRec {
    UInt32 csTimingSize;
    UInt32 csTimingType;
    UInt32 csTimingVersion;
    UInt32 csTimingReserved;
    DisplayModeID csDisplayModeID;
    UInt32 csDisplayModeSeed;
    UInt32 csDisplayModeState;
    UInt32 csDisplayModeAlias;
    UInt32 csSignalConfig;
    UInt32 csSignalLevels;
    UInt64 csPixelClock;
    UInt64 csMinPixelClock;
    UInt64 csMaxPixelClock;
    UInt32 csHorizontalActive;
    UInt32 csHorizontalBlanking;
    UInt32 csHorizontalSyncOffset;
    UInt32 csHorizontalSyncPulseWidth;
    UInt32 csVerticalActive;
    UInt32 csVerticalBlanking;
    UInt32 csVerticalSyncOffset;
    UInt32 csVerticalSyncPulseWidth;
    UInt32 csHorizontalBorderLeft;
    UInt32 csHorizontalBorderRight;
    UInt32 csVerticalBorderTop;
    UInt32 csVerticalBorderBottom;
    UInt32 csHorizontalSyncConfig;
    UInt32 csHorizontalSyncLevel;
    UInt32 csVerticalSyncConfig;
    UInt32 csVerticalSyncLevel;
    UInt32 csNumLinks;
    UInt32 csReserved2;
    UInt32 csReserved3;
    UInt32 csReserved4;
    UInt32 csReserved5;
    UInt32 csReserved6;
    UInt32 csReserved7;
    UInt32 csReserved8;
};
typedef struct VDDetailedTimingRec VDDetailedTimingRec;
typedef VDDetailedTimingRec *VDDetailedTimingPtr;

enum {
    kScaleStretchOnlyMask = (1 << 0),
    kScaleCanUpSamplePixelsMask = (1 << 1),
    kScaleCanDownSamplePixelsMask = (1 << 2),
    kScaleCanScaleInterlacedMask = (1 << 3),
    kScaleCanSupportInsetMask = (1 << 4),
    kScaleCanRotateMask = (1 << 5),
    kScaleCanBorderInsetOnlyMask = (1 << 6)
};

enum {
    kScaleStretchToFitMask = 1,
    kScaleRotateFlagsMask = 240,
    kScaleSwapAxesMask = 16,
    kScaleInvertXMask = 32,
    kScaleInvertYMask = 64,
    kScaleRotate0Mask = 0,
    kScaleRotate90Mask = kScaleSwapAxesMask | kScaleInvertXMask,
    kScaleRotate180Mask = kScaleInvertXMask | kScaleInvertYMask,
    kScaleRotate270Mask = kScaleSwapAxesMask | kScaleInvertYMask
};
typedef UInt32 VDClutBehavior;
typedef VDClutBehavior *VDClutBehaviorPtr;

enum {
    kSetClutAtSetEntries = 0,
    kSetClutAtVBL = 1
};

struct VDCommunicationRec {
    SInt32 csBusID;
    UInt32 csCommFlags;
    UInt32 csMinReplyDelay;
    UInt32 csReserved2;
    UInt32 csSendAddress;
    UInt32 csSendType;
    LogicalAddress csSendBuffer;
    ByteCount csSendSize;
    UInt32 csReplyAddress;
    UInt32 csReplyType;
    LogicalAddress csReplyBuffer;
    ByteCount csReplySize;
    UInt32 csReserved3;
    UInt32 csReserved4;
    UInt32 csReserved5;
    UInt32 csReserved6;
};
typedef struct VDCommunicationRec VDCommunicationRec;
typedef VDCommunicationRec *VDCommunicationPtr;

struct VDCommunicationInfoRec {
    SInt32 csBusID;
    UInt32 csBusType;
    SInt32 csMinBus;
    SInt32 csMaxBus;
    UInt32 csSupportedTypes;
    UInt32 csSupportedCommFlags;
    UInt32 csReserved2;
    UInt32 csReserved3;
    UInt32 csReserved4;
    UInt32 csReserved5;
    UInt32 csReserved6;
    UInt32 csReserved7;
};
typedef struct VDCommunicationInfoRec VDCommunicationInfoRec;
typedef VDCommunicationInfoRec *VDCommunicationInfoPtr;

struct VDScalerRec {
    UInt32 csScalerSize;
    UInt32 csScalerVersion;
    UInt32 csReserved1;
    UInt32 csReserved2;
    DisplayModeID csDisplayModeID;
    UInt32 csDisplayModeSeed;
    UInt32 csDisplayModeState;
    UInt32 csReserved3;
    UInt32 csScalerFlags;
    UInt32 csHorizontalPixels;
    UInt32 csVerticalPixels;
    UInt32 csHorizontalInset;
    UInt32 csVerticalInset;
    UInt32 csReserved6;
    UInt32 csReserved7;
    UInt32 csReserved8;
};
typedef struct VDScalerRec VDScalerRec;
typedef VDScalerRec *VDScalerPtr;

struct VDScalerInfoRec {
    UInt32 csScalerInfoSize;
    UInt32 csScalerInfoVersion;
    UInt32 csReserved1;
    UInt32 csReserved2;
    UInt32 csScalerFeatures;
    UInt32 csMaxHorizontalPixels;
    UInt32 csMaxVerticalPixels;
    UInt32 csReserved3;
    UInt32 csReserved4;
    UInt32 csReserved5;
    UInt32 csReserved6;
    UInt32 csReserved7;
};
typedef struct VDScalerInfoRec VDScalerInfoRec;
typedef VDScalerInfoRec *VDScalerInfoPtr;

enum {
    kMirrorSameDepthOnlyMirrorMask = (1 << 0),
    kMirrorSameSizeOnlyMirrorMask = (1 << 1),
    kMirrorSameTimingOnlyMirrorMask = (1 << 2),
    kMirrorCommonGammaMask = (1 << 3)
};

enum {
    kMirrorCanMirrorMask = (1 << 0),
    kMirrorAreMirroredMask = (1 << 1),
    kMirrorUnclippedMirrorMask = (1 << 2),
    kMirrorHAlignCenterMirrorMask = (1 << 3),
    kMirrorVAlignCenterMirrorMask = (1 << 4),
    kMirrorCanChangePixelFormatMask = (1 << 5),
    kMirrorCanChangeTimingMask = (1 << 6),
    kMirrorClippedMirrorMask = (1 << 7)
};

struct VDMirrorRec {
    UInt32 csMirrorSize;
    UInt32 csMirrorVersion;
    RegEntryID csMirrorRequestID;
    RegEntryID csMirrorResultID;
    UInt32 csMirrorFeatures;
    UInt32 csMirrorSupportedFlags;
    UInt32 csMirrorFlags;
    UInt32 csReserved1;
    UInt32 csReserved2;
    UInt32 csReserved3;
    UInt32 csReserved4;
    UInt32 csReserved5;
};
typedef struct VDMirrorRec VDMirrorRec;
typedef VDMirrorRec *VDMirrorPtr;

struct VDConfigurationRec {
    UInt32 csConfigFeature;
    UInt32 csConfigSupport;
    uintptr_t csConfigValue;
    uintptr_t csReserved1;
    uintptr_t csReserved2;
};
typedef struct VDConfigurationRec VDConfigurationRec;
typedef VDConfigurationRec *VDConfigurationPtr;

enum {
    kDVIPowerSwitchFeature = (1 << 0),
    kDVIPowerSwitchSupportMask = (1 << 0),
    kDVIPowerSwitchActiveMask = (1 << 0)
};

struct VDConfigurationFeatureListRec {
    OSType *csConfigFeatureList;
    ItemCount csNumConfigFeatures;
    uintptr_t csReserved1;
    uintptr_t csReserved2;
};
typedef struct VDConfigurationFeatureListRec VDConfigurationFeatureListRec;
typedef VDConfigurationFeatureListRec *VDConfigurationFeatureListRecPtr;

#ifdef __cplusplus
}
#endif
