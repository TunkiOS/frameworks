#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRMetricData : NSObject
@property (readonly, copy, nonatomic, nullable) NSNumber *value;
@property (readonly, copy, nonatomic, nullable) NSNumber *errorCode;
@property (readonly, copy, nonatomic, nullable) NSNumber *duration;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRMetrics : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSUUID * _Nonnull uniqueIdentifier;
@property (readonly, copy, nonatomic) NSArray<NSString *> * _Nonnull allKeys;
- (nullable MTRMetricData *)metricDataForKey:(nonnull NSString *)key;
@end

#ifdef __cplusplus
}
#endif
