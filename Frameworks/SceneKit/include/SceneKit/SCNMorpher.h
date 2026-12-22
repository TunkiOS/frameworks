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

enum SCNMorpherCalculationMode : NSInteger {
    SCNMorpherCalculationModeNormalized = 0,
    SCNMorpherCalculationModeAdditive = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface SCNMorpher : NSObject <SCNAnimatable, NSSecureCoding>
@property (copy, nonatomic) NSArray<SCNGeometry *> * _Nonnull targets;
@property (retain, nonatomic) NSArray<NSNumber *> * _Nonnull weights API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (void)setWeight:(CGFloat)weight forTargetAtIndex:(NSUInteger)targetIndex;
- (CGFloat)weightForTargetAtIndex:(NSUInteger)targetIndex;
- (void)setWeight:(CGFloat)weight forTargetNamed:(nonnull NSString *)targetName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
- (CGFloat)weightForTargetNamed:(nonnull NSString *)targetName API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0));
@property (nonatomic) SCNMorpherCalculationMode calculationMode;
@property BOOL unifiesNormals API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@end

#ifdef __cplusplus
}
#endif
