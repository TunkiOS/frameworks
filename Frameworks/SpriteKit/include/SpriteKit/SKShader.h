#pragma once
#import <SpriteKit/SpriteKitBase.h>
@class SKUniform, SKAttribute;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A custom fragment shader, written in a GLSL-like language, that replaces how a node is drawn.
SK_EXPORT @interface SKShader : NSObject <NSCopying, NSSecureCoding>
/// Initializes a shader from source code.
- (instancetype)initWithSource:(NSString *)source;
/// Initializes a shader from source code and a set of uniforms.
- (instancetype)initWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Creates a shader with no source, which draws the node normally.
+ (instancetype)shader;
/// Creates a shader from source code.
+ (instancetype)shaderWithSource:(NSString *)source;
/// Creates a shader from source code and a set of uniforms.
+ (instancetype)shaderWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Creates a shader from a source file in the app bundle.
+ (instancetype)shaderWithFileNamed:(NSString *)name;
/// The shader source code.
@property (copy, nullable) NSString *source;
/// The named values passed from the app into the shader.
@property (copy) NSArray<SKUniform*> *uniforms;
/// Adds a uniform, replacing any existing uniform of the same name.
- (void)addUniform:(SKUniform *)uniform;
/// Returns the uniform with the given name, or nil if there is none.
- (nullable SKUniform *)uniformNamed:(NSString *)name;
/// Removes the uniform with the given name.
- (void)removeUniformNamed:(NSString *)name;
/// The per-node attributes the shader reads.
@property (nonatomic, copy, nonnull) NSArray<SKAttribute*> *attributes API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
