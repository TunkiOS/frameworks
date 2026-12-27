#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <sys/types.h>
#include <AvailabilityMacros.h>
#include <CoreServices/CoreServices.h>
#include <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    cmICCProfileVersion4 = 67108864,
    cmICCProfileVersion2 = 33554432,
    cmICCProfileVersion21 = 34603008,
    cmCS2ProfileVersion = cmICCProfileVersion2,
    cmCS1ProfileVersion = 256
};

enum {
    cmProfileMajorVersionMask = (int)4278190080U,
    cmCurrentProfileMajorVersion = 33554432
};

enum {
    cmMagicNumber = 'acsp'
};

enum {
    cmICCReservedFlagsMask = 65535,
    cmEmbeddedMask = 1,
    cmEmbeddedUseMask = 2,
    cmBlackPointCompensationMask = 4,
    cmCMSReservedFlagsMask = (int)4294901760U,
    cmQualityMask = 196608,
    cmInterpolationMask = 262144,
    cmGamutCheckingMask = 524288
};

enum {
    cmEmbeddedProfile = 0,
    cmEmbeddedUse = 1
};

enum {
    cmNormalMode = 0,
    cmDraftMode = 1,
    cmBestMode = 2
};

enum {
    cmBlackPointCompensation = 1
};

enum {
    cmReflectiveTransparentMask = 1,
    cmGlossyMatteMask = 2
};

enum {
    cmReflective = 0,
    cmGlossy = 1
};

enum {
    cmPerceptual = 0,
    cmRelativeColorimetric = 1,
    cmSaturation = 2,
    cmAbsoluteColorimetric = 3
};

enum {
    cmAsciiData = 0,
    cmBinaryData = 1
};

enum {
    cmPrtrDefaultScreens = 0,
    cmLinesPer = 1
};

enum {
    cmNumHeaderElements = 10
};

enum {
    cmAToB0Tag = 'A2B0',
    cmAToB1Tag = 'A2B1',
    cmAToB2Tag = 'A2B2',
    cmBlueColorantTag = 'bXYZ',
    cmBlueTRCTag = 'bTRC',
    cmBToA0Tag = 'B2A0',
    cmBToA1Tag = 'B2A1',
    cmBToA2Tag = 'B2A2',
    cmCalibrationDateTimeTag = 'calt',
    cmChromaticAdaptationTag = 'chad',
    cmCharTargetTag = 'targ',
    cmCopyrightTag = 'cprt',
    cmDeviceMfgDescTag = 'dmnd',
    cmDeviceModelDescTag = 'dmdd',
    cmGamutTag = 'gamt',
    cmGrayTRCTag = 'kTRC',
    cmGreenColorantTag = 'gXYZ',
    cmGreenTRCTag = 'gTRC',
    cmLuminanceTag = 'lumi',
    cmMeasurementTag = 'meas',
    cmMediaBlackPointTag = 'bkpt',
    cmMediaWhitePointTag = 'wtpt',
    cmNamedColorTag = 'ncol',
    cmNamedColor2Tag = 'ncl2',
    cmPreview0Tag = 'pre0',
    cmPreview1Tag = 'pre1',
    cmPreview2Tag = 'pre2',
    cmProfileDescriptionTag = 'desc',
    cmProfileSequenceDescTag = 'pseq',
    cmPS2CRD0Tag = 'psd0',
    cmPS2CRD1Tag = 'psd1',
    cmPS2CRD2Tag = 'psd2',
    cmPS2CRD3Tag = 'psd3',
    cmPS2CSATag = 'ps2s',
    cmPS2RenderingIntentTag = 'ps2i',
    cmRedColorantTag = 'rXYZ',
    cmRedTRCTag = 'rTRC',
    cmScreeningDescTag = 'scrd',
    cmScreeningTag = 'scrn',
    cmTechnologyTag = 'tech',
    cmUcrBgTag = 'bfd ',
    cmViewingConditionsDescTag = 'vued',
    cmViewingConditionsTag = 'view'
};

enum {
    cmPS2CRDVMSizeTag = 'psvm',
    cmVideoCardGammaTag = 'vcgt',
    cmMakeAndModelTag = 'mmod',
    cmProfileDescriptionMLTag = 'dscm',
    cmNativeDisplayInfoTag = 'ndin'
};

enum {
    cmSigCrdInfoType = 'crdi',
    cmSigCurveType = 'curv',
    cmSigDataType = 'data',
    cmSigDateTimeType = 'dtim',
    cmSigLut16Type = 'mft2',
    cmSigLut8Type = 'mft1',
    cmSigMeasurementType = 'meas',
    cmSigMultiFunctA2BType = 'mAB ',
    cmSigMultiFunctB2AType = 'mBA ',
    cmSigNamedColorType = 'ncol',
    cmSigNamedColor2Type = 'ncl2',
    cmSigParametricCurveType = 'para',
    cmSigProfileDescriptionType = 'desc',
    cmSigProfileSequenceDescType = 'pseq',
    cmSigScreeningType = 'scrn',
    cmSigS15Fixed16Type = 'sf32',
    cmSigSignatureType = 'sig ',
    cmSigTextType = 'text',
    cmSigU16Fixed16Type = 'uf32',
    cmSigU1Fixed15Type = 'uf16',
    cmSigUInt8Type = 'ui08',
    cmSigUInt16Type = 'ui16',
    cmSigUInt32Type = 'ui32',
    cmSigUInt64Type = 'ui64',
    cmSigUcrBgType = 'bfd ',
    cmSigUnicodeTextType = 'utxt',
    cmSigViewingConditionsType = 'view',
    cmSigXYZType = 'XYZ '
};

enum {
    cmSigPS2CRDVMSizeType = 'psvm',
    cmSigVideoCardGammaType = 'vcgt',
    cmSigMakeAndModelType = 'mmod',
    cmSigNativeDisplayInfoType = 'ndin',
    cmSigMultiLocalizedUniCodeType = 'mluc'
};

enum {
    cmTechnologyDigitalCamera = 'dcam',
    cmTechnologyFilmScanner = 'fscn',
    cmTechnologyReflectiveScanner = 'rscn',
    cmTechnologyInkJetPrinter = 'ijet',
    cmTechnologyThermalWaxPrinter = 'twax',
    cmTechnologyElectrophotographicPrinter = 'epho',
    cmTechnologyElectrostaticPrinter = 'esta',
    cmTechnologyDyeSublimationPrinter = 'dsub',
    cmTechnologyPhotographicPaperPrinter = 'rpho',
    cmTechnologyFilmWriter = 'fprn',
    cmTechnologyVideoMonitor = 'vidm',
    cmTechnologyVideoCamera = 'vidc',
    cmTechnologyProjectionTelevision = 'pjtv',
    cmTechnologyCRTDisplay = 'CRT ',
    cmTechnologyPMDisplay = 'PMD ',
    cmTechnologyAMDisplay = 'AMD ',
    cmTechnologyPhotoCD = 'KPCD',
    cmTechnologyPhotoImageSetter = 'imgs',
    cmTechnologyGravure = 'grav',
    cmTechnologyOffsetLithography = 'offs',
    cmTechnologySilkscreen = 'silk',
    cmTechnologyFlexography = 'flex'
};

enum {
    cmFlare0 = 0,
    cmFlare100 = 1
};

enum {
    cmGeometryUnknown = 0,
    cmGeometry045or450 = 1,
    cmGeometry0dord0 = 2
};

enum {
    cmStdobsUnknown = 0,
    cmStdobs1931TwoDegrees = 1,
    cmStdobs1964TenDegrees = 2
};

enum {
    cmIlluminantUnknown = 0,
    cmIlluminantD50 = 1,
    cmIlluminantD65 = 2,
    cmIlluminantD93 = 3,
    cmIlluminantF2 = 4,
    cmIlluminantD55 = 5,
    cmIlluminantA = 6,
    cmIlluminantEquiPower = 7,
    cmIlluminantF8 = 8
};

enum {
    cmSpotFunctionUnknown = 0,
    cmSpotFunctionDefault = 1,
    cmSpotFunctionRound = 2,
    cmSpotFunctionDiamond = 3,
    cmSpotFunctionEllipse = 4,
    cmSpotFunctionLine = 5,
    cmSpotFunctionSquare = 6,
    cmSpotFunctionCross = 7
};

enum {
    cmXYZData = 'XYZ ',
    cmLabData = 'Lab ',
    cmLuvData = 'Luv ',
    cmYCbCrData = 'YCbr',
    cmYxyData = 'Yxy ',
    cmRGBData = 'RGB ',
    cmSRGBData = 'sRGB',
    cmGrayData = 'GRAY',
    cmHSVData = 'HSV ',
    cmHLSData = 'HLS ',
    cmCMYKData = 'CMYK',
    cmCMYData = 'CMY ',
    cmMCH5Data = 'MCH5',
    cmMCH6Data = 'MCH6',
    cmMCH7Data = 'MCH7',
    cmMCH8Data = 'MCH8',
    cm3CLRData = '3CLR',
    cm4CLRData = '4CLR',
    cm5CLRData = '5CLR',
    cm6CLRData = '6CLR',
    cm7CLRData = '7CLR',
    cm8CLRData = '8CLR',
    cm9CLRData = '9CLR',
    cm10CLRData = 'ACLR',
    cm11CLRData = 'BCLR',
    cm12CLRData = 'CCLR',
    cm13CLRData = 'DCLR',
    cm14CLRData = 'ECLR',
    cm15CLRData = 'FCLR',
    cmNamedData = 'NAME'
};

enum {
    cmInputClass = 'scnr',
    cmDisplayClass = 'mntr',
    cmOutputClass = 'prtr',
    cmLinkClass = 'link',
    cmAbstractClass = 'abst',
    cmColorSpaceClass = 'spac',
    cmNamedColorClass = 'nmcl'
};

enum {
    cmMacintosh = 'APPL',
    cmMicrosoft = 'MSFT',
    cmSolaris = 'SUNW',
    cmSiliconGraphics = 'SGI ',
    cmTaligent = 'TGNT'
};

enum {
    cmParametricType0 = 0,
    cmParametricType1 = 1,
    cmParametricType2 = 2,
    cmParametricType3 = 3,
    cmParametricType4 = 4
};

enum {
    cmCS1ChromTag = 'chrm',
    cmCS1TRCTag = 'trc ',
    cmCS1NameTag = 'name',
    cmCS1CustTag = 'cust'
};

struct CMDateTime {
    UInt16 year;
    UInt16 month;
    UInt16 dayOfTheMonth;
    UInt16 hours;
    UInt16 minutes;
    UInt16 seconds;
};
typedef struct CMDateTime CMDateTime API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMFixedXYColor {
    Fixed x;
    Fixed y;
};
#pragma pack(pop)
typedef struct CMFixedXYColor CMFixedXYColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMFixedXYZColor {
    Fixed X;
    Fixed Y;
    Fixed Z;
};
#pragma pack(pop)
typedef struct CMFixedXYZColor CMFixedXYZColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef UInt16 CMXYZComponent;

struct CMXYZColor {
    CMXYZComponent X;
    CMXYZComponent Y;
    CMXYZComponent Z;
};
typedef struct CMXYZColor CMXYZColor;
typedef unsigned char CMProfileMD5[16] API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef CMProfileMD5 *CMProfileMD5Ptr API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CM2Header {
    UInt32 size;
    OSType CMMType;
    UInt32 profileVersion;
    OSType profileClass;
    OSType dataColorSpace;
    OSType profileConnectionSpace;
    CMDateTime dateTime;
    OSType CS2profileSignature;
    OSType platform;
    UInt32 flags;
    OSType deviceManufacturer;
    UInt32 deviceModel;
    UInt32 deviceAttributes[2];
    UInt32 renderingIntent;
    CMFixedXYZColor white;
    OSType creator;
    char reserved[44];
};
#pragma pack(pop)
typedef struct CM2Header CM2Header API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CM4Header {
    UInt32 size;
    OSType CMMType;
    UInt32 profileVersion;
    OSType profileClass;
    OSType dataColorSpace;
    OSType profileConnectionSpace;
    CMDateTime dateTime;
    OSType CS2profileSignature;
    OSType platform;
    UInt32 flags;
    OSType deviceManufacturer;
    UInt32 deviceModel;
    UInt32 deviceAttributes[2];
    UInt32 renderingIntent;
    CMFixedXYZColor white;
    OSType creator;
    CMProfileMD5 digest;
    char reserved[28];
};
#pragma pack(pop)
typedef struct CM4Header CM4Header API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMTagRecord {
    OSType tag;
    UInt32 elementOffset;
    UInt32 elementSize;
};
#pragma pack(pop)
typedef struct CMTagRecord CMTagRecord API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMTagElemTable {
    UInt32 count;
    CMTagRecord tagList[1];
};
#pragma pack(pop)
typedef struct CMTagElemTable CMTagElemTable API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CM2Profile {
    CM2Header header;
    CMTagElemTable tagTable;
    char elemData[1];
};
#pragma pack(pop)
typedef struct CM2Profile CM2Profile;
typedef struct CM2Profile *CM2ProfilePtr;
typedef struct CM2Profile **CM2ProfileHandle API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMAdaptationMatrixType {
    OSType typeDescriptor;
    UInt32 reserved;
    Fixed adaptationMatrix[9];
};
#pragma pack(pop)
typedef struct CMAdaptationMatrixType CMAdaptationMatrixType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMCurveType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 countValue;
    UInt16 data[1];
};
#pragma pack(pop)
typedef struct CMCurveType CMCurveType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMDataType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 dataFlag;
    char data[1];
};
#pragma pack(pop)
typedef struct CMDataType CMDataType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMDateTimeType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMDateTime dateTime;
};
#pragma pack(pop)
typedef struct CMDateTimeType CMDateTimeType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMLut16Type {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt8 inputChannels;
    UInt8 outputChannels;
    UInt8 gridPoints;
    UInt8 reserved2;
    Fixed matrix[3][3];
    UInt16 inputTableEntries;
    UInt16 outputTableEntries;
    UInt16 inputTable[1];
};
#pragma pack(pop)
typedef struct CMLut16Type CMLut16Type API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMLut8Type {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt8 inputChannels;
    UInt8 outputChannels;
    UInt8 gridPoints;
    UInt8 reserved2;
    Fixed matrix[3][3];
    UInt8 inputTable[1];
};
#pragma pack(pop)
typedef struct CMLut8Type CMLut8Type API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMultiFunctLutType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt8 inputChannels;
    UInt8 outputChannels;
    UInt16 reserved2;
    UInt32 offsetBcurves;
    UInt32 offsetMatrix;
    UInt32 offsetMcurves;
    UInt32 offsetCLUT;
    UInt32 offsetAcurves;
    UInt8 data[1];
};
#pragma pack(pop)
typedef struct CMMultiFunctLutType CMMultiFunctLutType;
typedef struct CMMultiFunctLutType CMMultiFunctLutA2BType;
typedef struct CMMultiFunctLutType CMMultiFunctLutB2AType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMultiFunctCLUTType {
    UInt8 gridPoints[16];
    UInt8 entrySize;
    UInt8 reserved[3];
    UInt8 data[2];
};
typedef struct CMMultiFunctCLUTType CMMultiFunctCLUTType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMeasurementType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 standardObserver;
    CMFixedXYZColor backingXYZ;
    UInt32 geometry;
    UInt32 flare;
    UInt32 illuminant;
};
#pragma pack(pop)
typedef struct CMMeasurementType CMMeasurementType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMNamedColorType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 vendorFlag;
    UInt32 count;
    UInt8 prefixName[1];
};
#pragma pack(pop)
typedef struct CMNamedColorType CMNamedColorType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMNamedColor2EntryType {
    UInt8 rootName[32];
    UInt16 PCSColorCoords[3];
    UInt16 DeviceColorCoords[1];
};
typedef struct CMNamedColor2EntryType CMNamedColor2EntryType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMNamedColor2Type {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 vendorFlag;
    UInt32 count;
    UInt32 deviceChannelCount;
    UInt8 prefixName[32];
    UInt8 suffixName[32];
    char data[1];
};
#pragma pack(pop)
typedef struct CMNamedColor2Type CMNamedColor2Type API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMNativeDisplayInfo {
    UInt32 dataSize;
    CMFixedXYColor redPhosphor;
    CMFixedXYColor greenPhosphor;
    CMFixedXYColor bluePhosphor;
    CMFixedXYColor whitePoint;
    Fixed redGammaValue;
    Fixed greenGammaValue;
    Fixed blueGammaValue;
    UInt16 gammaChannels;
    UInt16 gammaEntryCount;
    UInt16 gammaEntrySize;
    char gammaData[1];
};
#pragma pack(pop)
typedef struct CMNativeDisplayInfo CMNativeDisplayInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMNativeDisplayInfoType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMNativeDisplayInfo nativeDisplayInfo;
};
#pragma pack(pop)
typedef struct CMNativeDisplayInfoType CMNativeDisplayInfoType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMParametricCurveType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt16 functionType;
    UInt16 reserved2;
    Fixed value[1];
};
#pragma pack(pop)
typedef struct CMParametricCurveType CMParametricCurveType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMTextDescriptionType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 ASCIICount;
    UInt8 ASCIIName[2];
};
#pragma pack(pop)
typedef struct CMTextDescriptionType CMTextDescriptionType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMTextType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt8 text[1];
};
#pragma pack(pop)
typedef struct CMTextType CMTextType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUnicodeTextType {
    OSType typeDescriptor;
    UInt32 reserved;
    UniChar text[1];
};
#pragma pack(pop)
typedef struct CMUnicodeTextType CMUnicodeTextType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMScreeningChannelRec {
    Fixed frequency;
    Fixed angle;
    UInt32 spotFunction;
};
#pragma pack(pop)
typedef struct CMScreeningChannelRec CMScreeningChannelRec API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMScreeningType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 screeningFlag;
    UInt32 channelCount;
    CMScreeningChannelRec channelInfo[1];
};
#pragma pack(pop)
typedef struct CMScreeningType CMScreeningType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMSignatureType {
    OSType typeDescriptor;
    UInt32 reserved;
    OSType signature;
};
#pragma pack(pop)
typedef struct CMSignatureType CMSignatureType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMS15Fixed16ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    Fixed value[1];
};
#pragma pack(pop)
typedef struct CMS15Fixed16ArrayType CMS15Fixed16ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMU16Fixed16ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 value[1];
};
#pragma pack(pop)
typedef struct CMU16Fixed16ArrayType CMU16Fixed16ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUInt8ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt8 value[1];
};
#pragma pack(pop)
typedef struct CMUInt8ArrayType CMUInt8ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUInt16ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt16 value[1];
};
#pragma pack(pop)
typedef struct CMUInt16ArrayType CMUInt16ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUInt32ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 value[1];
};
#pragma pack(pop)
typedef struct CMUInt32ArrayType CMUInt32ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUInt64ArrayType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 value[1];
};
#pragma pack(pop)
typedef struct CMUInt64ArrayType CMUInt64ArrayType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMViewingConditionsType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMFixedXYZColor illuminant;
    CMFixedXYZColor surround;
    UInt32 stdIlluminant;
};
#pragma pack(pop)
typedef struct CMViewingConditionsType CMViewingConditionsType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMXYZType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMFixedXYZColor XYZ[1];
};
#pragma pack(pop)
typedef struct CMXYZType CMXYZType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMProfileSequenceDescType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 count;
    char data[1];
};
#pragma pack(pop)
typedef struct CMProfileSequenceDescType CMProfileSequenceDescType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMUcrBgType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 ucrCount;
    UInt16 ucrValues[1];
};
#pragma pack(pop)
typedef struct CMUcrBgType CMUcrBgType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMIntentCRDVMSize {
    UInt32 renderingIntent;
    UInt32 VMSize;
};
#pragma pack(pop)
typedef struct CMIntentCRDVMSize CMIntentCRDVMSize API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMPS2CRDVMSizeType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 count;
    CMIntentCRDVMSize intentCRD[1];
};
#pragma pack(pop)
typedef struct CMPS2CRDVMSizeType CMPS2CRDVMSizeType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmVideoCardGammaTableType = 0,
    cmVideoCardGammaFormulaType = 1
};

struct CMVideoCardGammaTable {
    UInt16 channels;
    UInt16 entryCount;
    UInt16 entrySize;
    char data[1];
};
typedef struct CMVideoCardGammaTable CMVideoCardGammaTable API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMVideoCardGammaFormula {
    Fixed redGamma;
    Fixed redMin;
    Fixed redMax;
    Fixed greenGamma;
    Fixed greenMin;
    Fixed greenMax;
    Fixed blueGamma;
    Fixed blueMin;
    Fixed blueMax;
};
#pragma pack(pop)
typedef struct CMVideoCardGammaFormula CMVideoCardGammaFormula API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMVideoCardGamma {
    UInt32 tagType;
    union {
        CMVideoCardGammaTable table;
        CMVideoCardGammaFormula formula;
    } u;
};
#pragma pack(pop)
typedef struct CMVideoCardGamma CMVideoCardGamma API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMVideoCardGammaType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMVideoCardGamma gamma;
};
#pragma pack(pop)
typedef struct CMVideoCardGammaType CMVideoCardGammaType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMakeAndModel {
    OSType manufacturer;
    UInt32 model;
    UInt32 serialNumber;
    UInt32 manufactureDate;
    UInt32 reserved1;
    UInt32 reserved2;
    UInt32 reserved3;
    UInt32 reserved4;
};
#pragma pack(pop)
typedef struct CMMakeAndModel CMMakeAndModel API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMakeAndModelType {
    OSType typeDescriptor;
    UInt32 reserved;
    CMMakeAndModel makeAndModel;
};
#pragma pack(pop)
typedef struct CMMakeAndModelType CMMakeAndModelType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMultiLocalizedUniCodeEntryRec {
    char languageCode[2];
    char regionCode[2];
    UInt32 textLength;
    UInt32 textOffset;
};
#pragma pack(pop)
typedef struct CMMultiLocalizedUniCodeEntryRec CMMultiLocalizedUniCodeEntryRec API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#pragma pack(push, 2)
struct CMMultiLocalizedUniCodeType {
    OSType typeDescriptor;
    UInt32 reserved;
    UInt32 entryCount;
    UInt32 entrySize;
};
#pragma pack(pop)
typedef struct CMMultiLocalizedUniCodeType CMMultiLocalizedUniCodeType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
struct OpaqueCMProfileRef;
typedef struct OpaqueCMProfileRef *CMProfileRef API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
struct OpaqueCMWorldRef;
typedef struct OpaqueCMWorldRef *CMWorldRef API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef UInt32 CMDisplayIDType API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef UInt32 CMChromaticAdaptation API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmUseDefaultChromaticAdaptation = 0,
    cmLinearChromaticAdaptation = 1,
    cmVonKriesChromaticAdaptation = 2,
    cmBradfordChromaticAdaptation = 3
};
typedef OSErr (*CMFlattenProcPtr)(SInt32, long *, void *, void *);
typedef CMFlattenProcPtr CMFlattenUPP;

#define CMBITMAPCALLBACKPROCPTR_DEFINED 1

typedef Boolean (*CMBitmapCallBackProcPtr)(SInt32, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef CMBitmapCallBackProcPtr CMBitmapCallBackUPP API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef Boolean (*CMConcatCallBackProcPtr)(SInt32, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef CMConcatCallBackProcPtr CMConcatCallBackUPP API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    kDefaultCMMSignature = 'appl'
};

enum {
    cmPS7bit = 1,
    cmPS8bit = 2
};

enum {
    cmOpenReadSpool = 1,
    cmOpenWriteSpool = 2,
    cmReadSpool = 3,
    cmWriteSpool = 4,
    cmCloseSpool = 5
};

enum {
    cmOpenReadAccess = 1,
    cmOpenWriteAccess = 2,
    cmReadAccess = 3,
    cmWriteAccess = 4,
    cmCloseAccess = 5,
    cmCreateNewAccess = 6,
    cmAbortWriteAccess = 7,
    cmBeginAccess = 8,
    cmEndAccess = 9
};

enum {
    cmInputUse = 'inpt',
    cmOutputUse = 'outp',
    cmDisplayUse = 'dply',
    cmProofUse = 'pruf'
};

#pragma pack(push, 2)
union CMAppleProfileHeader {
    CM2Header cm2;
    CM4Header cm4;
};
#pragma pack(pop)
typedef union CMAppleProfileHeader CMAppleProfileHeader API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMConcatProfileSet {
    UInt16 keyIndex;
    UInt16 count;
    CMProfileRef profileSet[1];
};
typedef struct CMConcatProfileSet CMConcatProfileSet API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct NCMConcatProfileSpec {
    UInt32 renderingIntent;
    UInt32 transformTag;
    CMProfileRef profile;
};
typedef struct NCMConcatProfileSpec NCMConcatProfileSpec API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct NCMConcatProfileSet {
    OSType cmm;
    UInt32 flags;
    UInt32 flagsMask;
    UInt32 profileCount;
    NCMConcatProfileSpec profileSpecs[1];
};
typedef struct NCMConcatProfileSet NCMConcatProfileSet API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    kNoTransform = 0,
    kUseAtoB = 1,
    kUseBtoA = 2,
    kUseBtoB = 3,
    kDeviceToPCS = kUseAtoB,
    kPCSToDevice = kUseBtoA,
    kPCSToPCS = kUseBtoB,
    kUseProfileIntent = (int)4294967295U
};

struct CMRGBColor {
    UInt16 red;
    UInt16 green;
    UInt16 blue;
};
typedef struct CMRGBColor CMRGBColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMCMYKColor {
    UInt16 cyan;
    UInt16 magenta;
    UInt16 yellow;
    UInt16 black;
};
typedef struct CMCMYKColor CMCMYKColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMCMYColor {
    UInt16 cyan;
    UInt16 magenta;
    UInt16 yellow;
};
typedef struct CMCMYColor CMCMYColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMHLSColor {
    UInt16 hue;
    UInt16 lightness;
    UInt16 saturation;
};
typedef struct CMHLSColor CMHLSColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMHSVColor {
    UInt16 hue;
    UInt16 saturation;
    UInt16 value;
};
typedef struct CMHSVColor CMHSVColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMLabColor {
    UInt16 L;
    UInt16 a;
    UInt16 b;
};
typedef struct CMLabColor CMLabColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMLuvColor {
    UInt16 L;
    UInt16 u;
    UInt16 v;
};
typedef struct CMLuvColor CMLuvColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMYxyColor {
    UInt16 capY;
    UInt16 x;
    UInt16 y;
};
typedef struct CMYxyColor CMYxyColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMGrayColor {
    UInt16 gray;
};
typedef struct CMGrayColor CMGrayColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMultichannel5Color {
    UInt8 components[5];
};
typedef struct CMMultichannel5Color CMMultichannel5Color API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMultichannel6Color {
    UInt8 components[6];
};
typedef struct CMMultichannel6Color CMMultichannel6Color API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMultichannel7Color {
    UInt8 components[7];
};
typedef struct CMMultichannel7Color CMMultichannel7Color API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMultichannel8Color {
    UInt8 components[8];
};
typedef struct CMMultichannel8Color CMMultichannel8Color API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMNamedColor {
    UInt32 namedColorIndex;
};
typedef struct CMNamedColor CMNamedColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

union CMColor {
    CMRGBColor rgb;
    CMHSVColor hsv;
    CMHLSColor hls;
    CMXYZColor XYZ;
    CMLabColor Lab;
    CMLuvColor Luv;
    CMYxyColor Yxy;
    CMCMYKColor cmyk;
    CMCMYColor cmy;
    CMGrayColor gray;
    CMMultichannel5Color mc5;
    CMMultichannel6Color mc6;
    CMMultichannel7Color mc7;
    CMMultichannel8Color mc8;
    CMNamedColor namedColor;
};
typedef union CMColor CMColor API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMMInfo {
    size_t dataSize;
    OSType CMMType;
    OSType CMMMfr;
    UInt32 CMMVersion;
    unsigned char ASCIIName[32];
    unsigned char ASCIIDesc[256];
    UniCharCount UniCodeNameCount;
    UniChar UniCodeName[32];
    UniCharCount UniCodeDescCount;
    UniChar UniCodeDesc[256];
};
typedef struct CMMInfo CMMInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmColorSpaceSpaceMask = 63,
    cmColorSpacePremulAlphaMask = 64,
    cmColorSpaceAlphaMask = 128,
    cmColorSpaceSpaceAndAlphaMask = 255,
    cmColorSpacePackingMask = 65280,
    cmColorSpaceEncodingMask = 983040,
    cmColorSpaceReservedMask = (int)4293918720U
};

enum {
    cmNoColorPacking = 0,
    cmWord5ColorPacking = 1280,
    cmWord565ColorPacking = 1536,
    cmLong8ColorPacking = 2048,
    cmLong10ColorPacking = 2560,
    cmAlphaFirstPacking = 4096,
    cmOneBitDirectPacking = 2816,
    cmAlphaLastPacking = 0,
    cm8_8ColorPacking = 10240,
    cm16_8ColorPacking = 8192,
    cm24_8ColorPacking = 8448,
    cm32_8ColorPacking = cmLong8ColorPacking,
    cm40_8ColorPacking = 8704,
    cm48_8ColorPacking = 8960,
    cm56_8ColorPacking = 9216,
    cm64_8ColorPacking = 9472,
    cm32_16ColorPacking = 9728,
    cm48_16ColorPacking = 10496,
    cm64_16ColorPacking = 10752,
    cm32_32ColorPacking = 9984,
    cmLittleEndianPacking = 16384,
    cmReverseChannelPacking = 32768
};

enum {
    cmSRGB16ChannelEncoding = 65536
};

enum {
    cmNoSpace = 0,
    cmRGBSpace = 1,
    cmCMYKSpace = 2,
    cmHSVSpace = 3,
    cmHLSSpace = 4,
    cmYXYSpace = 5,
    cmXYZSpace = 6,
    cmLUVSpace = 7,
    cmLABSpace = 8,
    cmReservedSpace1 = 9,
    cmGraySpace = 10,
    cmReservedSpace2 = 11,
    cmGamutResultSpace = 12,
    cmNamedIndexedSpace = 16,
    cmMCFiveSpace = 17,
    cmMCSixSpace = 18,
    cmMCSevenSpace = 19,
    cmMCEightSpace = 20,
    cmAlphaPmulSpace = 64,
    cmAlphaSpace = 128,
    cmRGBASpace = cmRGBSpace + cmAlphaSpace,
    cmGrayASpace = cmGraySpace + cmAlphaSpace,
    cmRGBAPmulSpace = cmRGBASpace + cmAlphaPmulSpace,
    cmGrayAPmulSpace = cmGrayASpace + cmAlphaPmulSpace
};

enum {
    cmGray8Space = cmGraySpace + cm8_8ColorPacking,
    cmGray16Space = cmGraySpace,
    cmGray16LSpace = cmGraySpace + cmLittleEndianPacking,
    cmGrayA16Space = cmGrayASpace + cm16_8ColorPacking,
    cmGrayA32Space = cmGrayASpace,
    cmGrayA32LSpace = cmGrayASpace + cmLittleEndianPacking,
    cmGrayA16PmulSpace = cmGrayAPmulSpace + cm16_8ColorPacking,
    cmGrayA32PmulSpace = cmGrayAPmulSpace,
    cmGrayA32LPmulSpace = cmGrayAPmulSpace + cmLittleEndianPacking,
    cmRGB16Space = cmRGBSpace + cmWord5ColorPacking,
    cmRGB16LSpace = cmRGBSpace + cmWord5ColorPacking + cmLittleEndianPacking,
    cmRGB565Space = cmRGBSpace + cmWord565ColorPacking,
    cmRGB565LSpace = cmRGBSpace + cmWord565ColorPacking + cmLittleEndianPacking,
    cmRGB24Space = cmRGBSpace + cm24_8ColorPacking,
    cmRGB32Space = cmRGBSpace + cm32_8ColorPacking,
    cmRGB48Space = cmRGBSpace + cm48_16ColorPacking,
    cmRGB48LSpace = cmRGBSpace + cm48_16ColorPacking + cmLittleEndianPacking,
    cmARGB32Space = cmRGBASpace + cm32_8ColorPacking + cmAlphaFirstPacking,
    cmARGB64Space = cmRGBASpace + cm64_16ColorPacking + cmAlphaFirstPacking,
    cmARGB64LSpace = cmRGBASpace + cm64_16ColorPacking + cmAlphaFirstPacking + cmLittleEndianPacking,
    cmRGBA32Space = cmRGBASpace + cm32_8ColorPacking + cmAlphaLastPacking,
    cmRGBA64Space = cmRGBASpace + cm64_16ColorPacking + cmAlphaLastPacking,
    cmRGBA64LSpace = cmRGBASpace + cm64_16ColorPacking + cmAlphaLastPacking + cmLittleEndianPacking,
    cmARGB32PmulSpace = cmRGBAPmulSpace + cm32_8ColorPacking + cmAlphaFirstPacking,
    cmARGB64PmulSpace = cmRGBAPmulSpace + cm64_16ColorPacking + cmAlphaFirstPacking,
    cmARGB64LPmulSpace = cmRGBAPmulSpace + cm64_16ColorPacking + cmAlphaFirstPacking + cmLittleEndianPacking,
    cmRGBA32PmulSpace = cmRGBAPmulSpace + cm32_8ColorPacking + cmAlphaLastPacking,
    cmRGBA64PmulSpace = cmRGBAPmulSpace + cm64_16ColorPacking + cmAlphaLastPacking,
    cmRGBA64LPmulSpace = cmRGBAPmulSpace + cm64_16ColorPacking + cmAlphaLastPacking + cmLittleEndianPacking,
    cmCMYK32Space = cmCMYKSpace + cm32_8ColorPacking,
    cmCMYK64Space = cmCMYKSpace + cm64_16ColorPacking,
    cmCMYK64LSpace = cmCMYKSpace + cm64_16ColorPacking + cmLittleEndianPacking,
    cmHSV32Space = cmHSVSpace + cmLong10ColorPacking,
    cmHLS32Space = cmHLSSpace + cmLong10ColorPacking,
    cmYXY32Space = cmYXYSpace + cmLong10ColorPacking,
    cmXYZ24Space = cmXYZSpace + cm24_8ColorPacking,
    cmXYZ32Space = cmXYZSpace + cmLong10ColorPacking,
    cmXYZ48Space = cmXYZSpace + cm48_16ColorPacking,
    cmXYZ48LSpace = cmXYZSpace + cm48_16ColorPacking + cmLittleEndianPacking,
    cmLUV32Space = cmLUVSpace + cmLong10ColorPacking,
    cmLAB24Space = cmLABSpace + cm24_8ColorPacking,
    cmLAB32Space = cmLABSpace + cmLong10ColorPacking,
    cmLAB48Space = cmLABSpace + cm48_16ColorPacking,
    cmLAB48LSpace = cmLABSpace + cm48_16ColorPacking + cmLittleEndianPacking,
    cmGamutResult1Space = cmOneBitDirectPacking + cmGamutResultSpace,
    cmNamedIndexed32Space = cm32_32ColorPacking + cmNamedIndexedSpace,
    cmNamedIndexed32LSpace = cm32_32ColorPacking + cmNamedIndexedSpace + cmLittleEndianPacking,
    cmMCFive8Space = cm40_8ColorPacking + cmMCFiveSpace,
    cmMCSix8Space = cm48_8ColorPacking + cmMCSixSpace,
    cmMCSeven8Space = cm56_8ColorPacking + cmMCSevenSpace,
    cmMCEight8Space = cm64_8ColorPacking + cmMCEightSpace
};
typedef UInt32 CMBitmapColorSpace API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMBitmap {
    char *image;
    size_t width;
    size_t height;
    size_t rowBytes;
    size_t pixelSize;
    CMBitmapColorSpace space;
    UInt32 user1;
    UInt32 user2;
};
typedef struct CMBitmap CMBitmap API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    CS_MAX_PATH = 1024
};

enum {
    cmNoProfileBase = 0,
    cmPathBasedProfile = 5,
    cmBufferBasedProfile = 6
};

struct CMHandleLocation {
    Handle h;
};
typedef struct CMHandleLocation CMHandleLocation API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMPathLocation {
    char path[1024];
};
typedef struct CMPathLocation CMPathLocation API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMBufferLocation {
    void *buffer;
    UInt32 size;
};
typedef struct CMBufferLocation CMBufferLocation API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

union CMProfLoc {
    CMHandleLocation handleLoc;
    CMPathLocation pathLoc;
    CMBufferLocation bufferLoc;
};
typedef union CMProfLoc CMProfLoc API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMProfileLocation {
    short locType;
    CMProfLoc u;
};
typedef struct CMProfileLocation CMProfileLocation API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmOriginalProfileLocationSize = 72,
    cmCurrentProfileLocationSize = sizeof(CMProfileLocation)
};

enum {
    cmProfileIterateDataVersion1 = 65536,
    cmProfileIterateDataVersion2 = 131072,
    cmProfileIterateDataVersion3 = 196608,
    cmProfileIterateDataVersion4 = 262144
};

struct CMProfileIterateData {
    UInt32 dataVersion;
    CM2Header header;
    ScriptCode code;
    Str255 name;
    CMProfileLocation location;
    UniCharCount uniCodeNameCount;
    UniChar *uniCodeName;
    unsigned char *asciiName;
    CMMakeAndModel *makeAndModel;
    CMProfileMD5 *digest;
};
typedef struct CMProfileIterateData CMProfileIterateData API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef OSErr (*CMProfileIterateProcPtr)(CMProfileIterateData *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef CMProfileIterateProcPtr CMProfileIterateUPP API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef OSErr (*CMMIterateProcPtr)(CMMInfo *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef CMMIterateProcPtr CMMIterateUPP API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef void (*CMLabToLabProcPtr)(float *, float *, float *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#define kCMPrefsChangedNotification CFSTR("AppleColorSyncPreferencesChangedNotification")

enum CMFloatBitmapFlags {
    kCMFloatBitmapFlagsNone = 0,
    kCMFloatBitmapFlagsAlpha = 1,
    kCMFloatBitmapFlagsAlphaPremul = 2,
    kCMFloatBitmapFlagsRangeClipped = 4
};
typedef enum CMFloatBitmapFlags CMFloatBitmapFlags;

struct CMFloatBitmap {
    unsigned long version;
    float *buffers[16];
    size_t height;
    size_t width;
    ptrdiff_t rowStride;
    ptrdiff_t colStride;
    OSType space;
    CMFloatBitmapFlags flags;
};
typedef struct CMFloatBitmap CMFloatBitmap API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmDeviceInfoVersion1 = 65536,
    cmDeviceProfileInfoVersion1 = 65536,
    cmDeviceProfileInfoVersion2 = 131072
};

enum {
    cmCurrentDeviceInfoVersion = cmDeviceInfoVersion1,
    cmCurrentProfileInfoVersion = cmDeviceProfileInfoVersion1
};

enum {
    cmDefaultDeviceID = 0,
    cmDefaultProfileID = 0
};

enum {
    cmDeviceStateDefault = 0,
    cmDeviceStateOffline = 1,
    cmDeviceStateBusy = 2,
    cmDeviceStateForceNotify = (int)2147483648U,
    cmDeviceStateDeviceRsvdBits = 16711680,
    cmDeviceStateAppleRsvdBits = (int)4278255615U
};

enum {
    cmIterateFactoryDeviceProfiles = 1,
    cmIterateCustomDeviceProfiles = 2,
    cmIterateCurrentDeviceProfiles = 3,
    cmIterateAllDeviceProfiles = 4,
    cmIterateDeviceProfilesMask = 15
};

enum {
    cmDeviceDBNotFoundErr = -4227,
    cmDeviceAlreadyRegistered = -4228,
    cmDeviceNotRegistered = -4229,
    cmDeviceProfilesNotFound = -4230,
    cmInternalCFErr = -4231,
    cmPrefsSynchError = -4232
};

#define kCMDeviceRegisteredNotification CFSTR("CMDeviceRegisteredNotification")
#define kCMDeviceUnregisteredNotification CFSTR("CMDeviceUnregisteredNotification")
#define kCMDeviceOnlineNotification CFSTR("CMDeviceOnlineNotification")
#define kCMDeviceOfflineNotification CFSTR("CMDeviceOfflineNotification")
#define kCMDeviceStateNotification CFSTR("CMDeviceStateNotification")
#define kCMDefaultDeviceNotification CFSTR("CMDefaultDeviceNotification")
#define kCMDeviceProfilesNotification CFSTR("CMDeviceProfilesNotification")
#define kCMDefaultDeviceProfileNotification CFSTR("CMDefaultDeviceProfileNotification")
#define kCMDisplayDeviceProfilesNotification CFSTR("CMDisplayDeviceProfilesNotification")

typedef UInt32 CMDeviceState API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef UInt32 CMDeviceID API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef UInt32 CMDeviceProfileID API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

enum {
    cmScannerDeviceClass = 'scnr',
    cmCameraDeviceClass = 'cmra',
    cmDisplayDeviceClass = 'mntr',
    cmPrinterDeviceClass = 'prtr',
    cmProofDeviceClass = 'pruf'
};
typedef OSType CMDeviceClass;

struct CMDeviceScope {
    CFStringRef deviceUser;
    CFStringRef deviceHost;
};
typedef struct CMDeviceScope CMDeviceScope;
typedef struct CMDeviceScope CMDeviceProfileScope API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMDeviceInfo {
    UInt32 dataVersion;
    CMDeviceClass deviceClass;
    CMDeviceID deviceID;
    CMDeviceScope deviceScope;
    CMDeviceState deviceState;
    CMDeviceProfileID defaultProfileID;
    CFDictionaryRef *deviceName;
    UInt32 profileCount;
    UInt32 reserved;
};
typedef struct CMDeviceInfo CMDeviceInfo;
typedef struct CMDeviceInfo *CMDeviceInfoPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMDeviceProfileInfo {
    UInt32 dataVersion;
    CMDeviceProfileID profileID;
    CMProfileLocation profileLoc;
    CFDictionaryRef profileName;
    UInt32 reserved;
};
typedef struct CMDeviceProfileInfo CMDeviceProfileInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct NCMDeviceProfileInfo {
    UInt32 dataVersion;
    CMDeviceProfileID profileID;
    CMProfileLocation profileLoc;
    CFDictionaryRef profileName;
    CMDeviceProfileScope profileScope;
    UInt32 reserved;
};
typedef struct NCMDeviceProfileInfo NCMDeviceProfileInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

struct CMDeviceProfileArray {
    UInt32 profileCount;
    CMDeviceProfileInfo profiles[1];
};
typedef struct CMDeviceProfileArray CMDeviceProfileArray;
typedef struct CMDeviceProfileArray *CMDeviceProfileArrayPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef OSErr (*CMIterateDeviceInfoProcPtr)(const CMDeviceInfo *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
typedef OSErr (*CMIterateDeviceProfileProcPtr)(const CMDeviceInfo *, const NCMDeviceProfileInfo *, void *) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));

#ifdef __cplusplus
}
#endif
