#pragma once
#include <os/availability.h>
#import <CoreSpotlight/CSSearchableItemAttributeSet.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Images.
API_AVAILABLE(ios(9.0), macos(10.11), visionos(1.0)) API_UNAVAILABLE(tvos, watchos)
@interface CSSearchableItemAttributeSet(CSImages)
/// How many pixels it is high.
@property (strong, nullable) NSNumber *pixelHeight;
/// How many pixels it is wide.
@property (strong, nullable) NSNumber *pixelWidth;
/// How many pixels it has.
@property (strong, nullable) NSNumber *pixelCount;
/// The color space, such as RGB.
@property (copy, nullable) NSString *colorSpace;
/// How many bits each color takes.
@property (strong, nullable) NSNumber *bitsPerSample;
/// Whether the flash was used.
@property (getter=isFlashOn, strong, nullable) NSNumber *flashOn;
/// The focal length of the lens in millimeters.
@property (strong, nullable) NSNumber *focalLength;
/// The focal length that would give the same view on 35 mm film.
@property (getter=isFocalLength35mm, strong, nullable) NSNumber *focalLength35mm;
/// Who made the camera.
@property (copy, nullable) NSString *acquisitionMake;
/// The model of the camera.
@property (copy, nullable) NSString *acquisitionModel;
/// Whose camera it is.
@property (copy, nullable) NSString *cameraOwner;
/// The model of the lens.
@property (copy, nullable) NSString *lensModel;
/// The sensitivity of the film or sensor.
@property (strong, nullable) NSNumber *ISOSpeed;
/// How the image is turned: 0 is wide and 1 is high.
@property (strong, nullable) NSNumber *orientation;
/// The names of its layers.
@property (copy, nullable) NSArray<NSString *> *layerNames;
/// Whether the white balance was set by hand.
@property (strong, nullable) NSNumber *whiteBalance;
/// The aperture as an APEX value.
@property (strong, nullable) NSNumber *aperture;
/// The name of its color profile.
@property (copy, nullable) NSString *profileName;
/// How many pixels there are to an inch, across.
@property (strong, nullable) NSNumber *resolutionWidthDPI;
/// How many pixels there are to an inch, down.
@property (strong, nullable) NSNumber *resolutionHeightDPI;
/// Whether the exposure was set by hand.
@property (strong, nullable) NSNumber *exposureMode;
/// How many seconds the shutter was open.
@property (strong, nullable) NSNumber *exposureTime;
/// The version of the EXIF data.
@property (copy, nullable) NSString *EXIFVersion;
/// The version of the EXIF data about the position.
@property (copy, nullable) NSString *EXIFGPSVersion;
/// Whether it can be transparent.
@property (strong, nullable) NSNumber *hasAlphaChannel;
/// Whether red eyes were avoided.
@property (getter=isRedEyeOn, strong, nullable) NSNumber *redEyeOn;
/// How the light was measured.
@property (copy, nullable) NSString *meteringMode;
/// The smallest f-number of the lens.
@property (strong, nullable) NSNumber *maxAperture;
/// The focal length divided by the opening.
@property (strong, nullable) NSNumber *fNumber;
/// The program that chose the exposure.
@property (copy, nullable) NSString *exposureProgram;
/// The exposure time as text, such as 1/250.
@property (copy, nullable) NSString *exposureTimeString;
@end

#ifdef __cplusplus
}
#endif
