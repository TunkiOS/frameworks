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

enum API_AVAILABLE(macos(10.9)) SCNFilterMode : NSInteger {
    SCNFilterModeNone = 0,
    SCNFilterModeNearest = 1,
    SCNFilterModeLinear = 2
};
enum __attribute__((enum_extensibility(open))) SCNWrapMode : NSInteger;
typedef enum SCNWrapMode SCNWrapMode;

enum API_AVAILABLE(macos(10.9)) SCNWrapMode : NSInteger {
    SCNWrapModeClamp = 1,
    SCNWrapModeRepeat = 2,
    SCNWrapModeClampToBorder = 3,
    SCNWrapModeMirror = 4
};

__attribute__((visibility("default")))
@interface SCNMaterialProperty : NSObject <SCNAnimatable, NSSecureCoding>
+ (nonnull instancetype)materialPropertyWithContents:(nonnull id)contents API_AVAILABLE(macos(10.9));
@property (retain, nonatomic, nullable) id contents;
@property (nonatomic) CGFloat intensity API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNFilterMode minificationFilter;
@property (nonatomic) SCNFilterMode magnificationFilter;
@property (nonatomic) SCNFilterMode mipFilter;
@property (nonatomic) SCNMatrix4 contentsTransform;
@property (nonatomic) SCNWrapMode wrapS;
@property (nonatomic) SCNWrapMode wrapT;
@property (nonatomic) NSInteger mappingChannel;
@property (nonatomic) SCNColorMask textureComponents API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) CGFloat maxAnisotropy API_AVAILABLE(macos(10.9));
+ (nullable id)precomputedLightingEnvironmentContentsWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
+ (nullable id)precomputedLightingEnvironmentContentsWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
+ (nullable NSData *)precomputedLightingEnvironmentDataForContents:(nonnull id)contents device:(nullable id<MTLDevice>)device error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
