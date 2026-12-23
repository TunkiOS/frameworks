#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>

@protocol MTLDevice;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNFilterMode : NSInteger;
typedef enum SCNFilterMode SCNFilterMode;

/// How a texture is read between its pixels.
enum API_AVAILABLE(macos(10.9)) SCNFilterMode : NSInteger {
    /// Not at all.
    SCNFilterModeNone = 0,
    /// The nearest pixel.
    SCNFilterModeNearest = 1,
    /// A mix of those around.
    SCNFilterModeLinear = 2
};
enum __attribute__((enum_extensibility(open))) SCNWrapMode : NSInteger;
typedef enum SCNWrapMode SCNWrapMode;

/// What is past a texture's edge.
enum API_AVAILABLE(macos(10.9)) SCNWrapMode : NSInteger {
    /// The edge's pixels.
    SCNWrapModeClamp = 1,
    /// The texture again.
    SCNWrapModeRepeat = 2,
    /// The border's color.
    SCNWrapModeClampToBorder = 3,
    /// The texture mirrored.
    SCNWrapModeMirror = 4
};

/// A color, number or picture for a part of what a surface looks like.
__attribute__((visibility("default")))
@interface SCNMaterialProperty : NSObject <SCNAnimatable, NSSecureCoding>
/// Makes one.
+ (nonnull instancetype)materialPropertyWithContents:(nonnull id)contents API_AVAILABLE(macos(10.9));
/// A color, number, image, path, layer, texture or other thing to show; six images make a cube.
@property (retain, nonatomic, nullable) id contents;
/// How much of it there is, from 0 to 1.
@property (nonatomic) CGFloat intensity API_AVAILABLE(macos(10.9));
/// How a picture is read when it is smaller than it is.
@property (nonatomic) SCNFilterMode minificationFilter;
/// How a picture is read when it is bigger than it is.
@property (nonatomic) SCNFilterMode magnificationFilter;
/// How its smaller copies are read.
@property (nonatomic) SCNFilterMode mipFilter;
/// A matrix for the places in the picture.
@property (nonatomic) SCNMatrix4 contentsTransform;
/// What is past the sides.
@property (nonatomic) SCNWrapMode wrapS;
/// What is past the top and the bottom.
@property (nonatomic) SCNWrapMode wrapT;
/// Which of the geometry's texture coordinates it goes by.
@property (nonatomic) NSInteger mappingChannel;
/// Which parts of the picture's color count.
@property (nonatomic) SCNColorMask textureComponents API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How finely it is read when seen from the side.
@property (nonatomic) CGFloat maxAnisotropy API_AVAILABLE(macos(10.9));
/// Reads surroundings that were worked out before from a file.
+ (nullable id)precomputedLightingEnvironmentContentsWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Reads surroundings that were worked out before from data.
+ (nullable id)precomputedLightingEnvironmentContentsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Works surroundings out, to be saved.
+ (nullable NSData *)precomputedLightingEnvironmentDataForContents:(nonnull id)contents device:(nullable id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
