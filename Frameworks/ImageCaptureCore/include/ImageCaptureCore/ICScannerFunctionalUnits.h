#pragma once
#include <os/availability.h>
#import <ImageCaptureCore/ImageCapturePlatform.h>
#import <ImageCaptureCore/ImageCaptureConstants.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ICScannerFunctionalUnitType : NSUInteger;
typedef enum ICScannerFunctionalUnitType ICScannerFunctionalUnitType;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFunctionalUnitType : NSUInteger {
    ICScannerFunctionalUnitTypeFlatbed = 0,
    ICScannerFunctionalUnitTypePositiveTransparency = 1,
    ICScannerFunctionalUnitTypeNegativeTransparency = 2,
    ICScannerFunctionalUnitTypeDocumentFeeder = 3
};
enum __attribute__((enum_extensibility(open))) ICScannerMeasurementUnit : NSUInteger;
typedef enum ICScannerMeasurementUnit ICScannerMeasurementUnit;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerMeasurementUnit : NSUInteger {
    ICScannerMeasurementUnitInches = 0,
    ICScannerMeasurementUnitCentimeters = 1,
    ICScannerMeasurementUnitPicas = 2,
    ICScannerMeasurementUnitPoints = 3,
    ICScannerMeasurementUnitTwips = 4,
    ICScannerMeasurementUnitPixels = 5
};
enum __attribute__((enum_extensibility(open))) ICScannerBitDepth : NSUInteger;
typedef enum ICScannerBitDepth ICScannerBitDepth;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerBitDepth : NSUInteger {
    ICScannerBitDepth1Bit = 1,
    ICScannerBitDepth8Bits = 8,
    ICScannerBitDepth16Bits = 16
};
enum __attribute__((enum_extensibility(open))) ICScannerColorDataFormatType : NSUInteger;
typedef enum ICScannerColorDataFormatType ICScannerColorDataFormatType;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerColorDataFormatType : NSUInteger {
    ICScannerColorDataFormatTypeChunky = 0,
    ICScannerColorDataFormatTypePlanar = 1
};
enum __attribute__((enum_extensibility(open))) ICScannerPixelDataType : NSUInteger;
typedef enum ICScannerPixelDataType ICScannerPixelDataType;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerPixelDataType : NSUInteger {
    ICScannerPixelDataTypeBW = 0,
    ICScannerPixelDataTypeGray = 1,
    ICScannerPixelDataTypeRGB = 2,
    ICScannerPixelDataTypePalette = 3,
    ICScannerPixelDataTypeCMY = 4,
    ICScannerPixelDataTypeCMYK = 5,
    ICScannerPixelDataTypeYUV = 6,
    ICScannerPixelDataTypeYUVK = 7,
    ICScannerPixelDataTypeCIEXYZ = 8
};
enum __attribute__((enum_extensibility(open))) ICScannerDocumentType : NSUInteger;
typedef enum ICScannerDocumentType ICScannerDocumentType;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerDocumentType : NSUInteger {
    ICScannerDocumentTypeDefault = 0,
    ICScannerDocumentTypeA4 = 1,
    ICScannerDocumentTypeB5 = 2,
    ICScannerDocumentTypeUSLetter = 3,
    ICScannerDocumentTypeUSLegal = 4,
    ICScannerDocumentTypeA5 = 5,
    ICScannerDocumentTypeISOB4 = 6,
    ICScannerDocumentTypeISOB6 = 7,
    ICScannerDocumentTypeUSLedger = 9,
    ICScannerDocumentTypeUSExecutive = 10,
    ICScannerDocumentTypeA3 = 11,
    ICScannerDocumentTypeISOB3 = 12,
    ICScannerDocumentTypeA6 = 13,
    ICScannerDocumentTypeC4 = 14,
    ICScannerDocumentTypeC5 = 15,
    ICScannerDocumentTypeC6 = 16,
    ICScannerDocumentType4A0 = 17,
    ICScannerDocumentType2A0 = 18,
    ICScannerDocumentTypeA0 = 19,
    ICScannerDocumentTypeA1 = 20,
    ICScannerDocumentTypeA2 = 21,
    ICScannerDocumentTypeA7 = 22,
    ICScannerDocumentTypeA8 = 23,
    ICScannerDocumentTypeA9 = 24,
    ICScannerDocumentType10 = 25,
    ICScannerDocumentTypeISOB0 = 26,
    ICScannerDocumentTypeISOB1 = 27,
    ICScannerDocumentTypeISOB2 = 28,
    ICScannerDocumentTypeISOB5 = 29,
    ICScannerDocumentTypeISOB7 = 30,
    ICScannerDocumentTypeISOB8 = 31,
    ICScannerDocumentTypeISOB9 = 32,
    ICScannerDocumentTypeISOB10 = 33,
    ICScannerDocumentTypeJISB0 = 34,
    ICScannerDocumentTypeJISB1 = 35,
    ICScannerDocumentTypeJISB2 = 36,
    ICScannerDocumentTypeJISB3 = 37,
    ICScannerDocumentTypeJISB4 = 38,
    ICScannerDocumentTypeJISB6 = 39,
    ICScannerDocumentTypeJISB7 = 40,
    ICScannerDocumentTypeJISB8 = 41,
    ICScannerDocumentTypeJISB9 = 42,
    ICScannerDocumentTypeJISB10 = 43,
    ICScannerDocumentTypeC0 = 44,
    ICScannerDocumentTypeC1 = 45,
    ICScannerDocumentTypeC2 = 46,
    ICScannerDocumentTypeC3 = 47,
    ICScannerDocumentTypeC7 = 48,
    ICScannerDocumentTypeC8 = 49,
    ICScannerDocumentTypeC9 = 50,
    ICScannerDocumentTypeC10 = 51,
    ICScannerDocumentTypeUSStatement = 52,
    ICScannerDocumentTypeBusinessCard = 53,
    ICScannerDocumentTypeE = 60,
    ICScannerDocumentType3R = 61,
    ICScannerDocumentType4R = 62,
    ICScannerDocumentType5R = 63,
    ICScannerDocumentType6R = 64,
    ICScannerDocumentType8R = 65,
    ICScannerDocumentTypeS8R = 66,
    ICScannerDocumentType10R = 67,
    ICScannerDocumentTypeS10R = 68,
    ICScannerDocumentType11R = 69,
    ICScannerDocumentType12R = 70,
    ICScannerDocumentTypeS12R = 71,
    ICScannerDocumentType110 = 72,
    ICScannerDocumentTypeAPSH = 73,
    ICScannerDocumentTypeAPSC = 74,
    ICScannerDocumentTypeAPSP = 75,
    ICScannerDocumentType135 = 76,
    ICScannerDocumentTypeMF = 77,
    ICScannerDocumentTypeLF = 78
};
enum __attribute__((enum_extensibility(open))) ICScannerFunctionalUnitState : NSUInteger;
typedef enum ICScannerFunctionalUnitState ICScannerFunctionalUnitState;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFunctionalUnitState : NSUInteger {
    ICScannerFunctionalUnitStateReady = (1 << 0),
    ICScannerFunctionalUnitStateScanInProgress = (1 << 1),
    ICScannerFunctionalUnitStateOverviewScanInProgress = (1 << 2)
};
enum __attribute__((enum_extensibility(open))) ICScannerFeatureType : NSUInteger;
typedef enum ICScannerFeatureType ICScannerFeatureType;

enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFeatureType : NSUInteger {
    ICScannerFeatureTypeEnumeration = 0,
    ICScannerFeatureTypeRange = 1,
    ICScannerFeatureTypeBoolean = 2,
    ICScannerFeatureTypeTemplate = 3
};

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeature : NSObject {
@private
    id _sfProps;
}
@property (readonly) ICScannerFeatureType type;
@property (readonly, nullable) NSString *internalName;
@property (readonly, nullable) NSString *humanReadableName;
@property (readonly, nullable) NSString *tooltip;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureEnumeration : ICScannerFeature {
@private
    id _evProps;
}
@property (assign) id _Nonnull currentValue;
@property (readonly) id _Nonnull defaultValue;
@property (readonly) NSArray<NSNumber *> * _Nonnull values;
@property (readonly) NSArray<NSString *> * _Nonnull menuItemLabels;
@property (readonly) NSArray<NSString *> * _Nonnull menuItemLabelsTooltips;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureRange : ICScannerFeature {
@private
    id _rvProps;
}
@property (assign) CGFloat currentValue;
@property (readonly) CGFloat defaultValue;
@property (readonly) CGFloat minValue;
@property (readonly) CGFloat maxValue;
@property (readonly) CGFloat stepSize;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureBoolean : ICScannerFeature {
@private
    id _bvProps;
}
@property (readwrite) BOOL value;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureTemplate : ICScannerFeature {
@private
    id _tvProps;
}
@property (readonly) NSArray<NSMutableArray *> * _Nonnull targets;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnit : NSObject {
@private
    id _fuProps;
}
@property (readonly) ICScannerFunctionalUnitType type;
@property (readwrite) ICScannerPixelDataType pixelDataType;
@property (readonly) NSIndexSet * _Nonnull supportedBitDepths;
@property (readwrite) ICScannerBitDepth bitDepth;
@property (readonly) NSIndexSet * _Nonnull supportedMeasurementUnits;
@property (readwrite) ICScannerMeasurementUnit measurementUnit;
@property (readonly) NSIndexSet * _Nonnull supportedResolutions;
@property (readonly) NSIndexSet * _Nonnull preferredResolutions;
@property (readwrite) NSUInteger resolution;
@property (readonly) NSUInteger nativeXResolution;
@property (readonly) NSUInteger nativeYResolution;
@property (readonly) NSIndexSet * _Nonnull supportedScaleFactors;
@property (readonly) NSIndexSet * _Nonnull preferredScaleFactors;
@property (readwrite) NSUInteger scaleFactor;
@property (readonly) NSArray<ICScannerFeatureTemplate *> * _Nonnull templates;
@property (readonly, nullable) NSArray<ICScannerFeature *> *vendorFeatures;
@property (readonly) NSSize physicalSize;
@property (readwrite) NSRect scanArea;
@property (readwrite) ICEXIFOrientationType scanAreaOrientation;
@property (readonly) BOOL acceptsThresholdForBlackAndWhiteScanning;
@property (readwrite) BOOL usesThresholdForBlackAndWhiteScanning;
@property (readonly) unsigned char defaultThresholdForBlackAndWhiteScanning;
@property (readwrite) unsigned char thresholdForBlackAndWhiteScanning;
@property (readonly) ICScannerFunctionalUnitState state;
@property (readonly) BOOL scanInProgress;
@property (readonly) CGFloat scanProgressPercentDone;
@property (readonly) BOOL canPerformOverviewScan;
@property (readonly) BOOL overviewScanInProgress;
@property (readonly, nullable) CGImageRef overviewImage;
@property (readwrite) NSUInteger overviewResolution;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitFlatbed : ICScannerFunctionalUnit {
@private
    id _fbProps;
}
@property (readonly, nonnull) NSIndexSet *supportedDocumentTypes;
@property (readwrite) ICScannerDocumentType documentType;
@property (readonly) NSSize documentSize;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitPositiveTransparency : ICScannerFunctionalUnit {
@private
    id _ptrProps;
}
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
@property (readwrite) ICScannerDocumentType documentType;
@property (readonly) NSSize documentSize;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitNegativeTransparency : ICScannerFunctionalUnit {
@private
    id _ntrProps;
}
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
@property (readwrite) ICScannerDocumentType documentType;
@property (readonly) NSSize documentSize;
@end

API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitDocumentFeeder : ICScannerFunctionalUnit {
@private
    id _dfProps;
}
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
@property (readwrite) ICScannerDocumentType documentType;
@property (readonly) NSSize documentSize;
@property (readonly) BOOL supportsDuplexScanning;
@property (readwrite) BOOL duplexScanningEnabled;
@property (readonly) BOOL documentLoaded;
@property (readwrite) ICEXIFOrientationType oddPageOrientation;
@property (readwrite) ICEXIFOrientationType evenPageOrientation;
@property (readonly) BOOL reverseFeederPageOrder;
@end

#ifdef __cplusplus
}
#endif
