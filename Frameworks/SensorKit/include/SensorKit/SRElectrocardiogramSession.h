#pragma once
#include <os/availability.h>
#import <SensorKit/SRDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRElectrocardiogramSessionState : NSInteger;
typedef enum SRElectrocardiogramSessionState SRElectrocardiogramSessionState;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRElectrocardiogramSessionState : NSInteger {
    SRElectrocardiogramSessionStateBegin = 1,
    SRElectrocardiogramSessionStateActive,
    SRElectrocardiogramSessionStateEnd
};
enum __attribute__((enum_extensibility(open))) SRElectrocardiogramSessionGuidance : NSInteger;
typedef enum SRElectrocardiogramSessionGuidance SRElectrocardiogramSessionGuidance;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRElectrocardiogramSessionGuidance : NSInteger {
    SRElectrocardiogramSessionGuidanceGuided = 1,
    SRElectrocardiogramSessionGuidanceUnguided
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRElectrocardiogramSession : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic) SRElectrocardiogramSessionState state;
@property (readonly, assign, nonatomic) SRElectrocardiogramSessionGuidance sessionGuidance;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@end

#ifdef __cplusplus
}
#endif
