#pragma once
#import <SpriteKit/SpriteKit.h>
#import <simd/simd.h>
NS_ASSUME_NONNULL_BEGIN
#if !defined(__MAC_10_13) && !defined(__IPHONE_11_0) && !defined(__WATCHOS_4_0) && !defined(__TVOS_11_0)
typedef struct {  vector_float4 vector; } simd_quatf;
#endif
/// The transform node class.
API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13)) SK_EXPORT @interface SKTransformNode : SKNode
/// The x rotation.
@property (nonatomic) CGFloat xRotation;
/// The y rotation.
@property (nonatomic) CGFloat yRotation;
/// Instance method: set euler angles.
- (void)setEulerAngles:(vector_float3)euler;
/// Instance method: euler angles.
- (vector_float3)eulerAngles;
/// Instance method: set rotation matrix.
- (void)setRotationMatrix:(matrix_float3x3)rotationMatrix;
/// Instance method: rotation matrix.
- (matrix_float3x3)rotationMatrix;
/// Instance method: set quaternion.
- (void)setQuaternion:(simd_quatf)quaternion;
/// Instance method: quaternion.
- (simd_quatf)quaternion;
@end
NS_ASSUME_NONNULL_END
