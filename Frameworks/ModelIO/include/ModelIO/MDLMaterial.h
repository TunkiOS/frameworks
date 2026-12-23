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

/// What a property of a material is for.
enum MDLMaterialSemantic : NSUInteger {
    /// Its color.
    MDLMaterialSemanticBaseColor = 0,
    /// How much light goes in and comes out elsewhere.
    MDLMaterialSemanticSubsurface,
    /// How much it is like metal.
    MDLMaterialSemanticMetallic,
    /// How much it shines.
    MDLMaterialSemanticSpecular,
    /// How small the shining spots are.
    MDLMaterialSemanticSpecularExponent,
    /// How much the shining has the color of the material.
    MDLMaterialSemanticSpecularTint,
    /// How rough it is.
    MDLMaterialSemanticRoughness,
    /// How much the shining is drawn out to one side.
    MDLMaterialSemanticAnisotropic,
    /// To which side.
    MDLMaterialSemanticAnisotropicRotation,
    /// How much it shines at its edges, like cloth.
    MDLMaterialSemanticSheen,
    /// How much that has the color of the material.
    MDLMaterialSemanticSheenTint,
    /// How much lacquer is on it.
    MDLMaterialSemanticClearcoat,
    /// How smooth the lacquer is.
    MDLMaterialSemanticClearcoatGloss,
    /// How much light it gives.
    MDLMaterialSemanticEmission,
    /// How high it is at each place.
    MDLMaterialSemanticBump,
    /// How opaque it is.
    MDLMaterialSemanticOpacity,
    /// How much what is around it bends light.
    MDLMaterialSemanticInterfaceIndexOfRefraction,
    /// How much it bends light.
    MDLMaterialSemanticMaterialIndexOfRefraction,
    /// Which way it faces, seen from the object.
    MDLMaterialSemanticObjectSpaceNormal,
    /// Which way it faces, seen from the surface.
    MDLMaterialSemanticTangentSpaceNormal,
    /// How far the surface is moved.
    MDLMaterialSemanticDisplacement,
    /// How much that counts.
    MDLMaterialSemanticDisplacementScale,
    /// How little light from all around comes there.
    MDLMaterialSemanticAmbientOcclusion,
    /// How much that counts.
    MDLMaterialSemanticAmbientOcclusionScale,
    /// Nothing.
    MDLMaterialSemanticNone = 32768,
    /// Something of the program's own.
    MDLMaterialSemanticUserDefined = 32769
};
enum __attribute__((enum_extensibility(open))) MDLMaterialPropertyType : NSUInteger;
typedef enum MDLMaterialPropertyType MDLMaterialPropertyType;

/// What a property is made of.
enum MDLMaterialPropertyType : NSUInteger {
    /// Nothing.
    MDLMaterialPropertyTypeNone = 0,
    /// Text.
    MDLMaterialPropertyTypeString,
    /// A URL.
    MDLMaterialPropertyTypeURL,
    /// An image.
    MDLMaterialPropertyTypeTexture,
    /// A color.
    MDLMaterialPropertyTypeColor,
    /// A number.
    MDLMaterialPropertyTypeFloat,
    /// Two numbers.
    MDLMaterialPropertyTypeFloat2,
    /// Three numbers.
    MDLMaterialPropertyTypeFloat3,
    /// Four numbers.
    MDLMaterialPropertyTypeFloat4,
    /// A matrix of four rows and columns.
    MDLMaterialPropertyTypeMatrix44,
    /// Data.
    MDLMaterialPropertyTypeBuffer
};
enum __attribute__((enum_extensibility(open))) MDLMaterialTextureWrapMode : NSUInteger;
typedef enum MDLMaterialTextureWrapMode MDLMaterialTextureWrapMode;

/// What is outside of an image.
enum MDLMaterialTextureWrapMode : NSUInteger {
    /// Its edge.
    MDLMaterialTextureWrapModeClamp,
    /// The image again.
    MDLMaterialTextureWrapModeRepeat,
    /// The image again, mirrored.
    MDLMaterialTextureWrapModeMirror
};
enum __attribute__((enum_extensibility(open))) MDLMaterialTextureFilterMode : NSUInteger;
typedef enum MDLMaterialTextureFilterMode MDLMaterialTextureFilterMode;

/// What is between pixels.
enum MDLMaterialTextureFilterMode : NSUInteger {
    /// The nearest pixel.
    MDLMaterialTextureFilterModeNearest,
    /// Something of all that are near.
    MDLMaterialTextureFilterModeLinear
};
enum __attribute__((enum_extensibility(open))) MDLMaterialMipMapFilterMode : NSUInteger;
typedef enum MDLMaterialMipMapFilterMode MDLMaterialMipMapFilterMode;

/// What is between two sizes of an image.
enum MDLMaterialMipMapFilterMode : NSUInteger {
    /// The nearest size.
    MDLMaterialMipMapFilterModeNearest,
    /// Something of both.
    MDLMaterialMipMapFilterModeLinear
};

/// How an image is read.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTextureFilter : NSObject
/// What is to its left and right.
@property (assign, nonatomic) MDLMaterialTextureWrapMode sWrapMode;
/// What is above and below it.
@property (assign, nonatomic) MDLMaterialTextureWrapMode tWrapMode;
/// What is before and behind it.
@property (assign, nonatomic) MDLMaterialTextureWrapMode rWrapMode;
/// What is between pixels when it is made smaller.
@property (assign, nonatomic) MDLMaterialTextureFilterMode minFilter;
/// What is between pixels when it is made larger.
@property (assign, nonatomic) MDLMaterialTextureFilterMode magFilter;
/// What is between two of its sizes.
@property (assign, nonatomic) MDLMaterialMipMapFilterMode mipFilter;
@end

/// An image and how to read it.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLTextureSampler : NSObject
/// The image.
@property (retain, nonatomic, nullable) MDLTexture *texture;
/// How to read it.
@property (retain, nonatomic, nullable) MDLTextureFilter *hardwareFilter;
/// How it is moved, turned and stretched.
@property (retain, nonatomic, nullable) MDLTransform *transform;
@end

/// One thing about a material.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMaterialProperty : NSObject <MDLNamed, NSCopying>
/// Makes one that is for nothing.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one without a value.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic __attribute__((objc_designated_initializer));
/// Makes one that is a number.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float:(float)value;
/// Makes one of two numbers.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float2:(vector_float2)value;
/// Makes one of three numbers.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float3:(vector_float3)value;
/// Makes one of four numbers.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic float4:(vector_float4)value;
/// Makes one that is a matrix.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic matrix4x4:(matrix_float4x4)value;
/// Makes one that is a URL.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic URL:(nullable NSURL *)URL;
/// Makes one that is text.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic string:(nullable NSString *)string;
/// Makes one that is an image.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic textureSampler:(nullable MDLTextureSampler *)textureSampler;
/// Makes one that is a color.
- (nonnull instancetype)initWithName:(nonnull NSString *)name semantic:(MDLMaterialSemantic)semantic color:(nonnull CGColorRef)color;
/// Takes everything but the name from another.
- (void)setProperties:(nonnull MDLMaterialProperty *)property;
/// What it is for.
@property (assign, nonatomic) MDLMaterialSemantic semantic;
/// What it is made of.
@property (assign, nonatomic) MDLMaterialPropertyType type;
/// Its name.
@property (copy, nonatomic) NSString * _Nonnull name;
/// The text.
@property (copy, nonatomic, nullable) NSString *stringValue;
/// The URL.
@property (copy, nonatomic, nullable) NSURL *URLValue;
/// The image.
@property (retain, nonatomic, nullable) MDLTextureSampler *textureSamplerValue;
/// The color.
@property (nonatomic, nullable) CGColorRef color;
/// The number.
@property (assign, nonatomic) float floatValue;
/// The two numbers.
@property (assign, nonatomic) vector_float2 float2Value;
/// The three numbers.
@property (assign, nonatomic) vector_float3 float3Value;
/// The four numbers.
@property (assign, nonatomic) vector_float4 float4Value;
/// The matrix.
@property (assign, nonatomic) matrix_float4x4 matrix4x4;
/// How bright the color is.
@property (assign, nonatomic) float luminance;
@end

/// Gives the value of one property to another.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyConnection : NSObject <MDLNamed>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from a property to another.
- (nonnull instancetype)initWithOutput:(nonnull MDLMaterialProperty *)output input:(nonnull MDLMaterialProperty *)input;
/// The property that gives.
@property (readonly, nonatomic, weak) MDLMaterialProperty * _Nullable output;
/// The property that takes.
@property (readonly, nonatomic, weak) MDLMaterialProperty * _Nullable input;
@end

/// Works out properties from others.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyNode : NSObject <MDLNamed>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one that calls a function.
- (nonnull instancetype)initWithInputs:(nonnull NSArray<MDLMaterialProperty *> *)inputs outputs:(nonnull NSArray<MDLMaterialProperty *> *)outputs evaluationFunction:(nonnull void (^)(MDLMaterialPropertyNode * _Nonnull))function;
/// Works out the properties.
@property (copy, nonatomic) void (^ _Nonnull evaluationFunction)(MDLMaterialPropertyNode * _Nonnull);
/// What it needs.
@property (readonly, nonatomic) NSArray<MDLMaterialProperty *> * _Nonnull inputs;
/// What it works out.
@property (readonly, nonatomic) NSArray<MDLMaterialProperty *> * _Nonnull outputs;
@end

/// Several of these that belong together.
API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0)) __attribute__((visibility("default")))
@interface MDLMaterialPropertyGraph : MDLMaterialPropertyNode
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one.
- (nonnull instancetype)initWithNodes:(nonnull NSArray<MDLMaterialPropertyNode *> *)nodes connections:(nonnull NSArray<MDLMaterialPropertyConnection *> *)connections;
/// Works out everything, in the right order.
- (void)evaluate;
/// What works things out.
@property (readonly, nonatomic) NSArray<MDLMaterialPropertyNode *> * _Nonnull nodes;
/// What gives values to others.
@property (readonly, nonatomic) NSArray<MDLMaterialPropertyConnection *> * _Nonnull connections;
@end

/// How a material throws light back.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLScatteringFunction : NSObject <MDLNamed>
/// Its name.
@property (copy, nonatomic) NSString * _Nonnull name;
/// The color.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull baseColor;
/// How much light it gives.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull emission;
/// How much it shines.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specular;
/// How much it bends light.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull materialIndexOfRefraction;
/// How much what is around it bends light.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull interfaceIndexOfRefraction;
/// Which way it faces.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull normal;
/// How little light from all around comes there.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull ambientOcclusion;
/// How much that counts.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull ambientOcclusionScale;
@end

/// How real materials throw light back.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLPhysicallyPlausibleScatteringFunction : MDLScatteringFunction
/// The version of the model.
@property (readonly, nonatomic) NSInteger version;
/// How much light goes in and comes out elsewhere.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull subsurface;
/// How much it is like metal.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull metallic;
/// How much it shines.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specularAmount;
/// How much the shining has the color of the material.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull specularTint;
/// How rough it is.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull roughness;
/// How much the shining is drawn out to one side.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull anisotropic;
/// To which side.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull anisotropicRotation;
/// How much it shines at its edges, like cloth.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull sheen;
/// How much that has the color of the material.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull sheenTint;
/// How much lacquer is on it.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull clearcoat;
/// How smooth the lacquer is.
@property (readonly, retain, nonatomic) MDLMaterialProperty * _Nonnull clearcoatGloss;
@end

enum __attribute__((enum_extensibility(open))) MDLMaterialFace : NSUInteger;
typedef enum MDLMaterialFace MDLMaterialFace;

/// Which side of a face can be seen.
enum MDLMaterialFace : NSUInteger {
    /// The front.
    MDLMaterialFaceFront = 0,
    /// The back.
    MDLMaterialFaceBack,
    /// Both.
    MDLMaterialFaceDoubleSided
};

/// What a surface looks like.
API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0)) __attribute__((visibility("default")))
@interface MDLMaterial : NSObject <MDLNamed, NSFastEnumeration>
/// Makes one that throws light back in some way.
- (nonnull instancetype)initWithName:(nonnull NSString *)name scatteringFunction:(nonnull MDLScatteringFunction *)scatteringFunction;
/// Adds a property, in place of one with the same name.
- (void)setProperty:(nonnull MDLMaterialProperty *)property;
/// Removes a property.
- (void)removeProperty:(nonnull MDLMaterialProperty *)property;
/// The property with a name.
- (nullable MDLMaterialProperty *)propertyNamed:(nonnull NSString *)name;
/// The first property that is for something.
- (nullable MDLMaterialProperty *)propertyWithSemantic:(MDLMaterialSemantic)semantic;
/// All properties that are for something.
- (nonnull NSArray<MDLMaterialProperty *> *)propertiesWithSemantic:(MDLMaterialSemantic)semantic API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Removes all properties.
- (void)removeAllProperties;
/// Finds the files of images that are only named.
- (void)resolveTexturesWithResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// Reads the images that are only named.
- (void)loadTexturesUsingResolver:(nonnull id<MDLAssetResolver>)resolver API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0));
/// How it throws light back.
@property (readonly, retain, nonatomic) MDLScatteringFunction * _Nonnull scatteringFunction;
/// Its name.
@property (copy, nonatomic) NSString * _Nonnull name;
/// The one that has what this one lacks.
@property (retain, nonatomic, nullable) MDLMaterial *baseMaterial;
/// The property at an index, for subscripts.
- (nullable MDLMaterialProperty *)objectAtIndexedSubscript:(NSUInteger)idx;
/// The property with a name, for subscripts.
- (nullable MDLMaterialProperty *)objectForKeyedSubscript:(nonnull NSString *)name;
/// How many properties it has.
@property (readonly, nonatomic) NSUInteger count;
/// Which side can be seen.
@property (nonatomic) MDLMaterialFace materialFace;
@end

#ifdef __cplusplus
}
#endif
