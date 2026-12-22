#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOKitKeys.h>

#define IOGRAPHICSTYPES_REV 76

typedef SInt32 IOIndex;
typedef UInt32 IOSelect;
typedef UInt32 IOFixed1616;
typedef UInt32 IODisplayVendorID;
typedef UInt32 IODisplayProductID;
typedef SInt32 IODisplayModeID;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIODisplayModeIDBootProgrammable = (IODisplayModeID)4294967291U,
    kIODisplayModeIDReservedBase = (IODisplayModeID)2147483648U
};

enum {
    kIOMaxPixelBits = 64
};
typedef char IOPixelEncoding[64];

#define IO1BitIndexedPixels "P"
#define IO2BitIndexedPixels "PP"
#define IO4BitIndexedPixels "PPPP"
#define IO8BitIndexedPixels "PPPPPPPP"
#define IO16BitDirectPixels "-RRRRRGGGGGBBBBB"
#define IO32BitDirectPixels "--------RRRRRRRRGGGGGGGGBBBBBBBB"
#define kIO30BitDirectPixels "--RRRRRRRRRRGGGGGGGGGGBBBBBBBBBB"
#define kIO64BitDirectPixels "-16R16G16B16"
#define kIO16BitFloatPixels "-16FR16FG16FB16"
#define kIO32BitFloatPixels "-32FR32FG32FB32"
#define IOYUV422Pixels "Y4U2V2"
#define IO8BitOverlayPixels "O8"
#define IOPagedPixels "Page1"
#define IO_SampleTypeAlpha 'A'
#define IO_SampleTypeSkip '-'

enum {
    kIOCLUTPixels = 0,
    kIOFixedCLUTPixels = 1,
    kIORGBDirectPixels = 2,
    kIOMonoDirectPixels = 3,
    kIOMonoInverseDirectPixels = 4,
    kIORGBSignedDirectPixels = 5,
    kIORGBSignedFloatingPointPixels = 6
};

struct IOPixelInformation {
    UInt32 bytesPerRow;
    UInt32 bytesPerPlane;
    UInt32 bitsPerPixel;
    UInt32 pixelType;
    UInt32 componentCount;
    UInt32 bitsPerComponent;
    UInt32 componentMasks[16];
    IOPixelEncoding pixelFormat;
    UInt32 flags;
    UInt32 activeWidth;
    UInt32 activeHeight;
    UInt32 reserved[2];
};
typedef struct IOPixelInformation IOPixelInformation;
typedef UInt32 IOAppleTimingID;

struct IODisplayModeInformation {
    UInt32 nominalWidth;
    UInt32 nominalHeight;
    IOFixed1616 refreshRate;
    IOIndex maxDepthIndex;
    UInt32 flags;
    UInt16 imageWidth;
    UInt16 imageHeight;
    UInt32 reserved[3];
};
typedef struct IODisplayModeInformation IODisplayModeInformation;

enum {
    kDisplayModeSafetyFlags = 7,
    kDisplayModeAlwaysShowFlag = 8,
    kDisplayModeNeverShowFlag = 128,
    kDisplayModeNotResizeFlag = 16,
    kDisplayModeRequiresPanFlag = 32,
    kDisplayModeInterlacedFlag = 64,
    kDisplayModeSimulscanFlag = 256,
    kDisplayModeBuiltInFlag = 1024,
    kDisplayModeNotPresetFlag = 512,
    kDisplayModeStretchedFlag = 2048,
    kDisplayModeNotGraphicsQualityFlag = 4096,
    kDisplayModeValidateAgainstDisplay = 8192,
    kDisplayModeTelevisionFlag = 1048576,
    kDisplayModeValidForMirroringFlag = 2097152,
    kDisplayModeAcceleratorBackedFlag = 4194304,
    kDisplayModeValidForHiResFlag = 8388608,
    kDisplayModeValidForAirPlayFlag = 16777216,
    kDisplayModeNativeFlag = 33554432
};

enum {
    kDisplayModeValidFlag = 1,
    kDisplayModeSafeFlag = 2,
    kDisplayModeDefaultFlag = 4
};

struct IOFramebufferInformation {
    IOPhysicalAddress baseAddress;
    UInt32 activeWidth;
    UInt32 activeHeight;
    IOByteCount bytesPerRow;
    IOByteCount bytesPerPlane;
    UInt32 bitsPerPixel;
    UInt32 pixelType;
    UInt32 flags;
    UInt32 reserved[4];
};
typedef struct IOFramebufferInformation IOFramebufferInformation;

enum {
    kFramebufferSupportsCopybackCache = 65536,
    kFramebufferSupportsWritethruCache = 131072,
    kFramebufferSupportsGammaCorrection = 262144,
    kFramebufferDisableAltivecAccess = 524288
};
typedef IOIndex IOPixelAperture;

enum {
    kIOFBSystemAperture = 0
};

#define kIOFBSetGammaSyncNotSpecified -1
#define kIOFBSetGammaSyncNoSync 0
#define kIOFBSetGammaSyncVerticalBlankSync 1

typedef UInt16 IOColorComponent;

struct IOColorEntry {
    UInt16 index;
    IOColorComponent red;
    IOColorComponent green;
    IOColorComponent blue;
};
typedef struct IOColorEntry IOColorEntry;

enum {
    kSetCLUTByValue = 1,
    kSetCLUTImmediately = 2,
    kSetCLUTWithLuminance = 4
};

enum {
    kIOPowerStateAttribute = 'pwrs',
    kIOPowerAttribute = 'powr',
    kIODriverPowerAttribute = 'dpow',
    kIOHardwareCursorAttribute = 'crsr',
    kIOMirrorAttribute = 'mirr',
    kIOMirrorDefaultAttribute = 'mrdf',
    kIOCapturedAttribute = 'capd',
    kIOCursorControlAttribute = 'crsc',
    kIOSystemPowerAttribute = 'spwr',
    kIOWindowServerActiveAttribute = 'wsrv',
    kIOVRAMSaveAttribute = 'vrsv',
    kIODeferCLUTSetAttribute = 'vclt',
    kIOClamshellStateAttribute = 'clam',
    kIOFBDisplayPortTrainingAttribute = 'dpta',
    kIOFBDisplayState = 'dstt',
    kIOFBVariableRefreshRate = 0x7672723f,
    kIOFBLimitHDCPAttribute = 'hdcp',
    kIOFBLimitHDCPStateAttribute = 'sHDC',
    kIOFBStop = 'stop',
    kIOFBRedGammaScaleAttribute = 'gslr',
    kIOFBGreenGammaScaleAttribute = 'gslg',
    kIOFBBlueGammaScaleAttribute = 'gslb',
    kIOFBHDRMetaDataAttribute = 'hdrm',
    kIOBuiltinPanelPowerAttribute = 'pnlp'
};

enum {
    kIOFBHDCPLimit_AllowAll = 0,
    kIOFBHDCPLimit_NoHDCP1x = 1 << 0,
    kIOFBHDCPLimit_NoHDCP20Type0 = 1 << 1,
    kIOFBHDCPLimit_NoHDCP20Type1 = 1 << 2
};

struct IOFBHDRMetaDataV1 {
    uint16_t displayPrimary_X0;
    uint16_t displayPrimary_Y0;
    uint16_t displayPrimary_X1;
    uint16_t displayPrimary_Y1;
    uint16_t displayPrimary_X2;
    uint16_t displayPrimary_Y2;
    uint16_t displayPrimary_X;
    uint16_t displayPrimary_Y;
    uint16_t desiredLuminance_Max;
    uint16_t desiredLuminance_Min;
    uint16_t desiredLightLevel_Avg;
    uint16_t desiredLightLevel_Max;
    uint64_t __reservedA[5];
};
typedef struct IOFBHDRMetaDataV1 IOFBHDRMetaDataV1;

typedef union {
    IOFBHDRMetaDataV1 v1;
} IOFBHDRMetaData;

enum {
    kIOFBDisplayState_AlreadyActive = (1 << 0),
    kIOFBDisplayState_RestoredProfile = (1 << 1),
    kIOFBDisplayState_PipelineBlack = (1 << 2),
    kIOFBDisplayState_Mask = (kIOFBDisplayState_AlreadyActive | kIOFBDisplayState_RestoredProfile | kIOFBDisplayState_PipelineBlack)
};

enum {
    kIOWSAA_Unaccelerated = 0,
    kIOWSAA_Accelerated = 1,
    kIOWSAA_From_Accelerated = 2,
    kIOWSAA_To_Accelerated = 3,
    kIOWSAA_Sleep = 4,
    kIOWSAA_Hibernate = kIOWSAA_Sleep,
    kIOWSAA_DriverOpen = 5,
    kIOWSAA_StateMask = 15,
    kIOWSAA_Transactional = 16,
    kIOWSAA_DeferStart = 256,
    kIOWSAA_DeferEnd = 512,
    kIOWSAA_NonConsoleDevice = 1024,
    kIOWSAA_Reserved = 4026531840U
};

enum {
    kIOFBNS_Rendezvous = 2271560481U,
    kIOFBNS_MessageMask = 15,
    kIOFBNS_Sleep = 0,
    kIOFBNS_Wake = 1,
    kIOFBNS_Doze = 2,
    kIOFBNS_Dim = 3,
    kIOFBNS_UnDim = 4,
    kIOFBNS_DisplayStateMask = 3840,
    kIOFBNS_DisplayStateShift = 8,
    kIOFBNS_GenerationMask = 2147418112,
    kIOFBNS_GenerationShift = 16
};

enum {
    kIOMirrorIsPrimary = 2147483648U,
    kIOMirrorHWClipped = 1073741824,
    kIOMirrorIsMirrored = 536870912
};

enum {
    kIOMirrorDefault = 1,
    kIOMirrorForced = 2
};

struct IODetailedTimingInformationV1 {
    UInt32 pixelClock;
    UInt32 horizontalActive;
    UInt32 horizontalBlanking;
    UInt32 horizontalBorder;
    UInt32 horizontalSyncOffset;
    UInt32 horizontalSyncWidth;
    UInt32 verticalActive;
    UInt32 verticalBlanking;
    UInt32 verticalBorder;
    UInt32 verticalSyncOffset;
    UInt32 verticalSyncWidth;
};
typedef struct IODetailedTimingInformationV1 IODetailedTimingInformationV1;

struct IODetailedTimingInformationV2 {
    UInt32 __reservedA[3];
    UInt32 horizontalScaledInset;
    UInt32 verticalScaledInset;
    UInt32 scalerFlags;
    UInt32 horizontalScaled;
    UInt32 verticalScaled;
    UInt32 signalConfig;
    UInt32 signalLevels;
    UInt64 pixelClock;
    UInt64 minPixelClock;
    UInt64 maxPixelClock;
    UInt32 horizontalActive;
    UInt32 horizontalBlanking;
    UInt32 horizontalSyncOffset;
    UInt32 horizontalSyncPulseWidth;
    UInt32 verticalActive;
    UInt32 verticalBlanking;
    UInt32 verticalSyncOffset;
    UInt32 verticalSyncPulseWidth;
    UInt32 horizontalBorderLeft;
    UInt32 horizontalBorderRight;
    UInt32 verticalBorderTop;
    UInt32 verticalBorderBottom;
    UInt32 horizontalSyncConfig;
    UInt32 horizontalSyncLevel;
    UInt32 verticalSyncConfig;
    UInt32 verticalSyncLevel;
    UInt32 numLinks;
    UInt32 verticalBlankingExtension;
    UInt16 pixelEncoding;
    UInt16 bitsPerColorComponent;
    UInt16 colorimetry;
    UInt16 dynamicRange;
    UInt16 dscCompressedBitsPerPixel;
    UInt16 dscSliceHeight;
    UInt16 dscSliceWidth;
    UInt16 verticalBlankingMaxStretchPerFrame;
    UInt16 verticalBlankingMaxShrinkPerFrame;
    UInt16 __reservedB[3];
};
typedef struct IODetailedTimingInformationV2 IODetailedTimingInformationV2;
typedef struct IODetailedTimingInformationV2 IODetailedTimingInformation;

struct IOTimingInformation {
    IOAppleTimingID appleTimingID;
    UInt32 flags;
    union {
        IODetailedTimingInformationV1 v1;
        IODetailedTimingInformationV2 v2;
    } detailedInfo;
};
typedef struct IOTimingInformation IOTimingInformation;

enum {
    kIODetailedTimingValid = 2147483648U,
    kIOScalingInfoValid = 1073741824
};

enum {
    kIOScaleStretchToFit = 1,
    kIOScaleRotateFlags = 240,
    kIOScaleSwapAxes = 16,
    kIOScaleInvertX = 32,
    kIOScaleInvertY = 64,
    kIOScaleRotate0 = 0,
    kIOScaleRotate90 = kIOScaleSwapAxes | kIOScaleInvertX,
    kIOScaleRotate180 = kIOScaleInvertX | kIOScaleInvertY,
    kIOScaleRotate270 = kIOScaleSwapAxes | kIOScaleInvertY
};

enum {
    kIOPixelEncodingNotSupported = 0,
    kIOPixelEncodingRGB444 = 1,
    kIOPixelEncodingYCbCr444 = 2,
    kIOPixelEncodingYCbCr422 = 4,
    kIOPixelEncodingYCbCr420 = 8
};

enum {
    kIOBitsPerColorComponentNotSupported = 0,
    kIOBitsPerColorComponent6 = 1,
    kIOBitsPerColorComponent8 = 2,
    kIOBitsPerColorComponent10 = 4,
    kIOBitsPerColorComponent12 = 8,
    kIOBitsPerColorComponent16 = 16
};

enum {
    kIOColorimetryNotSupported = 0,
    kIOColorimetryNativeRGB = 1,
    kIOColorimetrysRGB = 2,
    kIOColorimetryDCIP3 = 4,
    kIOColorimetryAdobeRGB = 8,
    kIOColorimetryxvYCC = 16,
    kIOColorimetryWGRGB = 32,
    kIOColorimetryBT601 = 64,
    kIOColorimetryBT709 = 128,
    kIOColorimetryBT2020 = 256,
    kIOColorimetryBT2100 = 512
};

enum {
    kIODynamicRangeNotSupported = 0,
    kIODynamicRangeSDR = 1,
    kIODynamicRangeHDR10 = 2,
    kIODynamicRangeDolbyNormalMode = 4,
    kIODynamicRangeDolbyTunnelMode = 8,
    kIODynamicRangeTraditionalGammaHDR = 16,
    kIODynamicRangeTraditionalGammaSDR = 32
};

#pragma pack(push, 4)
struct IOFBDisplayModeDescription {
    IODisplayModeInformation info;
    IOTimingInformation timingInfo;
};
#pragma pack(pop)
typedef struct IOFBDisplayModeDescription IOFBDisplayModeDescription;

struct IODisplayTimingRangeV1 {
    UInt32 __reservedA[2];
    UInt32 version;
    UInt32 __reservedB[5];
    UInt64 minPixelClock;
    UInt64 maxPixelClock;
    UInt32 maxPixelError;
    UInt32 supportedSyncFlags;
    UInt32 supportedSignalLevels;
    UInt32 supportedSignalConfigs;
    UInt32 minFrameRate;
    UInt32 maxFrameRate;
    UInt32 minLineRate;
    UInt32 maxLineRate;
    UInt32 maxHorizontalTotal;
    UInt32 maxVerticalTotal;
    UInt32 __reservedD[2];
    UInt8 charSizeHorizontalActive;
    UInt8 charSizeHorizontalBlanking;
    UInt8 charSizeHorizontalSyncOffset;
    UInt8 charSizeHorizontalSyncPulse;
    UInt8 charSizeVerticalActive;
    UInt8 charSizeVerticalBlanking;
    UInt8 charSizeVerticalSyncOffset;
    UInt8 charSizeVerticalSyncPulse;
    UInt8 charSizeHorizontalBorderLeft;
    UInt8 charSizeHorizontalBorderRight;
    UInt8 charSizeVerticalBorderTop;
    UInt8 charSizeVerticalBorderBottom;
    UInt8 charSizeHorizontalTotal;
    UInt8 charSizeVerticalTotal;
    UInt16 __reservedE;
    UInt32 minHorizontalActiveClocks;
    UInt32 maxHorizontalActiveClocks;
    UInt32 minHorizontalBlankingClocks;
    UInt32 maxHorizontalBlankingClocks;
    UInt32 minHorizontalSyncOffsetClocks;
    UInt32 maxHorizontalSyncOffsetClocks;
    UInt32 minHorizontalPulseWidthClocks;
    UInt32 maxHorizontalPulseWidthClocks;
    UInt32 minVerticalActiveClocks;
    UInt32 maxVerticalActiveClocks;
    UInt32 minVerticalBlankingClocks;
    UInt32 maxVerticalBlankingClocks;
    UInt32 minVerticalSyncOffsetClocks;
    UInt32 maxVerticalSyncOffsetClocks;
    UInt32 minVerticalPulseWidthClocks;
    UInt32 maxVerticalPulseWidthClocks;
    UInt32 minHorizontalBorderLeft;
    UInt32 maxHorizontalBorderLeft;
    UInt32 minHorizontalBorderRight;
    UInt32 maxHorizontalBorderRight;
    UInt32 minVerticalBorderTop;
    UInt32 maxVerticalBorderTop;
    UInt32 minVerticalBorderBottom;
    UInt32 maxVerticalBorderBottom;
    UInt32 maxNumLinks;
    UInt32 minLink0PixelClock;
    UInt32 maxLink0PixelClock;
    UInt32 minLink1PixelClock;
    UInt32 maxLink1PixelClock;
    UInt16 supportedPixelEncoding;
    UInt16 supportedBitsPerColorComponent;
    UInt16 supportedColorimetryModes;
    UInt16 supportedDynamicRangeModes;
    UInt32 __reservedF[1];
};
typedef struct IODisplayTimingRangeV1 IODisplayTimingRangeV1;

struct IODisplayTimingRangeV2 {
    UInt32 __reservedA[2];
    UInt32 version;
    UInt32 __reservedB[5];
    UInt64 minPixelClock;
    UInt64 maxPixelClock;
    UInt32 maxPixelError;
    UInt32 supportedSyncFlags;
    UInt32 supportedSignalLevels;
    UInt32 supportedSignalConfigs;
    UInt32 minFrameRate;
    UInt32 maxFrameRate;
    UInt32 minLineRate;
    UInt32 maxLineRate;
    UInt32 maxHorizontalTotal;
    UInt32 maxVerticalTotal;
    UInt32 __reservedD[2];
    UInt8 charSizeHorizontalActive;
    UInt8 charSizeHorizontalBlanking;
    UInt8 charSizeHorizontalSyncOffset;
    UInt8 charSizeHorizontalSyncPulse;
    UInt8 charSizeVerticalActive;
    UInt8 charSizeVerticalBlanking;
    UInt8 charSizeVerticalSyncOffset;
    UInt8 charSizeVerticalSyncPulse;
    UInt8 charSizeHorizontalBorderLeft;
    UInt8 charSizeHorizontalBorderRight;
    UInt8 charSizeVerticalBorderTop;
    UInt8 charSizeVerticalBorderBottom;
    UInt8 charSizeHorizontalTotal;
    UInt8 charSizeVerticalTotal;
    UInt16 __reservedE;
    UInt32 minHorizontalActiveClocks;
    UInt32 maxHorizontalActiveClocks;
    UInt32 minHorizontalBlankingClocks;
    UInt32 maxHorizontalBlankingClocks;
    UInt32 minHorizontalSyncOffsetClocks;
    UInt32 maxHorizontalSyncOffsetClocks;
    UInt32 minHorizontalPulseWidthClocks;
    UInt32 maxHorizontalPulseWidthClocks;
    UInt32 minVerticalActiveClocks;
    UInt32 maxVerticalActiveClocks;
    UInt32 minVerticalBlankingClocks;
    UInt32 maxVerticalBlankingClocks;
    UInt32 minVerticalSyncOffsetClocks;
    UInt32 maxVerticalSyncOffsetClocks;
    UInt32 minVerticalPulseWidthClocks;
    UInt32 maxVerticalPulseWidthClocks;
    UInt32 minHorizontalBorderLeft;
    UInt32 maxHorizontalBorderLeft;
    UInt32 minHorizontalBorderRight;
    UInt32 maxHorizontalBorderRight;
    UInt32 minVerticalBorderTop;
    UInt32 maxVerticalBorderTop;
    UInt32 minVerticalBorderBottom;
    UInt32 maxVerticalBorderBottom;
    UInt32 maxNumLinks;
    UInt32 minLink0PixelClock;
    UInt32 maxLink0PixelClock;
    UInt32 minLink1PixelClock;
    UInt32 maxLink1PixelClock;
    UInt16 supportedPixelEncoding;
    UInt16 supportedBitsPerColorComponent;
    UInt16 supportedColorimetryModes;
    UInt16 supportedDynamicRangeModes;
    UInt32 __reservedF[1];
    UInt64 maxBandwidth;
    UInt32 dscMinSliceHeight;
    UInt32 dscMaxSliceHeight;
    UInt32 dscMinSliceWidth;
    UInt32 dscMaxSliceWidth;
    UInt32 dscMinSlicePerLine;
    UInt32 dscMaxSlicePerLine;
    UInt16 dscMinBPC;
    UInt16 dscMaxBPC;
    UInt16 dscMinBPP;
    UInt16 dscMaxBPP;
    UInt8 dscVBR;
    UInt8 dscBlockPredEnable;
    UInt32 __reservedC[6];
};
typedef struct IODisplayTimingRangeV2 IODisplayTimingRangeV2;
typedef struct IODisplayTimingRangeV2 IODisplayTimingRange;

enum {
    kIOTimingRangeV2 = 2,
    kIOTimingRangeV1 = 0
};

enum {
    kIORangePixelEncodingNotSupported = 0,
    kIORangePixelEncodingRGB444 = 1,
    kIORangePixelEncodingYCbCr444 = 2,
    kIORangePixelEncodingYCbCr422 = 4,
    kIORangePixelEncodingYCbCr420 = 8
};

enum {
    kIORangeBitsPerColorComponentNotSupported = 0,
    kIORangeBitsPerColorComponent6 = 1,
    kIORangeBitsPerColorComponent8 = 2,
    kIORangeBitsPerColorComponent10 = 4,
    kIORangeBitsPerColorComponent12 = 8,
    kIORangeBitsPerColorComponent16 = 16
};

enum {
    kIORangeColorimetryNotSupported = 0,
    kIORangeColorimetryNativeRGB = 1,
    kIORangeColorimetrysRGB = 2,
    kIORangeColorimetryDCIP3 = 4,
    kIORangeColorimetryAdobeRGB = 8,
    kIORangeColorimetryxvYCC = 16,
    kIORangeColorimetryWGRGB = 32,
    kIORangeColorimetryBT601 = 64,
    kIORangeColorimetryBT709 = 128,
    kIORangeColorimetryBT2020 = 256,
    kIORangeColorimetryBT2100 = 512
};

enum {
    kIORangeDynamicRangeNotSupported = 0,
    kIORangeDynamicRangeSDR = 1,
    kIORangeDynamicRangeHDR10 = 2,
    kIORangeDynamicRangeDolbyNormalMode = 4,
    kIORangeDynamicRangeDolbyTunnelMode = 8,
    kIORangeDynamicRangeTraditionalGammaHDR = 16,
    kIORangeDynamicRangeTraditionalGammaSDR = 32
};

enum {
    kIORangeSupportsSignal_0700_0300 = 1,
    kIORangeSupportsSignal_0714_0286 = 2,
    kIORangeSupportsSignal_1000_0400 = 4,
    kIORangeSupportsSignal_0700_0000 = 8
};

enum {
    kIORangeSupportsSeparateSyncs = 1,
    kIORangeSupportsSyncOnGreen = 2,
    kIORangeSupportsCompositeSync = 4,
    kIORangeSupportsVSyncSerration = 8,
    kIORangeSupportsVRR = 16
};

enum {
    kIORangeSupportsInterlacedCEATiming = 4,
    kIORangeSupportsInterlacedCEATimingWithConfirm = 8,
    kIORangeSupportsMultiAlignedTiming = 64
};

enum {
    kIODigitalSignal = 1,
    kIOAnalogSetupExpected = 2,
    kIOInterlacedCEATiming = 4,
    kIONTSCTiming = 8,
    kIOPALTiming = 16,
    kIODSCBlockPredEnable = 32,
    kIOMultiAlignedTiming = 64
};

enum {
    kIOAnalogSignalLevel_0700_0300 = 0,
    kIOAnalogSignalLevel_0714_0286 = 1,
    kIOAnalogSignalLevel_1000_0400 = 2,
    kIOAnalogSignalLevel_0700_0000 = 3
};

enum {
    kIOSyncPositivePolarity = 1
};

struct IODisplayScalerInformation {
    UInt32 __reservedA[1];
    UInt32 version;
    UInt32 __reservedB[2];
    IOOptionBits scalerFeatures;
    UInt32 maxHorizontalPixels;
    UInt32 maxVerticalPixels;
    UInt32 __reservedC[5];
};
typedef struct IODisplayScalerInformation IODisplayScalerInformation;

enum {
    kIOScaleStretchOnly = 1,
    kIOScaleCanUpSamplePixels = 2,
    kIOScaleCanDownSamplePixels = 4,
    kIOScaleCanScaleInterlaced = 8,
    kIOScaleCanSupportInset = 16,
    kIOScaleCanRotate = 32,
    kIOScaleCanBorderInsetOnly = 64
};

enum {
    kOrConnections = 268435454,
    kAndConnections = 268435453
};

enum {
    kConnectionFlags = 'flgs',
    kConnectionSyncEnable = 'sync',
    kConnectionSyncFlags = 'sycf',
    kConnectionSupportsAppleSense = 'asns',
    kConnectionSupportsLLDDCSense = 'lddc',
    kConnectionSupportsHLDDCSense = 'hddc',
    kConnectionEnable = 'enab',
    kConnectionCheckEnable = 'cena',
    kConnectionProbe = 'prob',
    kConnectionIgnore = 0x00696772,
    kConnectionChanged = 'chng',
    kConnectionPower = 'powr',
    kConnectionPostWake = 'pwak',
    kConnectionDisplayParameterCount = 'pcnt',
    kConnectionDisplayParameters = 'parm',
    kConnectionOverscan = 'oscn',
    kConnectionVideoBest = 'vbst',
    kConnectionRedGammaScale = 'rgsc',
    kConnectionGreenGammaScale = 'ggsc',
    kConnectionBlueGammaScale = 'bgsc',
    kConnectionGammaScale = 'gsc ',
    kConnectionFlushParameters = 'flus',
    kConnectionVBLMultiplier = 'vblm',
    kConnectionHandleDisplayPortEvent = 'dpir',
    kConnectionPanelTimingDisable = 'pnlt',
    kConnectionColorMode = 'cyuv',
    kConnectionColorModesSupported = 'colr',
    kConnectionColorDepthsSupported = ' bpc',
    kConnectionControllerDepthsSupported = 0x00677264,
    kConnectionControllerColorDepth = 0x00647064,
    kConnectionControllerDitherControl = 0x00676463,
    kConnectionDisplayFlags = 'dflg',
    kConnectionEnableAudio = 'aud ',
    kConnectionAudioStreaming = 'auds',
    kConnectionStartOfFrameTime = 'soft'
};

enum {
    kIOConnectionBuiltIn = 2048,
    kIOConnectionStereoSync = 32768
};

enum {
    kIOHSyncDisable = 1,
    kIOVSyncDisable = 2,
    kIOCSyncDisable = 4,
    kIONoSeparateSyncControl = 64,
    kIOTriStateSyncs = 128,
    kIOSyncOnBlue = 8,
    kIOSyncOnGreen = 16,
    kIOSyncOnRed = 32
};

enum {
    kIODPEventStart = 1,
    kIODPEventIdle = 2,
    kIODPEventForceRetrain = 3,
    kIODPEventRemoteControlCommandPending = 256,
    kIODPEventAutomatedTestRequest = 257,
    kIODPEventContentProtection = 258,
    kIODPEventMCCS = 259,
    kIODPEventSinkSpecific = 260
};

#define kIODisplayAttributesKey "IODisplayAttributes"
#define kIODisplaySupportsUnderscanKey "IODisplaySupportsUnderscan"
#define kIODisplaySupportsBasicAudioKey "IODisplaySupportsBasicAudio"
#define kIODisplaySupportsYCbCr444Key "IODisplaySupportsYCbCr444"
#define kIODisplaySupportsYCbCr422Key "IODisplaySupportsYCbCr422"
#define kIODisplaySelectedColorModeKey "cmod"

enum {
    kIODisplayColorMode = kConnectionColorMode
};

enum {
    kIODisplayRGBColorComponentBitsUnknown = 0,
    kIODisplayRGBColorComponentBits6 = 1,
    kIODisplayRGBColorComponentBits8 = 2,
    kIODisplayRGBColorComponentBits10 = 4,
    kIODisplayRGBColorComponentBits12 = 8,
    kIODisplayRGBColorComponentBits14 = 16,
    kIODisplayRGBColorComponentBits16 = 32,
    kIODisplayYCbCr444ColorComponentBitsUnknown = 0,
    kIODisplayYCbCr444ColorComponentBits6 = 256,
    kIODisplayYCbCr444ColorComponentBits8 = 512,
    kIODisplayYCbCr444ColorComponentBits10 = 1024,
    kIODisplayYCbCr444ColorComponentBits12 = 2048,
    kIODisplayYCbCr444ColorComponentBits14 = 4096,
    kIODisplayYCbCr444ColorComponentBits16 = 8192,
    kIODisplayYCbCr422ColorComponentBitsUnknown = 0,
    kIODisplayYCbCr422ColorComponentBits6 = 65536,
    kIODisplayYCbCr422ColorComponentBits8 = 131072,
    kIODisplayYCbCr422ColorComponentBits10 = 262144,
    kIODisplayYCbCr422ColorComponentBits12 = 524288,
    kIODisplayYCbCr422ColorComponentBits14 = 1048576,
    kIODisplayYCbCr422ColorComponentBits16 = 2097152
};

enum {
    kIODisplayDitherDisable = 0,
    kIODisplayDitherSpatial = 1,
    kIODisplayDitherTemporal = 2,
    kIODisplayDitherFrameRateControl = 4,
    kIODisplayDitherDefault = 128,
    kIODisplayDitherAll = 255,
    kIODisplayDitherRGBShift = 0,
    kIODisplayDitherYCbCr444Shift = 8,
    kIODisplayDitherYCbCr422Shift = 16
};

enum {
    kIODisplayNeedsCEAUnderscan = 1
};

enum {
    kIODisplayPowerStateOff = 0,
    kIODisplayPowerStateMinUsable = 1,
    kIODisplayPowerStateOn = 2
};

#define IO_DISPLAY_CAN_FILL 0x00000040
#define IO_DISPLAY_CAN_BLIT 0x00000020
#define IO_24BPP_TRANSFER_TABLE_SIZE 256
#define IO_15BPP_TRANSFER_TABLE_SIZE 256
#define IO_8BPP_TRANSFER_TABLE_SIZE 256
#define IO_12BPP_TRANSFER_TABLE_SIZE 256
#define IO_2BPP_TRANSFER_TABLE_SIZE 256
#define STDFB_BM256_TO_BM38_MAP_SIZE 256
#define STDFB_BM38_TO_BM256_MAP_SIZE 256
#define STDFB_4BPS_TO_5BPS_MAP_SIZE 16
#define STDFB_5BPS_TO_4BPS_MAP_SIZE 32

enum {
    kIOFBServerConnectType = 0,
    kIOFBSharedConnectType = 1,
    kIOGDiagnoseGTraceType = 11452,
    kIOGDiagnoseConnectType = 38744,
    kIODisplayAssertionConnectType = 61074
};

enum {
    kIOFBUserRequestProbe = 1
};

struct IOGPoint {
    SInt16 x;
    SInt16 y;
};
typedef struct IOGPoint IOGPoint;

struct IOGSize {
    SInt16 width;
    SInt16 height;
};
typedef struct IOGSize IOGSize;

struct IOGBounds {
    SInt16 minx;
    SInt16 maxx;
    SInt16 miny;
    SInt16 maxy;
};
typedef struct IOGBounds IOGBounds;

enum {
    kTransparentEncoding = 0,
    kInvertingEncoding
};

enum {
    kTransparentEncodingShift = (kTransparentEncoding << 1),
    kTransparentEncodedPixel = (1 << kTransparentEncodingShift),
    kInvertingEncodingShift = (kInvertingEncoding << 1),
    kInvertingEncodedPixel = (1 << kInvertingEncodingShift)
};

enum {
    kHardwareCursorDescriptorMajorVersion = 1,
    kHardwareCursorDescriptorMinorVersion = 0
};

struct IOHardwareCursorDescriptor {
    UInt16 majorVersion;
    UInt16 minorVersion;
    UInt32 height;
    UInt32 width;
    UInt32 bitDepth;
    UInt32 maskBitDepth;
    UInt32 numColors;
    UInt32 *colorEncodings;
    UInt32 flags;
    UInt32 supportedSpecialEncodings;
    UInt32 specialEncodings[16];
};
typedef struct IOHardwareCursorDescriptor IOHardwareCursorDescriptor;

enum {
    kHardwareCursorInfoMajorVersion = 1,
    kHardwareCursorInfoMinorVersion = 0
};

struct IOHardwareCursorInfo {
    UInt16 majorVersion;
    UInt16 minorVersion;
    UInt32 cursorHeight;
    UInt32 cursorWidth;
    IOColorEntry *colorMap;
    UInt8 *hardwareCursorData;
    UInt16 cursorHotSpotX;
    UInt16 cursorHotSpotY;
    UInt32 reserved[5];
};
typedef struct IOHardwareCursorInfo IOHardwareCursorInfo;

enum {
    kIOFBVBLInterruptType = 'vbl ',
    kIOFBHBLInterruptType = 'hbl ',
    kIOFBFrameInterruptType = 'fram',
    kIOFBConnectInterruptType = 'dci ',
    kIOFBChangedInterruptType = 'chng',
    kIOFBOfflineInterruptType = 'remv',
    kIOFBOnlineInterruptType = 'add ',
    kIOFBDisplayPortInterruptType = 'dpir',
    kIOFBDisplayPortLinkChangeInterruptType = 'dplk',
    kIOFBMCCSInterruptType = 'mccs',
    kIOFBWakeInterruptType = 'vwak'
};

enum {
    kIOTimingIDInvalid = 0,
    kIOTimingIDApple_FixedRateLCD = 42,
    kIOTimingIDApple_512x384_60hz = 130,
    kIOTimingIDApple_560x384_60hz = 135,
    kIOTimingIDApple_640x480_67hz = 140,
    kIOTimingIDApple_640x400_67hz = 145,
    kIOTimingIDVESA_640x480_60hz = 150,
    kIOTimingIDVESA_640x480_72hz = 152,
    kIOTimingIDVESA_640x480_75hz = 154,
    kIOTimingIDVESA_640x480_85hz = 158,
    kIOTimingIDGTF_640x480_120hz = 159,
    kIOTimingIDApple_640x870_75hz = 160,
    kIOTimingIDApple_640x818_75hz = 165,
    kIOTimingIDApple_832x624_75hz = 170,
    kIOTimingIDVESA_800x600_56hz = 180,
    kIOTimingIDVESA_800x600_60hz = 182,
    kIOTimingIDVESA_800x600_72hz = 184,
    kIOTimingIDVESA_800x600_75hz = 186,
    kIOTimingIDVESA_800x600_85hz = 188,
    kIOTimingIDVESA_1024x768_60hz = 190,
    kIOTimingIDVESA_1024x768_70hz = 200,
    kIOTimingIDVESA_1024x768_75hz = 204,
    kIOTimingIDVESA_1024x768_85hz = 208,
    kIOTimingIDApple_1024x768_75hz = 210,
    kIOTimingIDVESA_1152x864_75hz = 215,
    kIOTimingIDApple_1152x870_75hz = 220,
    kIOTimingIDAppleNTSC_ST = 230,
    kIOTimingIDAppleNTSC_FF = 232,
    kIOTimingIDAppleNTSC_STconv = 234,
    kIOTimingIDAppleNTSC_FFconv = 236,
    kIOTimingIDApplePAL_ST = 238,
    kIOTimingIDApplePAL_FF = 240,
    kIOTimingIDApplePAL_STconv = 242,
    kIOTimingIDApplePAL_FFconv = 244,
    kIOTimingIDVESA_1280x960_75hz = 250,
    kIOTimingIDVESA_1280x960_60hz = 252,
    kIOTimingIDVESA_1280x960_85hz = 254,
    kIOTimingIDVESA_1280x1024_60hz = 260,
    kIOTimingIDVESA_1280x1024_75hz = 262,
    kIOTimingIDVESA_1280x1024_85hz = 268,
    kIOTimingIDVESA_1600x1200_60hz = 280,
    kIOTimingIDVESA_1600x1200_65hz = 282,
    kIOTimingIDVESA_1600x1200_70hz = 284,
    kIOTimingIDVESA_1600x1200_75hz = 286,
    kIOTimingIDVESA_1600x1200_80hz = 288,
    kIOTimingIDVESA_1600x1200_85hz = 289,
    kIOTimingIDVESA_1792x1344_60hz = 296,
    kIOTimingIDVESA_1792x1344_75hz = 298,
    kIOTimingIDVESA_1856x1392_60hz = 300,
    kIOTimingIDVESA_1856x1392_75hz = 302,
    kIOTimingIDVESA_1920x1440_60hz = 304,
    kIOTimingIDVESA_1920x1440_75hz = 306,
    kIOTimingIDSMPTE240M_60hz = 400,
    kIOTimingIDFilmRate_48hz = 410,
    kIOTimingIDSony_1600x1024_76hz = 500,
    kIOTimingIDSony_1920x1080_60hz = 510,
    kIOTimingIDSony_1920x1080_72hz = 520,
    kIOTimingIDSony_1920x1200_76hz = 540,
    kIOTimingIDApple_0x0_0hz_Offline = 550,
    kIOTimingIDVESA_848x480_60hz = 570,
    kIOTimingIDVESA_1360x768_60hz = 590
};

#define kIOFramebufferInfoKey "IOFramebufferInformation"
#define kIOFBWidthKey "IOFBWidth"
#define kIOFBHeightKey "IOFBHeight"
#define kIOFBRefreshRateKey "IOFBRefreshRate"
#define kIOFBFlagsKey "IOFBFlags"
#define kIOFBBytesPerRowKey "IOFBBytesPerRow"
#define kIOFBBytesPerPlaneKey "IOFBBytesPerPlane"
#define kIOFBBitsPerPixelKey "IOFBBitsPerPixel"
#define kIOFBComponentCountKey "IOFBComponentCount"
#define kIOFBBitsPerComponentKey "IOFBBitsPerComponent"
#define kIOFBDetailedTimingsKey "IOFBDetailedTimings"
#define kIOFBTimingRangeKey "IOFBTimingRange"
#define kIOFBScalerInfoKey "IOFBScalerInfo"
#define kIOFBCursorInfoKey "IOFBCursorInfo"
#define kIOFBHDMIDongleROMKey "IOFBHDMIDongleROM"
#define kIOFBHostAccessFlagsKey "IOFBHostAccessFlags"
#define kIOFBMemorySizeKey "IOFBMemorySize"
#define kIOFBNeedsRefreshKey "IOFBNeedsRefresh"
#define kIOFBProbeOptionsKey "IOFBProbeOptions"
#define kIOFBGammaWidthKey "IOFBGammaWidth"
#define kIOFBGammaCountKey "IOFBGammaCount"
#define kIOFBCLUTDeferKey "IOFBCLUTDefer"
#define kIOFBDisplayPortConfigurationDataKey "dpcd-registers"
#define kIOHibernatePreviewActiveKey "IOHibernatePreviewActive"

enum {
    kIOHibernatePreviewActive = 1,
    kIOHibernatePreviewUpdates = 2
};

#define kIOHibernateEFIGfxStatusKey "IOHibernateEFIGfxStatus"
#define kIOFBAVSignalTypeKey "av-signal-type"

enum {
    kIOFBAVSignalTypeUnknown = 0,
    kIOFBAVSignalTypeVGA = 1,
    kIOFBAVSignalTypeDVI = 2,
    kIOFBAVSignalTypeHDMI = 8,
    kIOFBAVSignalTypeDP = 16
};

struct IOFBDPLinkConfig {
    uint16_t version;
    uint8_t bitRate;
    uint8_t __reservedA[1];
    uint16_t t1Time;
    uint16_t t2Time;
    uint16_t t3Time;
    uint8_t idlePatterns;
    uint8_t laneCount;
    uint8_t voltage;
    uint8_t preEmphasis;
    uint8_t downspread;
    uint8_t scrambler;
    uint8_t maxBitRate;
    uint8_t maxLaneCount;
    uint8_t maxDownspread;
    uint8_t __reservedB[9];
};
typedef struct IOFBDPLinkConfig IOFBDPLinkConfig;

enum {
    kIOFBBitRateRBR = 6,
    kIOFBBitRateHBR = 10,
    kIOFBBitRateHBR2 = 20
};

enum {
    kIOFBLinkVoltageLevel0 = 0,
    kIOFBLinkVoltageLevel1 = 1,
    kIOFBLinkVoltageLevel2 = 2,
    kIOFBLinkVoltageLevel3 = 3
};

enum {
    kIOFBLinkPreEmphasisLevel0 = 0,
    kIOFBLinkPreEmphasisLevel1 = 1,
    kIOFBLinkPreEmphasisLevel2 = 2,
    kIOFBLinkPreEmphasisLevel3 = 3
};

enum {
    kIOFBLinkDownspreadNone = 0,
    kIOFBLinkDownspreadMax = 1
};

enum {
    kIOFBLinkScramblerNormal = 0,
    kIOFBLinkScramblerAlternate = 1
};

#define kIOFBConfigKey "IOFBConfig"
#define kIOFBModesKey "IOFBModes"
#define kIOFBModeIDKey "ID"
#define kIOFBModeDMKey "DM"
#define kIOFBModeTMKey "TM"
#define kIOFBModeAIDKey "AID"
#define kIOFBModeDFKey "DF"
#define kIOFBModePIKey "PI"
#define kIODisplayEDIDKey "IODisplayEDID"
#define kIODisplayEDIDOriginalKey "IODisplayEDIDOriginal"
#define kIODisplayLocationKey "IODisplayLocation"
#define kIODisplayConnectFlagsKey "IODisplayConnectFlags"
#define kIODisplayHasBacklightKey "IODisplayHasBacklight"
#define kIODisplayIsDigitalKey "IODisplayIsDigital"
#define kDisplayBundleKey "DisplayBundle"
#define kAppleDisplayTypeKey "AppleDisplayType"
#define kAppleSenseKey "AppleSense"
#define kIODisplayMCCSVersionKey "IODisplayMCCSVersion"
#define kIODisplayTechnologyTypeKey "IODisplayTechnologyType"
#define kIODisplayUsageTimeKey "IODisplayUsageTime"
#define kIODisplayFirmwareLevelKey "IODisplayFirmwareLevel"

enum {
    kDisplayVendorIDUnknown = 'unkn',
    kDisplayProductIDGeneric = 1815
};

#define kDisplayVendorID "DisplayVendorID"
#define kDisplayProductID "DisplayProductID"
#define kDisplaySerialNumber "DisplaySerialNumber"
#define kDisplaySerialString "DisplaySerialString"
#define kDisplayWeekOfManufacture "DisplayWeekManufacture"
#define kDisplayYearOfManufacture "DisplayYearManufacture"
#define kDisplayProductName "DisplayProductName"
#define kDisplayWhitePointX "DisplayWhitePointX"
#define kDisplayWhitePointY "DisplayWhitePointY"
#define kDisplayRedPointX "DisplayRedPointX"
#define kDisplayRedPointY "DisplayRedPointY"
#define kDisplayGreenPointX "DisplayGreenPointX"
#define kDisplayGreenPointY "DisplayGreenPointY"
#define kDisplayBluePointX "DisplayBluePointX"
#define kDisplayBluePointY "DisplayBluePointY"
#define kDisplayWhiteGamma "DisplayWhiteGamma"
#define kDisplayRedGamma "DisplayRedGamma"
#define kDisplayGreenGamma "DisplayGreenGamma"
#define kDisplayBlueGamma "DisplayBlueGamma"
#define kDisplayGammaChannels "DisplayGammaChannels"
#define kDisplayGammaEntryCount "DisplayGammaEntryCount"
#define kDisplayGammaEntrySize "DisplayGammaEntrySize"
#define kDisplayGammaTable "DisplayGammaTable"
#define kDisplayBrightnessAffectsGamma "DisplayBrightnessAffectsGamma"
#define kDisplayViewAngleAffectsGamma "DisplayViewAngleAffectsGamma"
#define kDisplayCSProfile "DisplayCSProfile"
#define kDisplayHorizontalImageSize "DisplayHorizontalImageSize"
#define kDisplayVerticalImageSize "DisplayVerticalImageSize"
#define kDisplayFixedPixelFormat "DisplayFixedPixelFormat"

enum {
    kDisplaySubPixelLayoutUndefined = 0,
    kDisplaySubPixelLayoutRGB = 1,
    kDisplaySubPixelLayoutBGR = 2,
    kDisplaySubPixelLayoutQuadGBL = 3,
    kDisplaySubPixelLayoutQuadGBR = 4,
    kDisplaySubPixelConfigurationUndefined = 0,
    kDisplaySubPixelConfigurationDelta = 1,
    kDisplaySubPixelConfigurationStripe = 2,
    kDisplaySubPixelConfigurationStripeOffset = 3,
    kDisplaySubPixelConfigurationQuad = 4,
    kDisplaySubPixelShapeUndefined = 0,
    kDisplaySubPixelShapeRound = 1,
    kDisplaySubPixelShapeSquare = 2,
    kDisplaySubPixelShapeRectangular = 3,
    kDisplaySubPixelShapeOval = 4,
    kDisplaySubPixelShapeElliptical = 5
};

#define kDisplaySubPixelLayout "DisplaySubPixelLayout"
#define kDisplaySubPixelConfiguration "DisplaySubPixelConfiguration"
#define kDisplaySubPixelShape "DisplaySubPixelShape"
#define kIODisplayOverrideMatchingKey "IODisplayOverrideMatching"
#define kIODisplayParametersKey "IODisplayParameters"
#define kIODisplayGUIDKey "IODisplayGUID"
#define kIODisplayValueKey "value"
#define kIODisplayMinValueKey "min"
#define kIODisplayMaxValueKey "max"
#define kIODisplayBrightnessProbeKey "brightness-probe"
#define kIODisplayLinearBrightnessProbeKey "linear-brightness-probe"
#define kIODisplayBrightnessKey "brightness"
#define kIODisplayLinearBrightnessKey "linear-brightness"
#define kIODisplayUsableLinearBrightnessKey "usable-linear-brightness"
#define kIODisplayBrightnessFadeKey "brightness-fade"
#define kIODisplayContrastKey "contrast"
#define kIODisplayHorizontalPositionKey "horizontal-position"
#define kIODisplayHorizontalSizeKey "horizontal-size"
#define kIODisplayVerticalPositionKey "vertical-position"
#define kIODisplayVerticalSizeKey "vertical-size"
#define kIODisplayTrapezoidKey "trapezoid"
#define kIODisplayPincushionKey "pincushion"
#define kIODisplayParallelogramKey "parallelogram"
#define kIODisplayRotationKey "rotation"
#define kIODisplayTheatreModeKey "theatre-mode"
#define kIODisplayTheatreModeWindowKey "theatre-mode-window"
#define kIODisplayOverscanKey "oscn"
#define kIODisplayVideoBestKey "vbst"
#define kIODisplaySpeakerVolumeKey "speaker-volume"
#define kIODisplaySpeakerSelectKey "speaker-select"
#define kIODisplayMicrophoneVolumeKey "microphone-volume"
#define kIODisplayAmbientLightSensorKey "ambient-light-sensor"
#define kIODisplayAudioMuteAndScreenBlankKey "audio-mute-and-screen-blank"
#define kIODisplayAudioTrebleKey "audio-treble"
#define kIODisplayAudioBassKey "audio-bass"
#define kIODisplayAudioBalanceLRKey "audio-balance-LR"
#define kIODisplayAudioProcessorModeKey "audio-processor-mode"
#define kIODisplayPowerModeKey "power-mode"
#define kIODisplayManufacturerSpecificKey "manufacturer-specific"
#define kIODisplayPowerStateKey "dsyp"
#define kIODisplayControllerIDKey "IODisplayControllerID"
#define kIODisplayCapabilityStringKey "IODisplayCapabilityString"
#define kIODisplayRedGammaScaleKey "rgsc"
#define kIODisplayGreenGammaScaleKey "ggsc"
#define kIODisplayBlueGammaScaleKey "bgsc"
#define kIODisplayGammaScaleKey "gsc "
#define kIODisplayParametersCommitKey "commit"
#define kIODisplayParametersDefaultKey "defaults"
#define kIODisplayParametersFlushKey "flush"

#ifdef __cplusplus
}
#endif
