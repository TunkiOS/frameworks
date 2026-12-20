#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
/// The data type of a shader attribute.
typedef NS_ENUM(NSInteger, SKAttributeType) {
    /// No type; the attribute is invalid.
    SKAttributeTypeNone                 =    0,
    /// A single 32-bit float.
    SKAttributeTypeFloat                =    1,
    /// A vector of two 32-bit floats.
    SKAttributeTypeVectorFloat2         =    2,
    /// A vector of three 32-bit floats.
    SKAttributeTypeVectorFloat3         =    3,
    /// A vector of four 32-bit floats.
    SKAttributeTypeVectorFloat4         =    4,
    /// A single 16-bit float.
    SKAttributeTypeHalfFloat            =    5,
    /// A vector of two 16-bit floats.
    SKAttributeTypeVectorHalfFloat2     =    6,
    /// A vector of three 16-bit floats.
    SKAttributeTypeVectorHalfFloat3     =    7,
    /// A vector of four 16-bit floats.
    SKAttributeTypeVectorHalfFloat4     =    8,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_CLASS_AVAILABLE(10_11, 9_0)
/// Declares a per-node input that a shader can read, identified by name and type.
SK_EXPORT @interface SKAttribute : NSObject <NSSecureCoding>
/// Creates an attribute declaration with the given name and type.
+ (instancetype)attributeWithName:(NSString*)name type:(SKAttributeType)type;
/// Initializes an attribute declaration with the given name and type.
- (instancetype)initWithName:(NSString*)name type:(SKAttributeType)type NS_DESIGNATED_INITIALIZER;
/// The name the shader uses to refer to the attribute.
@property (readonly, nonatomic) NSString *name;
/// The data type of the attribute.
@property (readonly, nonatomic) SKAttributeType type;
@end
NS_CLASS_AVAILABLE(10_11, 9_0)
/// Holds the value a node supplies for a shader attribute.
SK_EXPORT @interface SKAttributeValue : NSObject <NSSecureCoding>
/// Creates a value holding a single float.
+ (instancetype)valueWithFloat:(float)value;
/// Creates a value holding a two-component float vector.
+ (instancetype)valueWithVectorFloat2:(vector_float2)value;
/// Creates a value holding a three-component float vector.
+ (instancetype)valueWithVectorFloat3:(vector_float3)value;
/// Creates a value holding a four-component float vector.
+ (instancetype)valueWithVectorFloat4:(vector_float4)value;
/// Initializes an empty attribute value.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The value as a single float.
@property (nonatomic) float floatValue;
/// The value as a two-component float vector.
@property (nonatomic) vector_float2 vectorFloat2Value;
/// The value as a three-component float vector.
@property (nonatomic) vector_float3 vectorFloat3Value;
/// The value as a four-component float vector.
@property (nonatomic) vector_float4 vectorFloat4Value;
@end
NS_ASSUME_NONNULL_END
