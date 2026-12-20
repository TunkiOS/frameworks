#pragma once
#import <SpriteKit/SpriteKitBase.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKAttributeType) {
    /// Attribute type none.
    SKAttributeTypeNone                 =    0,
    /// Attribute type float.
    SKAttributeTypeFloat                =    1,
    /// Attribute type vector float2.
    SKAttributeTypeVectorFloat2         =    2,
    /// Attribute type vector float3.
    SKAttributeTypeVectorFloat3         =    3,
    /// Attribute type vector float4.
    SKAttributeTypeVectorFloat4         =    4,
    /// Attribute type half float.
    SKAttributeTypeHalfFloat            =    5,
    /// Attribute type vector half float2.
    SKAttributeTypeVectorHalfFloat2     =    6,
    /// Attribute type vector half float3.
    SKAttributeTypeVectorHalfFloat3     =    7,
    /// Attribute type vector half float4.
    SKAttributeTypeVectorHalfFloat4     =    8,
} NS_ENUM_AVAILABLE(10_11, 9_0);
NS_CLASS_AVAILABLE(10_11, 9_0)
/// The attribute class.
SK_EXPORT @interface SKAttribute : NSObject <NSSecureCoding>
/// Class method: attribute with name type.
+ (instancetype)attributeWithName:(NSString*)name type:(SKAttributeType)type;
/// Instance method: init with name type.
- (instancetype)initWithName:(NSString*)name type:(SKAttributeType)type NS_DESIGNATED_INITIALIZER;
/// The name (read only).
@property (readonly, nonatomic) NSString *name;
/// The type (read only).
@property (readonly, nonatomic) SKAttributeType type;
@end
NS_CLASS_AVAILABLE(10_11, 9_0)
/// The attribute value class.
SK_EXPORT @interface SKAttributeValue : NSObject <NSSecureCoding>
/// Class method: value with float.
+ (instancetype)valueWithFloat:(float)value;
/// Class method: value with vector float2.
+ (instancetype)valueWithVectorFloat2:(vector_float2)value;
/// Class method: value with vector float3.
+ (instancetype)valueWithVectorFloat3:(vector_float3)value;
/// Class method: value with vector float4.
+ (instancetype)valueWithVectorFloat4:(vector_float4)value;
/// Instance method: init.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The float value.
@property (nonatomic) float floatValue;
/// The vector float2 value.
@property (nonatomic) vector_float2 vectorFloat2Value;
/// The vector float3 value.
@property (nonatomic) vector_float3 vectorFloat3Value;
/// The vector float4 value.
@property (nonatomic) vector_float4 vectorFloat4Value;
@end
NS_ASSUME_NONNULL_END
