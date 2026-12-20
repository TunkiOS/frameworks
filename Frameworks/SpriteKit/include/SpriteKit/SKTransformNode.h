#pragma once
#import <SpriteKit/SpriteKit.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
#if !defined(__MAC_10_13) && !defined(__IPHONE_11_0) && !defined(__WATCHOS_4_0) && !defined(__TVOS_11_0)
typedef struct {  vector_float4 vector; } simd_quatf;
#endif
/// A node that rotates its children in three dimensions around the x and y axes.
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKTransformNode : SKNode
/// Rotation around the x axis in radians.
@property (nonatomic) CGFloat xRotation;
/// Rotation around the y axis in radians.
@property (nonatomic) CGFloat yRotation;
/// Sets the node's rotation from x, y and z Euler angles in radians.
- (void)setEulerAngles:(vector_float3)euler;
/// Returns the node's rotation as x, y and z Euler angles in radians.
- (vector_float3)eulerAngles;
/// Sets the node's rotation from a 3x3 rotation matrix.
- (void)setRotationMatrix:(matrix_float3x3)rotationMatrix;
/// Returns the node's rotation as a 3x3 rotation matrix.
- (matrix_float3x3)rotationMatrix;
/// Sets the node's rotation from a quaternion.
- (void)setQuaternion:(simd_quatf)quaternion;
/// Returns the node's rotation as a quaternion.
- (simd_quatf)quaternion;
@end
NS_ASSUME_NONNULL_END
