#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRMediaEventType : NSInteger;
typedef enum SRMediaEventType SRMediaEventType;

enum API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRMediaEventType : NSInteger {
    SRMediaEventOnScreen = 1,
    SRMediaEventOffScreen
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRMediaEvent : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic, strong) NSString * _Nonnull mediaIdentifier;
@property (readonly, assign, nonatomic) SRMediaEventType eventType;
@end

#ifdef __cplusplus
}
#endif
