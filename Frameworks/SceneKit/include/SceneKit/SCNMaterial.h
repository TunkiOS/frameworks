#pragma once
#include <os/availability.h>
#import <SceneKit/SceneKitTypes.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNShadable.h>

/// How a material answers light.
typedef NSString *SCNLightingModel __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// With highlights by the mirrored light.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelPhong;
/// With highlights by the way halfway to the light.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelBlinn;
/// Without highlights.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelLambert;
/// By the ambient light only.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelConstant;
/// By how rough and how metallic it is.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelPhysicallyBased API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// Not at all, except to show shadows.
__attribute__((visibility("default"))) extern const SCNLightingModel _Nonnull SCNLightingModelShadowOnly API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
enum __attribute__((enum_extensibility(open))) SCNFillMode : NSUInteger;
typedef enum SCNFillMode SCNFillMode;

/// What of a triangle is drawn.
enum API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) SCNFillMode : NSUInteger {
    /// All of it.
    SCNFillModeFill = 0,
    /// Its edges.
    SCNFillModeLines = 1
};
enum __attribute__((enum_extensibility(open))) SCNCullMode : NSInteger;
typedef enum SCNCullMode SCNCullMode;

/// Which faces aren't drawn.
enum SCNCullMode : NSInteger {
    /// Those seen from behind.
    SCNCullModeBack = 0,
    /// Those seen from the front.
    SCNCullModeFront = 1
};

#define SCNCullBack SCNCullModeBack
#define SCNCullFront SCNCullModeFront

enum __attribute__((enum_extensibility(open))) SCNTransparencyMode : NSInteger;
typedef enum SCNTransparencyMode SCNTransparencyMode;

/// What of the transparent slot counts.
enum SCNTransparencyMode : NSInteger {
    /// Its alpha; 1 is opaque.
    SCNTransparencyModeAOne = 0,
    /// How bright it is; 0 is opaque.
    SCNTransparencyModeRGBZero = 1,
    /// Its alpha, only the nearest surface showing.
    SCNTransparencyModeSingleLayer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 2,
    /// Its alpha, the back faces showing behind the front ones.
    SCNTransparencyModeDualLayer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 3,
    /// The same as the alpha.
    SCNTransparencyModeDefault API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = SCNTransparencyModeAOne
};
enum __attribute__((enum_extensibility(open))) SCNBlendMode : NSInteger;
typedef enum SCNBlendMode SCNBlendMode;

/// How a color goes over what is behind.
enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNBlendMode : NSInteger {
    /// Over it, by its alpha.
    SCNBlendModeAlpha = 0,
    /// Added to it.
    SCNBlendModeAdd = 1,
    /// Taken from it.
    SCNBlendModeSubtract = 2,
    /// Multiplied by it.
    SCNBlendModeMultiply = 3,
    /// Added, and never past white.
    SCNBlendModeScreen = 4,
    /// In its place, whatever the alpha.
    SCNBlendModeReplace = 5,
    /// Whichever is brighter.
    SCNBlendModeMax API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0)) = 6
};
@class SCNMaterialProperty;
@class SCNProgram;
@protocol SCNProgramDelegate;
@protocol SCNShadable;

/// What a surface looks like.
__attribute__((visibility("default")))
@interface SCNMaterial : NSObject <SCNAnimatable, SCNShadable, NSCopying, NSSecureCoding>
/// Makes a white one.
+ (nonnull instancetype)material;
/// A name to find it by.
@property (copy, nonatomic, nullable) NSString *name;
/// The surface's own color.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull diffuse;
/// What ambient light brings out; the diffuse's unless that is unlocked.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambient;
/// The color of its highlights.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull specular;
/// The color it has without any light.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull emission;
/// How much each place lets through.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull transparent;
/// What it mirrors.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull reflective;
/// A color that everything else is multiplied by.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull multiply;
/// Small bumps, as a picture of normals.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull normal;
/// How far each place is moved out. It is kept, and not drawn.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull displacement API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// How much ambient light gets to each place.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull ambientOcclusion API_AVAILABLE(ios(9.0), macos(10.11));
/// Light the surface gets in place of the ambient.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull selfIllumination API_AVAILABLE(ios(9.0), macos(10.11));
/// How metallic each place is.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull metalness API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How rough each place is.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull roughness API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0));
/// How much clear lacquer is over it. It is kept, and not drawn.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoat API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How rough the lacquer is.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatRoughness API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// Small bumps in the lacquer.
@property (readonly, nonatomic) SCNMaterialProperty * _Nonnull clearCoatNormal API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
/// How small the highlights are; bigger is smaller.
@property (nonatomic) CGFloat shininess;
/// How opaque the whole is, from 0 to 1.
@property (nonatomic) CGFloat transparency;
/// How it answers light.
@property (copy, nonatomic) SCNLightingModel _Nonnull lightingModelName;
/// Whether light is worked out for each pixel. It always is.
@property (getter=isLitPerPixel, nonatomic) BOOL litPerPixel;
/// Whether the back is drawn too.
@property (getter=isDoubleSided, nonatomic) BOOL doubleSided;
/// What of the triangles is drawn.
@property (nonatomic) SCNFillMode fillMode API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Which faces aren't drawn.
@property (nonatomic) SCNCullMode cullMode;
/// What of the transparent slot counts.
@property (nonatomic) SCNTransparencyMode transparencyMode;
/// Whether the ambient slot is the diffuse one's.
@property (nonatomic) BOOL locksAmbientWithDiffuse;
/// Whether what is drawn later behind it is hidden.
@property (nonatomic) BOOL writesToDepthBuffer;
/// Which parts of the color are drawn.
@property (nonatomic) SCNColorMask colorBufferWriteMask API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Whether what is in front hides it.
@property (nonatomic) BOOL readsFromDepthBuffer API_AVAILABLE(macos(10.9));
/// How much more reflective it is seen from the side.
@property (nonatomic) CGFloat fresnelExponent API_AVAILABLE(macos(10.9));
/// How its color goes over what is behind.
@property (nonatomic) SCNBlendMode blendMode API_AVAILABLE(ios(9.0), macos(10.11));
@end

// The names these had before.
#define SCNCullBack SCNCullModeBack
#define SCNCullFront SCNCullModeFront

#ifdef __cplusplus
}
#endif
