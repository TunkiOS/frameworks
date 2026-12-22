#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import <SoundAnalysis/SNDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SNTimeDurationConstraintType : NSInteger;
typedef enum SNTimeDurationConstraintType SNTimeDurationConstraintType;

enum __attribute__((swift_private)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0)) SNTimeDurationConstraintType : NSInteger {
    SNTimeDurationConstraintTypeEnumerated = 1,
    SNTimeDurationConstraintTypeRange = 2
};

__attribute__((visibility("default"))) __attribute__((swift_private)) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0))
@interface SNTimeDurationConstraint : NSObject
@property (readonly, assign) SNTimeDurationConstraintType type;
@property (readonly, strong) NSArray<NSValue *> * _Nonnull enumeratedDurations;
@property (readonly, assign) CMTimeRange durationRange;
- (nonnull instancetype)initWithEnumeratedDurations:(nonnull NSArray<NSValue *> *)enumeratedDurations;
- (nonnull instancetype)initWithDurationRange:(CMTimeRange)durationRange;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
