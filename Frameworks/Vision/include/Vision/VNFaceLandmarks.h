#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGGeometry.h>
#import <Vision/VNDefines.h>
#import <Vision/VNTypes.h>
#import <simd/simd.h>
#import <Vision/VNRequestRevisionProviding.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNFaceLandmarkRegion : NSObject <NSCopying, NSSecureCoding, VNRequestRevisionProviding>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) NSUInteger pointCount;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNFaceLandmarkRegion2D : VNFaceLandmarkRegion
@property (readonly, assign, nullable) const CGPoint *normalizedPoints __attribute__((objc_returns_inner_pointer));
- (nonnull const CGPoint *)pointsInImageOfSize:(CGSize)imageSize __attribute__((objc_returns_inner_pointer));
@property (readonly, nullable) NSArray<NSNumber *> *precisionEstimatesPerPoint API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic) VNPointsClassification pointsClassification API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNFaceLandmarks : NSObject <NSCopying, NSSecureCoding, VNRequestRevisionProviding>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) VNConfidence confidence;
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNFaceLandmarks2D : VNFaceLandmarks
@property (readonly, nullable) VNFaceLandmarkRegion2D *allPoints;
@property (readonly, nullable) VNFaceLandmarkRegion2D *faceContour;
@property (readonly, nullable) VNFaceLandmarkRegion2D *leftEye;
@property (readonly, nullable) VNFaceLandmarkRegion2D *rightEye;
@property (readonly, nullable) VNFaceLandmarkRegion2D *leftEyebrow;
@property (readonly, nullable) VNFaceLandmarkRegion2D *rightEyebrow;
@property (readonly, nullable) VNFaceLandmarkRegion2D *nose;
@property (readonly, nullable) VNFaceLandmarkRegion2D *noseCrest;
@property (readonly, nullable) VNFaceLandmarkRegion2D *medianLine;
@property (readonly, nullable) VNFaceLandmarkRegion2D *outerLips;
@property (readonly, nullable) VNFaceLandmarkRegion2D *innerLips;
@property (readonly, nullable) VNFaceLandmarkRegion2D *leftPupil;
@property (readonly, nullable) VNFaceLandmarkRegion2D *rightPupil;
@end

#ifdef __cplusplus
}
#endif
