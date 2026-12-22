#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNGeometry;
@class SCNNode;
/// How to make a shape.
typedef NSString *SCNPhysicsShapeOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

/// How closely it follows the geometry.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeTypeKey API_AVAILABLE(macos(10.10));
/// Whether the nodes below stay shapes of their own.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeKeepAsCompoundKey API_AVAILABLE(macos(10.10));
/// How much bigger it is than the geometry.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeScaleKey API_AVAILABLE(macos(10.10));
/// How far around it counts as touching.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption _Nonnull SCNPhysicsShapeOptionCollisionMargin API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
/// How closely a shape follows its geometry.
typedef NSString *SCNPhysicsShapeType __attribute__((swift_wrapper(enum)));
/// The box around it.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeBoundingBox API_AVAILABLE(macos(10.10));
/// Its outside without dents.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeConvexHull API_AVAILABLE(macos(10.10));
/// Every triangle, for bodies that don't move.
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeConcavePolyhedron API_AVAILABLE(macos(10.10));

/// The shape a body has for others.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsShape : NSObject <NSCopying, NSSecureCoding>
/// Makes one from a geometry.
+ (nonnull instancetype)shapeWithGeometry:(nonnull SCNGeometry *)geometry options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
/// Makes one from a node and those below.
+ (nonnull instancetype)shapeWithNode:(nonnull SCNNode *)node options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
/// Makes one of several, each at a place.
+ (nonnull instancetype)shapeWithShapes:(nonnull NSArray<SCNPhysicsShape *> *)shapes transforms:(nullable NSArray<NSValue *> *)transforms;
/// How it was made.
@property (readonly, nonatomic, nullable) NSDictionary<SCNPhysicsShapeOption,id> *options API_AVAILABLE(ios(9.0), macos(10.11));
/// What it was made from.
@property (readonly, nonatomic) id _Nonnull sourceObject API_AVAILABLE(ios(9.0), macos(10.11));
/// Where its parts are.
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *transforms API_AVAILABLE(ios(9.0), macos(10.11));
@end

// The names these had before.
#define SCNPhysicsShapeOptionType SCNPhysicsShapeTypeKey
#define SCNPhysicsShapeOptionKeepAsCompound SCNPhysicsShapeKeepAsCompoundKey
#define SCNPhysicsShapeOptionScale SCNPhysicsShapeScaleKey

#ifdef __cplusplus
}
#endif
