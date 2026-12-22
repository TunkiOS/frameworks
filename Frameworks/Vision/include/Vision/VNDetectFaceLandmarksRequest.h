#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNFaceObservationAccepting.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) VNRequestFaceLandmarksConstellation : NSUInteger;
typedef enum VNRequestFaceLandmarksConstellation VNRequestFaceLandmarksConstellation;

enum VNRequestFaceLandmarksConstellation : NSUInteger {
    VNRequestFaceLandmarksConstellationNotDefined = 0,
    VNRequestFaceLandmarksConstellation65Points,
    VNRequestFaceLandmarksConstellation76Points
};

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectFaceLandmarksRequest : VNImageBasedRequest <VNFaceObservationAccepting>
+ (BOOL)revision:(NSUInteger)requestRevision supportsConstellation:(VNRequestFaceLandmarksConstellation)constellation;
@property (assign, readwrite) VNRequestFaceLandmarksConstellation constellation API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, copy, nullable) NSArray<VNFaceObservation *> *results;
@end

API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(12.0, 16.0), tvos(12.0, 16.0)) static const NSUInteger VNDetectFaceLandmarksRequestRevision1 = 1;
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNDetectFaceLandmarksRequestRevision2 = 2;
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNDetectFaceLandmarksRequestRevision3 = 3;

#ifdef __cplusplus
}
#endif
