#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSImages)
@property (strong, nullable) NSNumber *pixelHeight;
@property (strong, nullable) NSNumber *pixelWidth;
@property (strong, nullable) NSNumber *pixelCount;
@property (copy, nullable) NSString *colorSpace;
@property (strong, nullable) NSNumber *bitsPerSample;
@property (getter=isFlashOn, strong, nullable) NSNumber *flashOn;
@property (strong, nullable) NSNumber *focalLength;
@property (getter=isFocalLength35mm, strong, nullable) NSNumber *focalLength35mm;
@property (copy, nullable) NSString *acquisitionMake;
@property (copy, nullable) NSString *acquisitionModel;
@property (copy, nullable) NSString *cameraOwner;
@property (copy, nullable) NSString *lensModel;
@property (strong, nullable) NSNumber *ISOSpeed;
@property (strong, nullable) NSNumber *orientation;
@property (copy, nullable) NSArray<NSString *> *layerNames;
@property (strong, nullable) NSNumber *whiteBalance;
@property (strong, nullable) NSNumber *aperture;
@property (copy, nullable) NSString *profileName;
@property (strong, nullable) NSNumber *resolutionWidthDPI;
@property (strong, nullable) NSNumber *resolutionHeightDPI;
@property (strong, nullable) NSNumber *exposureMode;
@property (strong, nullable) NSNumber *exposureTime;
@property (copy, nullable) NSString *EXIFVersion;
@property (copy, nullable) NSString *EXIFGPSVersion;
@property (strong, nullable) NSNumber *hasAlphaChannel;
@property (getter=isRedEyeOn, strong, nullable) NSNumber *redEyeOn;
@property (copy, nullable) NSString *meteringMode;
@property (strong, nullable) NSNumber *maxAperture;
@property (strong, nullable) NSNumber *fNumber;
@property (copy, nullable) NSString *exposureProgram;
@property (copy, nullable) NSString *exposureTimeString;
@end

#ifdef __cplusplus
}
#endif
