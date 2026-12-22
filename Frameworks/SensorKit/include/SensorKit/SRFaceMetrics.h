#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SRFaceMetricsContext : NSUInteger;
typedef enum SRFaceMetricsContext SRFaceMetricsContext;

enum API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRFaceMetricsContext : NSUInteger {
    SRFaceMetricsContextDeviceUnlock = 1 << 0,
    SRFaceMetricsContextMessagingAppUsage = 1 << 1
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRFaceMetricsExpression : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (readonly, assign, nonatomic) double value;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRFaceMetrics : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull version;
@property (readonly, copy, nonatomic) NSString * _Nonnull sessionIdentifier;
@property (readonly, assign, nonatomic) SRFaceMetricsContext context;
@property (readonly, copy, nonatomic) NSArray<SRFaceMetricsExpression *> * _Nonnull wholeFaceExpressions;
@property (readonly, copy, nonatomic) NSArray<SRFaceMetricsExpression *> * _Nonnull partialFaceExpressions;
@end

#ifdef __cplusplus
}
#endif
