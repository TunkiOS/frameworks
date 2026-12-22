#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNShadable.h>

typedef NSString *SCNLightingModel __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelPhong;
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelBlinn;
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelLambert;
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelConstant;
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelPhysicallyBased API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelShadowOnly API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
enum __attribute__((enum_extensibility(open))) SCNFillMode : NSUInteger;
typedef enum SCNFillMode SCNFillMode;

enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNFillMode : NSUInteger {
    SCNFillModeFill = 0,
    SCNFillModeLines = 1
};
enum __attribute__((enum_extensibility(open))) SCNCullMode : NSInteger;
typedef enum SCNCullMode SCNCullMode;

enum SCNCullMode : NSInteger {
    SCNCullModeBack = 0,
    SCNCullModeFront = 1
};

#define SCNCullBack SCNCullModeBack
#define SCNCullFront SCNCullModeFront

enum __attribute__((enum_extensibility(open))) SCNTransparencyMode : NSInteger;
typedef enum SCNTransparencyMode SCNTransparencyMode;

enum SCNTransparencyMode : NSInteger {
    SCNTransparencyModeAOne = 0,
    SCNTransparencyModeRGBZero = 1,
    SCNTransparencyModeSingleLayer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 2,
    SCNTransparencyModeDualLayer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 3,
    SCNTransparencyModeDefault API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = SCNTransparencyModeAOne
};
enum __attribute__((enum_extensibility(open))) SCNBlendMode : NSInteger;
typedef enum SCNBlendMode SCNBlendMode;

enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNBlendMode : NSInteger {
    SCNBlendModeAlpha = 0,
    SCNBlendModeAdd = 1,
    SCNBlendModeSubtract = 2,
    SCNBlendModeMultiply = 3,
    SCNBlendModeScreen = 4,
    SCNBlendModeReplace = 5,
    SCNBlendModeMax API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 6
};
@class SCNMaterialProperty;
@class SCNProgram;
@protocol SCNProgramDelegate;
@protocol SCNShadable;

__attribute__((visibility("default")))
@interface SCNMaterial : NSObject <SCNAnimatable, SCNShadable, NSCopying, NSSecureCoding>
+ (nonnull instancetype)material;
@property (copy, nonatomic, nullable) NSString *name;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull diffuse;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambient;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull specular;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull emission;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull transparent;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull reflective;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull multiply;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull normal;
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull displacement API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambientOcclusion API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull selfIllumination API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull metalness API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull roughness API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoat API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatRoughness API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (nonatomic) CGFloat shininess;
@property (nonatomic) CGFloat transparency;
@property (copy, nonatomic) SCNLightingModel _Nonnull lightingModelName;
@property (getter=isLitPerPixel, nonatomic) BOOL litPerPixel;
@property (getter=isDoubleSided, nonatomic) BOOL doubleSided;
@property (nonatomic) SCNFillMode fillMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNCullMode cullMode;
@property (nonatomic) SCNTransparencyMode transparencyMode;
@property (nonatomic) BOOL locksAmbientWithDiffuse;
@property (nonatomic) BOOL writesToDepthBuffer;
@property (nonatomic) SCNColorMask colorBufferWriteMask API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (nonatomic) BOOL readsFromDepthBuffer API_AVAILABLE(macos(10.9));
@property (nonatomic) CGFloat fresnelExponent API_AVAILABLE(macos(10.9));
@property (nonatomic) SCNBlendMode blendMode API_AVAILABLE(ios(9.0), macos(10.11));
@end

// The names these had before.
#define SCNCullBack SCNCullModeBack
#define SCNCullFront SCNCullModeFront

#ifdef __cplusplus
}
#endif
