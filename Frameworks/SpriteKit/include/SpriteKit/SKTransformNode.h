#pragma once
#import <SpriteKit/SpriteKit.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
#if !defined(__MAC_10_13) && !defined(__IPHONE_11_0) && !defined(__WATCHOS_4_0) && !defined(__TVOS_11_0)
typedef struct {  vector_float4 vector; } simd_quatf;
#endif
/// A node that turns its children in three dimensions and shows them flattened, seen straight on with no perspective.
/// Tilting about x or y foreshortens the children; the node's scale applies after the turn. Nothing is sorted or lit by depth.
/// See https://developer.apple.com/documentation/spritekit/sktransformnode
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKTransformNode : SKNode
/// The turn about the x axis, in radians. Together with `yRotation` and `zRotation` it builds the node's rotation.
@property (nonatomic) CGFloat xRotation;
/// The turn about the y axis, in radians.
@property (nonatomic) CGFloat yRotation;
/// Sets the turns about x, y and z at once, in radians.
- (void)setEulerAngles:(vector_float3)euler;
/// The current rotation as turns about x, y and z, in radians.
- (vector_float3)eulerAngles;
/// Replaces the rotation with the one a 3x3 matrix describes.
- (void)setRotationMatrix:(matrix_float3x3)rotationMatrix;
/// The current rotation as a 3x3 matrix.
- (matrix_float3x3)rotationMatrix;
/// Replaces the rotation with the one a unit quaternion describes.
- (void)setQuaternion:(simd_quatf)quaternion;
/// The current rotation as a unit quaternion.
- (simd_quatf)quaternion;
@end
NS_ASSUME_NONNULL_END
