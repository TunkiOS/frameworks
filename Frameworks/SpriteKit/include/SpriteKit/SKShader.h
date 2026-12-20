#pragma once
#import <SpriteKit/SpriteKitBase.h>
@class SKUniform, SKAttribute;
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// The shader class.
SK_EXPORT @interface SKShader : NSObject <NSCopying, NSSecureCoding>
/// Instance method: init with source.
- (instancetype)initWithSource:(NSString *)source;
/// Instance method: init with source uniforms.
- (instancetype)initWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Class method: shader.
+ (instancetype)shader;
/// Class method: shader with source.
+ (instancetype)shaderWithSource:(NSString *)source;
/// Class method: shader with source uniforms.
+ (instancetype)shaderWithSource:(NSString *)source uniforms:(NSArray<SKUniform*> *)uniforms;
/// Class method: shader with file named.
+ (instancetype)shaderWithFileNamed:(NSString *)name;
/// The source.
@property (copy, nullable) NSString *source;
/// The uniforms.
@property (copy) NSArray<SKUniform*> *uniforms;
/// Instance method: add uniform.
- (void)addUniform:(SKUniform *)uniform;
/// Instance method: uniform named.
- (nullable SKUniform *)uniformNamed:(NSString *)name;
/// Instance method: remove uniform named.
- (void)removeUniformNamed:(NSString *)name;
/// The attributes.
@property (nonatomic, copy, nonnull) NSArray<SKAttribute*> *attributes API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));;
@end
NS_ASSUME_NONNULL_END
