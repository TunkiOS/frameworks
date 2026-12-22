#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <simd/simd.h>
#import <ModelIO/ModelIOExports.h>
#import <ModelIO/MDLTypes.h>
#import <ModelIO/MDLTransform.h>
#import <ModelIO/MDLAssetResolver.h>

@class MDLTexture;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MDLMaterialSemantic : NSUInteger;
typedef enum MDLMaterialSemantic MDLMaterialSemantic;

enum MDLMaterialSemantic : NSUInteger {
    MDLMaterialSemanticBaseColor = 0,
    MDLMaterialSemanticSubsurface,
    MDLMaterialSemanticMetallic,
    MDLMaterialSemanticSpecular,
    MDLMaterialSemanticSpecularExponent,
    MDLMaterialSemanticSpecularTint,
    MDLMaterialSemanticRoughness,
    MDLMaterialSemanticAnisotropic,
    MDLMaterialSemanticAnisotropicRotation,
    MDLMaterialSemanticSheen,
    MDLMaterialSemanticSheenTint,
    MDLMaterialSemanticClearcoat,
    MDLMaterialSemanticClearcoatGloss,
    MDLMaterialSemanticEmission,
    MDLMaterialSemanticBump,
    MDLMaterialSemanticOpacity,
    MDLMaterialSemanticInterfaceIndexOfRefraction,
    MDLMaterialSemanticMaterialIndexOfRefraction,
    MDLMaterialSemanticObjectSpaceNormal,
    MDLMaterialSemanticTangentSpaceNormal,
    MDLMaterialSemanticDisplacement,
    MDLMaterialSemanticDisplacementScale,
    MDLMaterialSemanticAmbientOcclusion,
    MDLMaterialSemanticAmbientOcclusionScale,
    MDLMaterialSemanticNone = 32768,
    MDLMaterialSemanticUserDefined = 32769
};
enum __attribute__((enum_extensibility(open))) MDLMaterialPropertyType : NSUInteger;
typedef enum MDLMaterialPropertyType MDLMaterialPropertyType;

enum MDLMaterialPropertyType : NSUInteger {
    MDLMaterialPropertyTypeNone = 0,
    MDLMaterialPropertyTypeString,
    MDLMaterialPropertyTypeURL,
    MDLMaterialPropertyTypeTexture,
    MDLMaterialPropertyTypeColor,
    MDLMaterialPropertyTypeFloat,
    MDLMaterialPropertyTypeFloat2,
    MDLMaterialPropertyTypeFloat3,
    MDLMaterialPropertyTypeFloat4,
    MDLMaterialPropertyTypeMatrix44,
    MDLMaterialPropertyTypeBuffer
};
enum __attribute__((enum_extensibility(open))) MDLMaterialTextureWrapMode : NSUInteger;
typedef enum MDLMaterialTextureWrapMode MDLMaterialTextureWrapMode;

enum MDLMaterialTextureWrapMode : NSUInteger {
    MDLMaterialTextureWrapModeClamp,
    MDLMaterialTextureWrapModeRepeat,
    MDLMaterialTextureWrapModeMirror
};
enum __attribute__((enum_extensibility(open))) MDLMaterialTextureFilterMode : NSUInteger;
typedef enum MDLMaterialTextureFilterMode MDLMaterialTextureFilterMode;

enum MDLMaterialTextureFilterMode : NSUInteger {
    MDLMaterialTextureFilterModeNearest,
    MDLMaterialTextureFilterModeLinear
};
enum __attribute__((enum_extensibility(open))) MDLMaterialMipMapFilterMode : NSUInteger;
typedef enum MDLMaterialMipMapFilterMode MDLMaterialMipMapFilterMode;

enum MDLMaterialMipMapFilterMode : NSUInteger {
    MDLMaterialMipMapFilterModeNearest,
    MDLMaterialMipMapFilterModeLinear
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTextureFilter : NSObject
@property (assign, nonatomic) MDLMaterialTextureWrapMode sWrapMode;
@property (assign, nonatomic) MDLMaterialTextureWrapMode tWrapMode;
@property (assign, nonatomic) MDLMaterialTextureWrapMode rWrapMode;
@property (assign, nonatomic) MDLMaterialTextureFilterMode minFilter;
@property (assign, nonatomic) MDLMaterialTextureFilterMode magFilter;
@property (assign, nonatomic) MDLMaterialMipMapFilterMode mipFilter;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTextureSampler : NSObject
@property (retain, nonatomic, nullable) MDLTexture *texture;
@property (retain, nonatomic, nullable) MDLTextureFilter *hardwareFilter;
@property (retain, nonatomic, nullable) MDLTransform *transform;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMaterialProperty : NSObject <MDLNamed, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float:(float)value;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float2:(vector_float2)value;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float3:(vector_float3)value;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float4:(vector_float4)value;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic matrix4x4:(matrix_float4x4)value;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic URL:(nullable NSURL *)URL;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic string:(nullable NSString *)string;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic textureSampler:(nullable MDLTextureSampler *)textureSampler;
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic color:(nonnull CGColorRef)color;
- (void)setProperties:(nonnull MDLMaterialProperty *)property;
@property (assign, nonatomic) MDLMaterialSemantic semantic;
@property (assign, nonatomic) MDLMaterialPropertyType type;
@property (copy, nonatomic) NSString * _Nonnull name;
@property (copy, nonatomic, nullable) NSString *stringValue;
@property (copy, nonatomic, nullable) NSURL *URLValue;
@property (retain, nonatomic, nullable) MDLTextureSampler *textureSamplerValue;
@property (nonatomic, nullable) CGColorRef color;
@property (assign, nonatomic) float floatValue;
@property (assign, nonatomic) vector_float2 float2Value;
@property (assign, nonatomic) vector_float3 float3Value;
@property (assign, nonatomic) vector_float4 float4Value;
@property (assign, nonatomic) matrix_float4x4 matrix4x4;
@property (assign, nonatomic) float luminance;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyConnection : NSObject <MDLNamed>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithOutput:(nonnull MDLMaterialProperty *)output input:(nonnull MDLMaterialProperty *)input;
@property (readonly, nonatomic, weak) MDLMaterialProperty * _Nullable output;
@property (readonly, nonatomic, weak) MDLMaterialProperty * _Nullable input;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyNode : NSObject <MDLNamed>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithInputs:(nonnull NSArray<MDLMaterialProperty *> *)inputs outputs:(nonnull NSArray<MDLMaterialProperty *> *)outputs evaluationFunction:(nonnull void (^)(MDLMaterialPropertyNode * _Nonnull))function;
@property (copy, nonatomic) void (^ _Nonnull evaluationFunction)(MDLMaterialPropertyNode * _Nonnull);
@property (readonly, nonatomic) NSArray<MDLMaterialProperty *> * _Nonnull inputs;
@property (readonly, nonatomic) NSArray<MDLMaterialProperty *> * _Nonnull outputs;
@end

API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyGraph : MDLMaterialPropertyNode
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithNodes:(nonnull NSArray<MDLMaterialPropertyNode *> *)nodes connections:(nonnull NSArray<MDLMaterialPropertyConnection *> *)connections;
- (void)evaluate;
@property (readonly, nonatomic) NSArray<MDLMaterialPropertyNode *> * _Nonnull nodes;
@property (readonly, nonatomic) NSArray<MDLMaterialPropertyConnection *> * _Nonnull connections;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLScatteringFunction : NSObject <MDLNamed>
@property (copy, nonatomic) NSString * _Nonnull name;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull baseColor;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull emission;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specular;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull materialIndexOfRefraction;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull interfaceIndexOfRefraction;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull normal;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull ambientOcclusion;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull ambientOcclusionScale;
@end

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhysicallyPlausibleScatteringFunction : MDLScatteringFunction
@property (readonly, nonatomic) NSInteger version;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull subsurface;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull metallic;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specularAmount;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specularTint;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull roughness;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull anisotropic;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull anisotropicRotation;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull sheen;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull sheenTint;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull clearcoat;
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull clearcoatGloss;
@end

enum __attribute__((enum_extensibility(open))) MDLMaterialFace : NSUInteger;
typedef enum MDLMaterialFace MDLMaterialFace;

enum MDLMaterialFace : NSUInteger {
    MDLMaterialFaceFront = 0,
    MDLMaterialFaceBack,
    MDLMaterialFaceDoubleSided
};

API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMaterial : NSObject <MDLNamed, NSFastEnumeration>
- (nonnull instancetype)initWithName:(nonnull NSString *)name scatteringFunction:(nonnull MDLScatteringFunction *)scatteringFunction;
- (void)setProperty:(nonnull MDLMaterialProperty *)property;
- (void)removeProperty:(nonnull MDLMaterialProperty *)property;
- (nullable MDLMaterialProperty *)propertyNamed:(nonnull NSString *)name;
- (nullable MDLMaterialProperty *)propertyWithSemantic:(MDLMaterialSemantic)semantic;
- (nonnull NSArray<MDLMaterialProperty *> *)propertiesWithSemantic:(MDLMaterialSemantic)semantic API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)removeAllProperties;
- (void)resolveTexturesWithResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
- (void)loadTexturesUsingResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
@property (readonly, retain, nonatomic) MDLScatteringFunction * _Nonnull scatteringFunction;
@property (copy, nonatomic) NSString * _Nonnull name;
@property (retain, nonatomic, nullable) MDLMaterial *baseMaterial;
- (nullable MDLMaterialProperty *)objectAtIndexedSubscript:(NSUInteger)idx;
- (nullable MDLMaterialProperty *)objectForKeyedSubscript:(nonnull NSString *)name;
@property (readonly, nonatomic) NSUInteger count;
@property (nonatomic) MDLMaterialFace materialFace;
@end

#ifdef __cplusplus
}
#endif
