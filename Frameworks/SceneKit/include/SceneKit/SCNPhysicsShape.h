#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class SCNGeometry;
@class SCNNode;
typedef NSString *SCNPhysicsShapeOption __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeTypeKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeKeepAsCompoundKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption SCNPhysicsShapeScaleKey API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeOption _Nonnull SCNPhysicsShapeOptionCollisionMargin API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
typedef NSString *SCNPhysicsShapeType __attribute__((swift_wrapper(enum)));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeBoundingBox API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeConvexHull API_AVAILABLE(macos(10.10));
__attribute__((visibility("default"))) extern const SCNPhysicsShapeType SCNPhysicsShapeTypeConcavePolyhedron API_AVAILABLE(macos(10.10));

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.10))
@interface SCNPhysicsShape : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)shapeWithGeometry:(nonnull SCNGeometry *)geometry options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
+ (nonnull instancetype)shapeWithNode:(nonnull SCNNode *)node options:(nullable NSDictionary<SCNPhysicsShapeOption,id> *)options;
+ (nonnull instancetype)shapeWithShapes:(nonnull NSArray<SCNPhysicsShape *> *)shapes transforms:(nullable NSArray<NSValue *> *)transforms;
@property (readonly, nonatomic, nullable) NSDictionary<SCNPhysicsShapeOption,id> *options API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic) id _Nonnull sourceObject API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nonatomic, nullable) NSArray<NSValue *> *transforms API_AVAILABLE(ios(9.0), macos(10.11));
@end

// The names these had before.
#define SCNPhysicsShapeOptionType SCNPhysicsShapeTypeKey
#define SCNPhysicsShapeOptionKeepAsCompound SCNPhysicsShapeKeepAsCompoundKey
#define SCNPhysicsShapeOptionScale SCNPhysicsShapeScaleKey

#ifdef __cplusplus
}
#endif
