#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNMaterial;
@class SCNNode;
@class SCNRenderer;
@class SCNProgram;
@protocol MTLLibrary;
@protocol SCNProgramDelegate;
@protocol SCNShadable;
/// Where the program's own code goes in a shader.
typedef NSString *SCNShaderModifierEntryPoint __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNBufferFrequency : NSInteger;
typedef enum SCNBufferFrequency SCNBufferFrequency;

/// How often a buffer is filled.
enum API_AVAILABLE(macos(10.11), ios(9.0)) SCNBufferFrequency : NSInteger {
    /// Once a frame.
    SCNBufferFrequencyPerFrame = 0,
    /// For each node.
    SCNBufferFrequencyPerNode = 1,
    /// For each geometry or material.
    SCNBufferFrequencyPerShadable = 2
};

/// Takes the bytes for a buffer.
@protocol SCNBufferStream <NSObject>
/// Writes bytes.
- (void)writeBytes:(nonnull const void *)bytes length:(NSUInteger)length;
@end

/// Fills a buffer.
typedef void (^SCNBufferBindingBlock)(id<SCNBufferStream> _Nonnull __strong, SCNNode * _Nonnull __strong, id<SCNShadable> _Nonnull __strong, SCNRenderer * _Nonnull);
/// Gives a shader's symbol its value.
typedef void (^SCNBindingBlock)(unsigned int, unsigned int, SCNNode * _Nullable __strong, SCNRenderer * _Nonnull);

/// What can be drawn with shaders of the program's own. They are kept; the usual ones draw.
@protocol SCNShadable <NSObject>
@optional
/// The shaders to draw with.
@property (retain, nonatomic, nullable) SCNProgram *program API_UNAVAILABLE(watchos);
/// Keeps a block that gives a shader's symbol its value.
- (void)handleBindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
/// Keeps a block to run after a symbol is used.
- (void)handleUnbindingOfSymbol:(nonnull NSString *)symbol usingBlock:(nullable SCNBindingBlock)block API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(watchos);
/// Code for the usual shaders, by where it goes.
@property (copy, nonatomic, nullable) NSDictionary<SCNShaderModifierEntryPoint,NSString *> *shaderModifiers API_AVAILABLE(macos(10.9));
/// The least version of Metal's language that code needs.
@property (retain, nonatomic, nullable) NSNumber *minimumLanguageVersion API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
@end

/// Which texture coordinates a symbol is for.
__attribute__((visibility("default"))) extern NSString *const SCNProgramMappingChannelKey API_UNAVAILABLE(watchos);

/// Shaders in place of the usual ones. They are kept, and don't draw here.
API_UNAVAILABLE(watchos) __attribute__((visibility("default")))
@interface SCNProgram : NSObject <NSCopying, NSSecureCoding>
/// Makes an empty one.
+ (nonnull instancetype)program;
/// The source of the vertex shader.
@property (copy, nonatomic, nullable) NSString *vertexShader;
/// The source of the fragment shader.
@property (copy, nonatomic, nullable) NSString *fragmentShader;
/// The source of the shader that says how to divide.
@property (copy, nonatomic, nullable) NSString *tessellationControlShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// The source of the shader that places what is divided.
@property (copy, nonatomic, nullable) NSString *tessellationEvaluationShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// The source of the geometry shader.
@property (copy, nonatomic, nullable) NSString *geometryShader API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos, visionos);
/// The name of the vertex function in the library.
@property (copy, nonatomic, nullable) NSString *vertexFunctionName API_AVAILABLE(ios(9.0), macos(10.11));
/// The name of the fragment function in the library.
@property (copy, nonatomic, nullable) NSString *fragmentFunctionName API_AVAILABLE(ios(9.0), macos(10.11));
/// Keeps a block that fills a buffer.
- (void)handleBindingOfBufferNamed:(nonnull NSString *)name frequency:(SCNBufferFrequency)frequency usingBlock:(nonnull SCNBufferBindingBlock)block API_AVAILABLE(macos(10.11), ios(9.0));
/// Whether what it draws hides what is behind.
@property (getter=isOpaque, nonatomic) BOOL opaque API_AVAILABLE(macos(10.10));
/// Says what a symbol is for.
- (void)setSemantic:(nullable NSString *)semantic forSymbol:(nonnull NSString *)symbol options:(nullable NSDictionary<NSString *,id> *)options;
/// What a symbol is for.
- (nullable NSString *)semanticForSymbol:(nonnull NSString *)symbol;
/// Told of its mistakes.
@property (assign, nonatomic, nullable) id<SCNProgramDelegate> delegate;
/// The Metal library with its functions.
@property (retain, nonatomic, nullable) id<MTLLibrary> library API_AVAILABLE(ios(9.0), macos(10.11));
@end

/// Helps a program's shaders.
API_UNAVAILABLE(watchos)
@protocol SCNProgramDelegate <NSObject>
@optional
/// Gives a symbol its value; false leaves it to SceneKit.
- (BOOL)program:(nonnull SCNProgram *)program bindValueForSymbol:(nonnull NSString *)symbol atLocation:(unsigned int)location programID:(unsigned int)programID renderer:(nonnull SCNRenderer *)renderer API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// A symbol has been used.
- (void)program:(nonnull SCNProgram *)program unbindValueForSymbol:(nonnull NSString *)symbol atLocation:(unsigned int)location programID:(unsigned int)programID renderer:(nonnull SCNRenderer *)renderer API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
/// The shaders have a mistake.
- (void)program:(nonnull SCNProgram *)program handleError:(nonnull NSError *)error;
/// Whether what is drawn hides what is behind.
- (BOOL)programIsOpaque:(nonnull SCNProgram *)program API_DEPRECATED("No longer supported.", macos(10.8, 10.10)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst, visionos);
@end

/// Where vertices are moved.
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointGeometry API_AVAILABLE(macos(10.9));
/// Where the surface is described, before light.
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointSurface API_AVAILABLE(macos(10.9));
/// Where each light's part is worked out.
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointLightingModel API_AVAILABLE(macos(10.9));
/// Where the last color is made.
__attribute__((visibility("default"))) extern const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointFragment API_AVAILABLE(macos(10.9));

#ifdef __cplusplus
}
#endif
