#pragma once
#include <os/availability.h>
#import <SceneKit/SCNGeometry.h>

@class NSFont;
@class NSBezierPath;
@class SCNGeometry;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface SCNPlane : SCNGeometry
+ (nonnull instancetype)planeWithWidth:(CGFloat)width height:(CGFloat)height;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) CGFloat cornerRadius API_AVAILABLE(macos(10.9));
@property (nonatomic) NSInteger cornerSegmentCount API_AVAILABLE(macos(10.9));
@end

__attribute__((visibility("default")))
@interface SCNBox : SCNGeometry
+ (nonnull instancetype)boxWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length chamferRadius:(CGFloat)chamferRadius;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) CGFloat length;
@property (nonatomic) CGFloat chamferRadius;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger lengthSegmentCount;
@property (nonatomic) NSInteger chamferSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNPyramid : SCNGeometry
+ (nonnull instancetype)pyramidWithWidth:(CGFloat)width height:(CGFloat)height length:(CGFloat)length;
@property (nonatomic) CGFloat width;
@property (nonatomic) CGFloat height;
@property (nonatomic) CGFloat length;
@property (nonatomic) NSInteger widthSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger lengthSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNSphere : SCNGeometry
+ (nonnull instancetype)sphereWithRadius:(CGFloat)radius;
@property (nonatomic) CGFloat radius;
@property (getter=isGeodesic, nonatomic) BOOL geodesic;
@property (nonatomic) NSInteger segmentCount;
@end

__attribute__((visibility("default")))
@interface SCNCylinder : SCNGeometry
+ (nonnull instancetype)cylinderWithRadius:(CGFloat)radius height:(CGFloat)height;
@property (nonatomic) CGFloat radius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNCone : SCNGeometry
+ (nonnull instancetype)coneWithTopRadius:(CGFloat)topRadius bottomRadius:(CGFloat)bottomRadius height:(CGFloat)height;
@property (nonatomic) CGFloat topRadius;
@property (nonatomic) CGFloat bottomRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNTube : SCNGeometry
+ (nonnull instancetype)tubeWithInnerRadius:(CGFloat)innerRadius outerRadius:(CGFloat)outerRadius height:(CGFloat)height;
@property (nonatomic) CGFloat innerRadius;
@property (nonatomic) CGFloat outerRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNCapsule : SCNGeometry
+ (nonnull instancetype)capsuleWithCapRadius:(CGFloat)capRadius height:(CGFloat)height;
@property (nonatomic) CGFloat capRadius;
@property (nonatomic) CGFloat height;
@property (nonatomic) NSInteger radialSegmentCount;
@property (nonatomic) NSInteger heightSegmentCount;
@property (nonatomic) NSInteger capSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNTorus : SCNGeometry
+ (nonnull instancetype)torusWithRingRadius:(CGFloat)ringRadius pipeRadius:(CGFloat)pipeRadius;
@property (nonatomic) CGFloat ringRadius;
@property (nonatomic) CGFloat pipeRadius;
@property (nonatomic) NSInteger ringSegmentCount;
@property (nonatomic) NSInteger pipeSegmentCount;
@end

__attribute__((visibility("default")))
@interface SCNFloor : SCNGeometry
+ (nonnull instancetype)floor;
@property (nonatomic) CGFloat reflectivity;
@property (nonatomic) CGFloat reflectionFalloffStart;
@property (nonatomic) CGFloat reflectionFalloffEnd;
@property (nonatomic) NSUInteger reflectionCategoryBitMask API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat width API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat length API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (nonatomic) CGFloat reflectionResolutionScaleFactor API_AVAILABLE(macos(10.10));
@end

__attribute__((visibility("default")))
@interface SCNText : SCNGeometry
+ (nonnull instancetype)textWithString:(nullable id)string extrusionDepth:(CGFloat)extrusionDepth;
@property (nonatomic) CGFloat extrusionDepth;
@property (copy, nonatomic, nullable) id string;
@property (retain, nonatomic, null_resettable) NSFont *font;
@property (getter=isWrapped, nonatomic) BOOL wrapped;
@property (nonatomic) CGRect containerFrame;
@property (readonly, nonatomic) CGSize textSize;
@property (copy, nonatomic) NSString * _Nonnull truncationMode;
@property (copy, nonatomic) NSString * _Nonnull alignmentMode;
@property (nonatomic) CGFloat chamferRadius;
@property (nonatomic) NSInteger chamferSegmentCount API_DEPRECATED("No longer supported.", macos(10.8, 10.9)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile API_AVAILABLE(macos(10.9));
@property (nonatomic) CGFloat flatness API_AVAILABLE(macos(10.9));
@end

enum __attribute__((enum_extensibility(open))) SCNChamferMode : NSInteger;
typedef enum SCNChamferMode SCNChamferMode;

enum API_AVAILABLE(macos(10.9)) SCNChamferMode : NSInteger {
    SCNChamferModeBoth,
    SCNChamferModeFront,
    SCNChamferModeBack
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNShape : SCNGeometry
+ (nonnull instancetype)shapeWithPath:(nullable NSBezierPath *)path extrusionDepth:(CGFloat)extrusionDepth;
@property (copy, nonatomic, nullable) NSBezierPath *path;
@property (nonatomic) CGFloat extrusionDepth;
@property (nonatomic) SCNChamferMode chamferMode;
@property (nonatomic) CGFloat chamferRadius;
@property (copy, nonatomic, nullable) NSBezierPath *chamferProfile;
@end

#ifdef __cplusplus
}
#endif
