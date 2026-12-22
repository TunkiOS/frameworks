#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
/// The kind of value a shader attribute holds. Ours reads the half-precision kinds as full 32-bit floats.
typedef NS_ENUM(NSInteger, SKAttributeType) {
    /// No kind; a shader cannot read an attribute of this type.
    SKAttributeTypeNone                 =    0,
    /// One `float`.
    SKAttributeTypeFloat                =    1,
    /// A `vec2` of floats.
    SKAttributeTypeVectorFloat2         =    2,
    /// A `vec3` of floats.
    SKAttributeTypeVectorFloat3         =    3,
    /// A `vec4` of floats.
    SKAttributeTypeVectorFloat4         =    4,
    /// One half-precision float.
    SKAttributeTypeHalfFloat            =    5,
    /// Two half-precision floats.
    SKAttributeTypeVectorHalfFloat2     =    6,
    /// Three half-precision floats.
    SKAttributeTypeVectorHalfFloat3     =    7,
    /// Four half-precision floats.
    SKAttributeTypeVectorHalfFloat4     =    8,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_CLASS_AVAILABLE(10_11, 9_0)
/// The name and kind of a value a shader reads that each node sets for itself, so many nodes can share one shader with different inputs.
/// See https://developer.apple.com/documentation/spritekit/skattribute
SK_EXPORT @interface SKAttribute : NSObject <NSSecureCoding>
/// Class form of `initWithName:type:`.
+ (instancetype)attributeWithName:(NSString*)name type:(SKAttributeType)type;
/// Makes an attribute with the name the shader source uses for it and the kind of value it holds.
- (instancetype)initWithName:(NSString*)name type:(SKAttributeType)type NS_DESIGNATED_INITIALIZER;
/// The name the shader source uses for the attribute.
@property (readonly, nonatomic) NSString *name;
/// The kind of value the attribute holds.
@property (readonly, nonatomic) SKAttributeType type;
@end
NS_CLASS_AVAILABLE(10_11, 9_0)
/// The value one node gives a shader attribute: a float or a vector of two to four floats.
/// See https://developer.apple.com/documentation/spritekit/skattributevalue
SK_EXPORT @interface SKAttributeValue : NSObject <NSSecureCoding>
/// A value holding one float.
+ (instancetype)valueWithFloat:(float)value;
/// A value holding a two-float vector.
+ (instancetype)valueWithVectorFloat2:(vector_float2)value;
/// A value holding a three-float vector.
+ (instancetype)valueWithVectorFloat3:(vector_float3)value;
/// A value holding a four-float vector.
+ (instancetype)valueWithVectorFloat4:(vector_float4)value;
/// Makes a value that holds nothing yet; a shader sees no value for it until one is set.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The value's first component. Setting it on an empty value makes it a single float.
@property (nonatomic) float floatValue;
/// The value's first two components. Setting it on an empty value makes it a two-float vector.
@property (nonatomic) vector_float2 vectorFloat2Value;
/// The value's first three components. Setting it on an empty value makes it a three-float vector.
@property (nonatomic) vector_float3 vectorFloat3Value;
/// All four components. Setting it on an empty value makes it a four-float vector.
@property (nonatomic) vector_float4 vectorFloat4Value;
@end
NS_ASSUME_NONNULL_END
