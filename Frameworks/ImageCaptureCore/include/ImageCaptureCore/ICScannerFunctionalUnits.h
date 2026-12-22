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

/// What a part of a scanner is for.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFunctionalUnitType : NSUInteger {
    /// Something flat on the glass.
    ICScannerFunctionalUnitTypeFlatbed = 0,
    /// Slides.
    ICScannerFunctionalUnitTypePositiveTransparency = 1,
    /// Negatives.
    ICScannerFunctionalUnitTypeNegativeTransparency = 2,
    /// A stack of sheets.
    ICScannerFunctionalUnitTypeDocumentFeeder = 3
};
enum __attribute__((enum_extensibility(open))) ICScannerMeasurementUnit : NSUInteger;
typedef enum ICScannerMeasurementUnit ICScannerMeasurementUnit;

/// What sizes are measured in.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerMeasurementUnit : NSUInteger {
    /// Inches.
    ICScannerMeasurementUnitInches = 0,
    /// Centimeters.
    ICScannerMeasurementUnitCentimeters = 1,
    /// Sixths of an inch.
    ICScannerMeasurementUnitPicas = 2,
    /// Parts of an inch, of which there are 72.
    ICScannerMeasurementUnitPoints = 3,
    /// Parts of an inch, of which there are 1440.
    ICScannerMeasurementUnitTwips = 4,
    /// Pixels.
    ICScannerMeasurementUnitPixels = 5
};
enum __attribute__((enum_extensibility(open))) ICScannerBitDepth : NSUInteger;
typedef enum ICScannerBitDepth ICScannerBitDepth;

/// How many bits each part of a color takes.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerBitDepth : NSUInteger {
    /// One.
    ICScannerBitDepth1Bit = 1,
    /// Eight.
    ICScannerBitDepth8Bits = 8,
    /// Sixteen.
    ICScannerBitDepth16Bits = 16
};
enum __attribute__((enum_extensibility(open))) ICScannerColorDataFormatType : NSUInteger;
typedef enum ICScannerColorDataFormatType ICScannerColorDataFormatType;

/// How colors are laid out.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerColorDataFormatType : NSUInteger {
    /// Pixel by pixel.
    ICScannerColorDataFormatTypeChunky = 0,
    /// Each part of the color by itself.
    ICScannerColorDataFormatTypePlanar = 1
};
enum __attribute__((enum_extensibility(open))) ICScannerPixelDataType : NSUInteger;
typedef enum ICScannerPixelDataType ICScannerPixelDataType;

/// What colors are made of.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerPixelDataType : NSUInteger {
    /// Black or white.
    ICScannerPixelDataTypeBW = 0,
    /// Gray.
    ICScannerPixelDataTypeGray = 1,
    /// Red, green and blue.
    ICScannerPixelDataTypeRGB = 2,
    /// Numbers of a list of colors.
    ICScannerPixelDataTypePalette = 3,
    /// Cyan, magenta and yellow.
    ICScannerPixelDataTypeCMY = 4,
    /// Cyan, magenta, yellow and black.
    ICScannerPixelDataTypeCMYK = 5,
    /// Brightness and two differences.
    ICScannerPixelDataTypeYUV = 6,
    /// Brightness, two differences and black.
    ICScannerPixelDataTypeYUVK = 7,
    /// The CIE's X, Y and Z.
    ICScannerPixelDataTypeCIEXYZ = 8
};
enum __attribute__((enum_extensibility(open))) ICScannerDocumentType : NSUInteger;
typedef enum ICScannerDocumentType ICScannerDocumentType;

/// A size of paper or film.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerDocumentType : NSUInteger {
    /// The usual one.
    ICScannerDocumentTypeDefault = 0,
    /// ISO A4.
    ICScannerDocumentTypeA4 = 1,
    /// JIS B5, as it is used in Japan.
    ICScannerDocumentTypeB5 = 2,
    /// US letter.
    ICScannerDocumentTypeUSLetter = 3,
    /// US legal.
    ICScannerDocumentTypeUSLegal = 4,
    /// ISO A5.
    ICScannerDocumentTypeA5 = 5,
    /// ISO B4.
    ICScannerDocumentTypeISOB4 = 6,
    /// ISO B6.
    ICScannerDocumentTypeISOB6 = 7,
    /// US ledger.
    ICScannerDocumentTypeUSLedger = 9,
    /// US executive.
    ICScannerDocumentTypeUSExecutive = 10,
    /// ISO A3.
    ICScannerDocumentTypeA3 = 11,
    /// ISO B3.
    ICScannerDocumentTypeISOB3 = 12,
    /// ISO A6.
    ICScannerDocumentTypeA6 = 13,
    /// ISO C4.
    ICScannerDocumentTypeC4 = 14,
    /// ISO C5.
    ICScannerDocumentTypeC5 = 15,
    /// ISO C6.
    ICScannerDocumentTypeC6 = 16,
    /// DIN 4A0.
    ICScannerDocumentType4A0 = 17,
    /// DIN 2A0.
    ICScannerDocumentType2A0 = 18,
    /// ISO A0.
    ICScannerDocumentTypeA0 = 19,
    /// ISO A1.
    ICScannerDocumentTypeA1 = 20,
    /// ISO A2.
    ICScannerDocumentTypeA2 = 21,
    /// ISO A7.
    ICScannerDocumentTypeA7 = 22,
    /// ISO A8.
    ICScannerDocumentTypeA8 = 23,
    /// ISO A9.
    ICScannerDocumentTypeA9 = 24,
    /// ISO A10.
    ICScannerDocumentType10 = 25,
    /// ISO B0.
    ICScannerDocumentTypeISOB0 = 26,
    /// ISO B1.
    ICScannerDocumentTypeISOB1 = 27,
    /// ISO B2.
    ICScannerDocumentTypeISOB2 = 28,
    /// ISO B5.
    ICScannerDocumentTypeISOB5 = 29,
    /// ISO B7.
    ICScannerDocumentTypeISOB7 = 30,
    /// ISO B8.
    ICScannerDocumentTypeISOB8 = 31,
    /// ISO B9.
    ICScannerDocumentTypeISOB9 = 32,
    /// ISO B10.
    ICScannerDocumentTypeISOB10 = 33,
    /// JIS B0, as it is used in Japan.
    ICScannerDocumentTypeJISB0 = 34,
    /// JIS B1, as it is used in Japan.
    ICScannerDocumentTypeJISB1 = 35,
    /// JIS B2, as it is used in Japan.
    ICScannerDocumentTypeJISB2 = 36,
    /// JIS B3, as it is used in Japan.
    ICScannerDocumentTypeJISB3 = 37,
    /// JIS B4, as it is used in Japan.
    ICScannerDocumentTypeJISB4 = 38,
    /// JIS B6, as it is used in Japan.
    ICScannerDocumentTypeJISB6 = 39,
    /// JIS B7, as it is used in Japan.
    ICScannerDocumentTypeJISB7 = 40,
    /// JIS B8, as it is used in Japan.
    ICScannerDocumentTypeJISB8 = 41,
    /// JIS B9, as it is used in Japan.
    ICScannerDocumentTypeJISB9 = 42,
    /// JIS B10, as it is used in Japan.
    ICScannerDocumentTypeJISB10 = 43,
    /// ISO C0.
    ICScannerDocumentTypeC0 = 44,
    /// ISO C1.
    ICScannerDocumentTypeC1 = 45,
    /// ISO C2.
    ICScannerDocumentTypeC2 = 46,
    /// ISO C3.
    ICScannerDocumentTypeC3 = 47,
    /// ISO C7.
    ICScannerDocumentTypeC7 = 48,
    /// ISO C8.
    ICScannerDocumentTypeC8 = 49,
    /// ISO C9.
    ICScannerDocumentTypeC9 = 50,
    /// ISO C10.
    ICScannerDocumentTypeC10 = 51,
    /// US statement.
    ICScannerDocumentTypeUSStatement = 52,
    /// A business card.
    ICScannerDocumentTypeBusinessCard = 53,
    /// A photograph of the size E.
    ICScannerDocumentTypeE = 60,
    /// The size 3R for photographs.
    ICScannerDocumentType3R = 61,
    /// The size 4R for photographs.
    ICScannerDocumentType4R = 62,
    /// The size 5R for photographs.
    ICScannerDocumentType5R = 63,
    /// The size 6R for photographs.
    ICScannerDocumentType6R = 64,
    /// The size 8R for photographs.
    ICScannerDocumentType8R = 65,
    /// The size S8R for photographs.
    ICScannerDocumentTypeS8R = 66,
    /// The size 10R for photographs.
    ICScannerDocumentType10R = 67,
    /// The size S10R for photographs.
    ICScannerDocumentTypeS10R = 68,
    /// The size 11R for photographs.
    ICScannerDocumentType11R = 69,
    /// The size 12R for photographs.
    ICScannerDocumentType12R = 70,
    /// The size S12R for photographs.
    ICScannerDocumentTypeS12R = 71,
    /// A picture of 110 film.
    ICScannerDocumentType110 = 72,
    /// A picture of APS film, in the format H.
    ICScannerDocumentTypeAPSH = 73,
    /// A picture of APS film, in the format C.
    ICScannerDocumentTypeAPSC = 74,
    /// A picture of APS film, in the format P.
    ICScannerDocumentTypeAPSP = 75,
    /// A picture of 35 mm film.
    ICScannerDocumentType135 = 76,
    /// A picture of medium format film.
    ICScannerDocumentTypeMF = 77,
    /// A picture of large format film.
    ICScannerDocumentTypeLF = 78
};
enum __attribute__((enum_extensibility(open))) ICScannerFunctionalUnitState : NSUInteger;
typedef enum ICScannerFunctionalUnitState ICScannerFunctionalUnitState;

/// What a part of a scanner does.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFunctionalUnitState : NSUInteger {
    /// Nothing.
    ICScannerFunctionalUnitStateReady = (1 << 0),
    /// It scans.
    ICScannerFunctionalUnitStateScanInProgress = (1 << 1),
    /// It scans an overview.
    ICScannerFunctionalUnitStateOverviewScanInProgress = (1 << 2)
};
enum __attribute__((enum_extensibility(open))) ICScannerFeatureType : NSUInteger;
typedef enum ICScannerFeatureType ICScannerFeatureType;

/// What a setting of a scanner is like.
enum API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios) ICScannerFeatureType : NSUInteger {
    /// One of several values.
    ICScannerFeatureTypeEnumeration = 0,
    /// A number.
    ICScannerFeatureTypeRange = 1,
    /// On or off.
    ICScannerFeatureTypeBoolean = 2,
    /// Rectangles.
    ICScannerFeatureTypeTemplate = 3
};

/// A setting that only some scanners have.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeature : NSObject {
@private
    id _sfProps;
}
/// What it is like.
@property (readonly) ICScannerFeatureType type;
/// Its name for the driver.
@property (readonly, nullable) NSString *internalName;
/// Its name for people.
@property (readonly, nullable) NSString *humanReadableName;
/// What it does, for people.
@property (readonly, nullable) NSString *tooltip;
@end

/// A setting that is one of several values.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureEnumeration : ICScannerFeature {
@private
    id _evProps;
}
/// What it is set to.
@property (assign) id _Nonnull currentValue;
/// What it is set to at first.
@property (readonly) id _Nonnull defaultValue;
/// The values.
@property (readonly) NSArray<NSNumber *> * _Nonnull values;
/// The names of the values.
@property (readonly) NSArray<NSString *> * _Nonnull menuItemLabels;
/// What the values do.
@property (readonly) NSArray<NSString *> * _Nonnull menuItemLabelsTooltips;
@end

/// A setting that is a number.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureRange : ICScannerFeature {
@private
    id _rvProps;
}
/// What it is set to.
@property (assign) CGFloat currentValue;
/// What it is set to at first.
@property (readonly) CGFloat defaultValue;
/// The lowest.
@property (readonly) CGFloat minValue;
/// The highest.
@property (readonly) CGFloat maxValue;
/// How far it is from one to the next.
@property (readonly) CGFloat stepSize;
@end

/// A setting that is on or off.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureBoolean : ICScannerFeature {
@private
    id _bvProps;
}
/// Whether it is on.
@property (readwrite) BOOL value;
@end

/// A setting of rectangles, such as the frames of film.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFeatureTemplate : ICScannerFeature {
@private
    id _tvProps;
}
/// The rectangles.
@property (readonly) NSArray<NSMutableArray *> * _Nonnull targets;
@end

/// A part of a scanner, and how it scans.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnit : NSObject {
@private
    id _fuProps;
}
/// What it is for.
@property (readonly) ICScannerFunctionalUnitType type;
/// What the colors are made of.
@property (readwrite) ICScannerPixelDataType pixelDataType;
/// How many bits each part of a color can take.
@property (readonly) NSIndexSet * _Nonnull supportedBitDepths;
/// How many bits each part of a color takes.
@property (readwrite) ICScannerBitDepth bitDepth;
/// What sizes can be measured in.
@property (readonly) NSIndexSet * _Nonnull supportedMeasurementUnits;
/// What sizes are measured in.
@property (readwrite) ICScannerMeasurementUnit measurementUnit;
/// How many pixels an inch can have.
@property (readonly) NSIndexSet * _Nonnull supportedResolutions;
/// Those of them that are best.
@property (readonly) NSIndexSet * _Nonnull preferredResolutions;
/// How many pixels an inch has.
@property (readwrite) NSUInteger resolution;
/// How many pixels an inch has across, by its parts.
@property (readonly) NSUInteger nativeXResolution;
/// How many pixels an inch has down, by its parts.
@property (readonly) NSUInteger nativeYResolution;
/// How large images can be, in percent.
@property (readonly) NSIndexSet * _Nonnull supportedScaleFactors;
/// Those of them that are best.
@property (readonly) NSIndexSet * _Nonnull preferredScaleFactors;
/// How large images are, in percent.
@property (readwrite) NSUInteger scaleFactor;
/// Rectangles that it knows.
@property (readonly) NSArray<ICScannerFeatureTemplate *> * _Nonnull templates;
/// Settings that only it has.
@property (readonly, nullable) NSArray<ICScannerFeature *> *vendorFeatures;
/// How large its area is.
@property (readonly) NSSize physicalSize;
/// The rectangle to scan.
@property (readwrite) NSRect scanArea;
/// How to turn the image.
@property (readwrite) ICEXIFOrientationType scanAreaOrientation;
/// Whether it can be set what becomes white.
@property (readonly) BOOL acceptsThresholdForBlackAndWhiteScanning;
/// Whether that is used.
@property (readwrite) BOOL usesThresholdForBlackAndWhiteScanning;
/// From where on it is white at first, from 0 to 255.
@property (readonly) unsigned char defaultThresholdForBlackAndWhiteScanning;
/// From where on it is white, from 0 to 255.
@property (readwrite) unsigned char thresholdForBlackAndWhiteScanning;
/// What it does.
@property (readonly) ICScannerFunctionalUnitState state;
/// Whether it scans.
@property (readonly) BOOL scanInProgress;
/// How much was scanned, from 0 to 100.
@property (readonly) CGFloat scanProgressPercentDone;
/// Whether it can scan an overview.
@property (readonly) BOOL canPerformOverviewScan;
/// Whether it scans an overview.
@property (readonly) BOOL overviewScanInProgress;
/// The overview.
@property (readonly, nullable) CGImageRef overviewImage;
/// How many pixels an inch of the overview has.
@property (readwrite) NSUInteger overviewResolution;
@end

/// The glass of a scanner.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitFlatbed : ICScannerFunctionalUnit {
@private
    id _fbProps;
}
/// The sizes of paper that fit.
@property (readonly, nonnull) NSIndexSet *supportedDocumentTypes;
/// The size of the paper.
@property (readwrite) ICScannerDocumentType documentType;
/// The size of the paper in the unit of the scanner part.
@property (readonly) NSSize documentSize;
@end

/// The part for slides.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitPositiveTransparency : ICScannerFunctionalUnit {
@private
    id _ptrProps;
}
/// The sizes of paper that fit.
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
/// The size of the paper.
@property (readwrite) ICScannerDocumentType documentType;
/// The size of the paper in the unit of the scanner part.
@property (readonly) NSSize documentSize;
@end

/// The part for negatives.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitNegativeTransparency : ICScannerFunctionalUnit {
@private
    id _ntrProps;
}
/// The sizes of paper that fit.
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
/// The size of the paper.
@property (readwrite) ICScannerDocumentType documentType;
/// The size of the paper in the unit of the scanner part.
@property (readonly) NSSize documentSize;
@end

/// The part for a stack of sheets.
API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface ICScannerFunctionalUnitDocumentFeeder : ICScannerFunctionalUnit {
@private
    id _dfProps;
}
/// The sizes of paper that fit.
@property (readonly) NSIndexSet * _Nonnull supportedDocumentTypes;
/// The size of the paper.
@property (readwrite) ICScannerDocumentType documentType;
/// The size of the paper in the unit of the scanner part.
@property (readonly) NSSize documentSize;
/// Whether it can scan both sides.
@property (readonly) BOOL supportsDuplexScanning;
/// Whether it scans both sides.
@property (readwrite) BOOL duplexScanningEnabled;
/// Whether there are sheets in it.
@property (readonly) BOOL documentLoaded;
/// How to turn the images of fronts.
@property (readwrite) ICEXIFOrientationType oddPageOrientation;
/// How to turn the images of backs.
@property (readwrite) ICEXIFOrientationType evenPageOrientation;
/// Whether the last sheet comes first.
@property (readonly) BOOL reverseFeederPageOrder;
@end

#ifdef __cplusplus
}
#endif
