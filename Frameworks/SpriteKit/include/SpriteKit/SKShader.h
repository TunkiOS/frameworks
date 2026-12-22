#pragma once
#import <SpriteKit/SpriteKitBase.h>
@class SKUniform, SKAttribute;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A fragment program, written in GLSL ES, that computes the color of each pixel of the node it is attached to.
/// Ours runs the source through a GLSL interpreter in the CPU renderer; the module README lists what the interpreter supports. A source it cannot run draws the node as the default shading would.
/// See https://developer.apple.com/documentation/spritekit/skshader
SK_EXPORT @interface SKShader : NSObject <NSCopying, NSSecureCoding>
/// Makes a shader from fragment program text.
- (instancetype)initWithSource:(NSString *)source;
/// Makes a shader from fragment program text and the uniforms it reads.
- (instancetype)initWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Makes a shader with no program text; set `source` before using it.
+ (instancetype)shader;
/// Class form of `initWithSource:`.
+ (instancetype)shaderWithSource:(NSString *)source;
/// Class form of `initWithSource:uniforms:`.
+ (instancetype)shaderWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Makes a shader from a program file in the main bundle; a name without extension looks for `.fsh`. A missing file is logged and gives a shader with no source.
+ (instancetype)shaderWithFileNamed:(NSString *)name;
/// The fragment program text. Changing it takes effect the next time a node using the shader is drawn.
@property (copy, nullable) NSString *source;
/// The uniforms the program reads: values shared by every node that uses this shader. Setting the list adds each uniform in turn, so later duplicates replace earlier ones.
@property (copy) NSArray<SKUniform*> *uniforms;
/// Adds a uniform to the list. A uniform with the same name as one already there replaces it, and the duplicate is logged.
- (void)addUniform:(SKUniform *)uniform;
/// The uniform with this name, or nil.
- (nullable SKUniform *)uniformNamed:(NSString *)name;
/// Takes the uniform with this name out of the list, if there is one.
- (void)removeUniformNamed:(NSString *)name;
/// The attributes the program reads: values each node that uses the shader sets for itself.
@property (nonatomic, copy, nonnull) NSArray<SKAttribute*> *attributes API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
