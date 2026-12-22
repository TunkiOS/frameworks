#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreML/MLFeatureType.h>
#import <CoreML/MLFeatureValue.h>
#import <CoreML/MLDictionaryConstraint.h>
#import <CoreML/MLMultiArrayConstraint.h>
#import <CoreML/MLImageConstraint.h>
#import <CoreML/MLSequenceConstraint.h>
#import <CoreML/MLStateConstraint.h>
#import <CoreML/MLExport.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0)) __attribute__((visibility("default")))
@interface MLFeatureDescription : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) MLFeatureType type;
@property (readonly, getter=isOptional, nonatomic) BOOL optional;
- (BOOL)isAllowedValue:(nonnull MLFeatureValue *)value;
@end

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0))
@interface MLFeatureDescription(MLFeatureValueConstraints)
@property (readonly, nonatomic, nullable) MLMultiArrayConstraint *multiArrayConstraint;
@property (readonly, nonatomic, nullable) MLImageConstraint *imageConstraint;
@property (readonly, nonatomic, nullable) MLDictionaryConstraint *dictionaryConstraint;
@property (readonly, nonatomic, nullable) MLSequenceConstraint *sequenceConstraint API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (readonly, nonatomic, nullable) MLStateConstraint *stateConstraint API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@end

#ifdef __cplusplus
}
#endif
