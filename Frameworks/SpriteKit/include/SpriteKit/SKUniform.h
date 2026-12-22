#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
#import <simd/simd.h>
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
#import <GLKit/GLKMath.h>
#endif
/// The kind of value a shader uniform holds, which sets the GLSL type the shader reads it as.
typedef NS_ENUM(NSInteger, SKUniformType) {
    /// No value has been given yet.
    SKUniformTypeNone               =    0,
    /// A `float`.
    SKUniformTypeFloat              =    1,
    /// A `vec2`.
    SKUniformTypeFloatVector2       =    2,
    /// A `vec3`.
    SKUniformTypeFloatVector3       =    3,
    /// A `vec4`.
    SKUniformTypeFloatVector4       =    4,
    /// A `mat2`.
    SKUniformTypeFloatMatrix2       =    5,
    /// A `mat3`.
    SKUniformTypeFloatMatrix3       =    6,
    /// A `mat4`.
    SKUniformTypeFloatMatrix4       =    7,
    /// A texture, read as a `sampler2D`.
    SKUniformTypeTexture            =    8,
} NS_ENUM_AVAILABLE(10_10, 8_0);
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A value a shader reads by name, the same for every node that uses the shader. Changing the value updates what the shader sees on the next frame.
/// The first value given fixes the uniform's type; later values of another kind are stored but read through that type.
/// See https://developer.apple.com/documentation/spritekit/skuniform
SK_EXPORT @interface SKUniform : NSObject <NSCopying, NSSecureCoding>
/// Class form of `initWithName:`.
+ (instancetype)uniformWithName:(NSString *)name;
/// Class form of `initWithName:texture:`.
+ (instancetype)uniformWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Class form of `initWithName:float:`.
+ (instancetype)uniformWithName:(NSString *)name float:(float)value;
/// Class form of `initWithName:vectorFloat2:`.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class form of `initWithName:vectorFloat3:`.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class form of `initWithName:vectorFloat4:`.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class form of `initWithName:matrixFloat2x2:`.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class form of `initWithName:matrixFloat3x3:`.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class form of `initWithName:matrixFloat4x4:`.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The name the shader source uses for the uniform.
@property (nonatomic, readonly) NSString *name;
/// The kind of value the uniform holds: none until a value is given, then the kind of that first value.
@property (nonatomic, readonly) SKUniformType uniformType;
/// The texture the uniform holds, or nil.
@property (nonatomic, retain, nullable) SKTexture *textureValue;
/// The uniform's value as one float: its first component.
@property (nonatomic) float floatValue;
/// The uniform's first two components as a vector.
@property (nonatomic) vector_float2 vectorFloat2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The uniform's first three components as a vector.
@property (nonatomic) vector_float3 vectorFloat3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The uniform's first four components as a vector.
@property (nonatomic) vector_float4 vectorFloat4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The uniform's value as a 2x2 matrix.
@property (nonatomic) matrix_float2x2 matrixFloat2x2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The uniform's value as a 3x3 matrix.
@property (nonatomic) matrix_float3x3 matrixFloat3x3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The uniform's value as a 4x4 matrix.
@property (nonatomic) matrix_float4x4 matrixFloat4x4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a uniform with the name and no value; its type is set by the first value given.
- (instancetype)initWithName:(NSString *)name;
/// Makes a texture uniform with the name.
- (instancetype)initWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Makes a float uniform with the name.
- (instancetype)initWithName:(NSString *)name float:(float)value;
/// Makes a `vec2` uniform with the name.
- (instancetype)initWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a `vec3` uniform with the name.
- (instancetype)initWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a `vec4` uniform with the name.
- (instancetype)initWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a `mat2` uniform with the name.
- (instancetype)initWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a `mat3` uniform with the name.
- (instancetype)initWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Makes a `mat4` uniform with the name.
- (instancetype)initWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
/// The value as a GLKit two-float vector; an older spelling of `vectorFloat2Value`.
@property GLKVector2 floatVector2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The value as a GLKit three-float vector; an older spelling of `vectorFloat3Value`.
@property GLKVector3 floatVector3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The value as a GLKit four-float vector; an older spelling of `vectorFloat4Value`.
@property GLKVector4 floatVector4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The value as a GLKit 2x2 matrix; an older spelling of `matrixFloat2x2Value`.
@property GLKMatrix2 floatMatrix2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The value as a GLKit 3x3 matrix; an older spelling of `matrixFloat3x3Value`.
@property GLKMatrix3 floatMatrix3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The value as a GLKit 4x4 matrix; an older spelling of `matrixFloat4x4Value`.
@property GLKMatrix4 floatMatrix4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:vectorFloat2:`, taking a GLKit vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:vectorFloat3:`, taking a GLKit vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:vectorFloat4:`, taking a GLKit vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:matrixFloat2x2:`, taking a GLKit matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:matrixFloat3x3:`, taking a GLKit matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older class form of `initWithName:matrixFloat4x4:`, taking a GLKit matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:vectorFloat2:`, taking a GLKit vector.
- (instancetype)initWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:vectorFloat3:`, taking a GLKit vector.
- (instancetype)initWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:vectorFloat4:`, taking a GLKit vector.
- (instancetype)initWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:matrixFloat2x2:`, taking a GLKit matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:matrixFloat3x3:`, taking a GLKit matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// An older form of `initWithName:matrixFloat4x4:`, taking a GLKit matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
#endif
@end
NS_ASSUME_NONNULL_END
