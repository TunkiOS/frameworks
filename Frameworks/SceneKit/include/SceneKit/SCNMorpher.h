#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SceneKit/SCNAnimation.h>

@class SCNGeometry;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCNMorpherCalculationMode : NSInteger;
typedef enum SCNMorpherCalculationMode SCNMorpherCalculationMode;

/// What targets are.
enum SCNMorpherCalculationMode : NSInteger {
    /// Whole shapes to go toward.
    SCNMorpherCalculationModeNormalized = 0,
    /// Differences to add.
    SCNMorpherCalculationModeAdditive = 1
};

/// Bends a geometry toward others with as many vertices.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNMorpher : NSObject <SCNAnimatable, NSSecureCoding>
/// The shapes.
@property (copy, nonatomic) NSArray<SCNGeometry *> * _Nonnull targets;
/// How much of each there is.
@property (retain, nonatomic) NSArray<NSNumber *> * _Nonnull weights API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
/// Sets how much of a target there is.
- (void)setWeight:(CGFloat)weight forTargetAtIndex:(NSUInteger)targetIndex;
/// How much of a target there is.
- (CGFloat)weightForTargetAtIndex:(NSUInteger)targetIndex;
/// Sets how much of a target with a name there is.
- (void)setWeight:(CGFloat)weight forTargetNamed:(nonnull NSString *)targetName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// How much of a target with a name there is.
- (CGFloat)weightForTargetNamed:(nonnull NSString *)targetName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
/// What the targets are.
@property (nonatomic) SCNMorpherCalculationMode calculationMode;
/// Whether normals are worked out again for the bent shape.
@property BOOL unifiesNormals API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
