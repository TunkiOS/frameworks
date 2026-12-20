#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
#import <simd/simd.h>
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
#import <GLKit/GLKMath.h>
#endif
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKUniformType) {
    /// Uniform type none.
    SKUniformTypeNone               =    0,
    /// Uniform type float.
    SKUniformTypeFloat              =    1,
    /// Uniform type float vector2.
    SKUniformTypeFloatVector2       =    2,
    /// Uniform type float vector3.
    SKUniformTypeFloatVector3       =    3,
    /// Uniform type float vector4.
    SKUniformTypeFloatVector4       =    4,
    /// Uniform type float matrix2.
    SKUniformTypeFloatMatrix2       =    5,
    /// Uniform type float matrix3.
    SKUniformTypeFloatMatrix3       =    6,
    /// Uniform type float matrix4.
    SKUniformTypeFloatMatrix4       =    7,
    /// Uniform type texture.
    SKUniformTypeTexture            =    8,
} NS_ENUM_AVAILABLE(10_10, 8_0);
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// The uniform class.
SK_EXPORT @interface SKUniform : NSObject <NSCopying, NSSecureCoding>
/// Class method: uniform with name.
+ (instancetype)uniformWithName:(NSString *)name;
/// Class method: uniform with name texture.
+ (instancetype)uniformWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Class method: uniform with name float.
+ (instancetype)uniformWithName:(NSString *)name float:(float)value;
/// Class method: uniform with name vector float2.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: uniform with name vector float3.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: uniform with name vector float4.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: uniform with name matrix float2x2.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: uniform with name matrix float3x3.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Class method: uniform with name matrix float4x4.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The name (read only).
@property (nonatomic, readonly) NSString *name;
/// The uniform type (read only).
@property (nonatomic, readonly) SKUniformType uniformType;
/// The texture value.
@property (nonatomic, retain, nullable) SKTexture *textureValue;
/// The float value.
@property (nonatomic) float floatValue;
/// The vector float2 value.
@property (nonatomic) vector_float2 vectorFloat2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The vector float3 value.
@property (nonatomic) vector_float3 vectorFloat3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The vector float4 value.
@property (nonatomic) vector_float4 vectorFloat4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The matrix float2x2 value.
@property (nonatomic) matrix_float2x2 matrixFloat2x2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The matrix float3x3 value.
@property (nonatomic) matrix_float3x3 matrixFloat3x3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The matrix float4x4 value.
@property (nonatomic) matrix_float4x4 matrixFloat4x4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name.
- (instancetype)initWithName:(NSString *)name;
/// Instance method: init with name texture.
- (instancetype)initWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Instance method: init with name float.
- (instancetype)initWithName:(NSString *)name float:(float)value;
/// Instance method: init with name vector float2.
- (instancetype)initWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name vector float3.
- (instancetype)initWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name vector float4.
- (instancetype)initWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name matrix float2x2.
- (instancetype)initWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name matrix float3x3.
- (instancetype)initWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Instance method: init with name matrix float4x4.
- (instancetype)initWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
/// The float vector2 value.
@property GLKVector2 floatVector2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The float vector3 value.
@property GLKVector3 floatVector3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The float vector4 value.
@property GLKVector4 floatVector4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The float matrix2 value.
@property GLKMatrix2 floatMatrix2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The float matrix3 value.
@property GLKMatrix3 floatMatrix3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// The float matrix4 value.
@property GLKMatrix4 floatMatrix4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float vector2.
+ (instancetype)uniformWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float vector3.
+ (instancetype)uniformWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float vector4.
+ (instancetype)uniformWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float matrix2.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float matrix3.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Class method: uniform with name float matrix4.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float vector2.
- (instancetype)initWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float vector3.
- (instancetype)initWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float vector4.
- (instancetype)initWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float matrix2.
- (instancetype)initWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float matrix3.
- (instancetype)initWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Instance method: init with name float matrix4.
- (instancetype)initWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
#endif
@end
NS_ASSUME_NONNULL_END
