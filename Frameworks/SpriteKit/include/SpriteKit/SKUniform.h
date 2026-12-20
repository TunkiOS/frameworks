#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <SpriteKit/SKTexture.h>
#import <simd/simd.h>
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
#import <GLKit/GLKMath.h>
#endif
/// The kind of value stored in a shader uniform.
typedef NS_ENUM(NSInteger, SKUniformType) {
    /// No value type has been set.
    SKUniformTypeNone               =    0,
    /// A single float.
    SKUniformTypeFloat              =    1,
    /// A two-component float vector.
    SKUniformTypeFloatVector2       =    2,
    /// A three-component float vector.
    SKUniformTypeFloatVector3       =    3,
    /// A four-component float vector.
    SKUniformTypeFloatVector4       =    4,
    /// A 2x2 float matrix.
    SKUniformTypeFloatMatrix2       =    5,
    /// A 3x3 float matrix.
    SKUniformTypeFloatMatrix3       =    6,
    /// A 4x4 float matrix.
    SKUniformTypeFloatMatrix4       =    7,
    /// A texture reference.
    SKUniformTypeTexture            =    8,
} NS_ENUM_AVAILABLE(10_10, 8_0);
NS_ASSUME_NONNULL_BEGIN
NS_CLASS_AVAILABLE(10_10, 8_0)
/// A named value that is passed to a shader and can be read there as a uniform.
SK_EXPORT @interface SKUniform : NSObject <NSCopying, NSSecureCoding>
/// Creates a uniform with the given name and no value yet.
+ (instancetype)uniformWithName:(NSString *)name;
/// Creates a texture-valued uniform with the given name.
+ (instancetype)uniformWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Creates a float-valued uniform with the given name.
+ (instancetype)uniformWithName:(NSString *)name float:(float)value;
/// Creates a uniform holding a two-component float vector.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a uniform holding a three-component float vector.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a uniform holding a four-component float vector.
+ (instancetype)uniformWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a uniform holding a 2x2 float matrix.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a uniform holding a 3x3 float matrix.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Creates a uniform holding a 4x4 float matrix.
+ (instancetype)uniformWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The name by which a shader refers to this uniform.
@property (nonatomic, readonly) NSString *name;
/// The kind of value currently stored; it changes when a value of another kind is assigned.
@property (nonatomic, readonly) SKUniformType uniformType;
/// The texture held by a texture-typed uniform.
@property (nonatomic, retain, nullable) SKTexture *textureValue;
/// The float held by a float-typed uniform.
@property (nonatomic) float floatValue;
/// The two-component vector held by this uniform.
@property (nonatomic) vector_float2 vectorFloat2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The three-component vector held by this uniform.
@property (nonatomic) vector_float3 vectorFloat3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The four-component vector held by this uniform.
@property (nonatomic) vector_float4 vectorFloat4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The 2x2 matrix held by this uniform.
@property (nonatomic) matrix_float2x2 matrixFloat2x2Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The 3x3 matrix held by this uniform.
@property (nonatomic) matrix_float3x3 matrixFloat3x3Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// The 4x4 matrix held by this uniform.
@property (nonatomic) matrix_float4x4 matrixFloat4x4Value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform with the given name and no value yet.
- (instancetype)initWithName:(NSString *)name;
/// Initializes a texture-valued uniform with the given name.
- (instancetype)initWithName:(NSString *)name texture:(nullable SKTexture*)texture;
/// Initializes a float-valued uniform with the given name.
- (instancetype)initWithName:(NSString *)name float:(float)value;
/// Initializes a uniform holding a two-component float vector.
- (instancetype)initWithName:(NSString *)name vectorFloat2:(vector_float2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform holding a three-component float vector.
- (instancetype)initWithName:(NSString *)name vectorFloat3:(vector_float3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform holding a four-component float vector.
- (instancetype)initWithName:(NSString *)name vectorFloat4:(vector_float4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform holding a 2x2 float matrix.
- (instancetype)initWithName:(NSString *)name matrixFloat2x2:(matrix_float2x2)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform holding a 3x3 float matrix.
- (instancetype)initWithName:(NSString *)name matrixFloat3x3:(matrix_float3x3)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
/// Initializes a uniform holding a 4x4 float matrix.
- (instancetype)initWithName:(NSString *)name matrixFloat4x4:(matrix_float4x4)value API_AVAILABLE(ios(10.0), tvos(10.0), watchos(3.0), macos(10.12));
#if !TARGET_OS_MACCATALYST && __has_include(<GLKit/GLKMath.h>)
/// Deprecated GLKit form of the two-component vector value.
@property GLKVector2 floatVector2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated GLKit form of the three-component vector value.
@property GLKVector3 floatVector3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated GLKit form of the four-component vector value.
@property GLKVector4 floatVector4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated GLKit form of the 2x2 matrix value.
@property GLKMatrix2 floatMatrix2Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated GLKit form of the 3x3 matrix value.
@property GLKMatrix3 floatMatrix3Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated GLKit form of the 4x4 matrix value.
@property GLKMatrix4 floatMatrix4Value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit two-component vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit three-component vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit four-component vector.
+ (instancetype)uniformWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit 2x2 matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit 3x3 matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: creates a uniform from a GLKit 4x4 matrix.
+ (instancetype)uniformWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit two-component vector.
- (instancetype)initWithName:(NSString *)name floatVector2:(GLKVector2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit three-component vector.
- (instancetype)initWithName:(NSString *)name floatVector3:(GLKVector3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit four-component vector.
- (instancetype)initWithName:(NSString *)name floatVector4:(GLKVector4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit 2x2 matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix2:(GLKMatrix2)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit 3x3 matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix3:(GLKMatrix3)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
/// Deprecated: initializes a uniform from a GLKit 4x4 matrix.
- (instancetype)initWithName:(NSString *)name floatMatrix4:(GLKMatrix4)value NS_DEPRECATED(10_8, 10_12, 7_0, 10_0);
#endif
@end
NS_ASSUME_NONNULL_END
