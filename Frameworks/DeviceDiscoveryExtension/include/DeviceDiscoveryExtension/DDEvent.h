#pragma once
#include <os/availability.h>
#import <DeviceDiscoveryExtension/DDCommon.h>
#import <Foundation/Foundation.h>

@class DDDevice;
@class DDDeviceEvent;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) DDEventType : NSInteger;
typedef enum DDEventType DDEventType;

enum __attribute__((swift_name("DDDeviceEvent.EventType"))) DDEventType : NSInteger {
    DDEventTypeUnknown __attribute__((swift_name("unknown"))) = 0,
    DDEventTypeDeviceFound __attribute__((swift_name("deviceFound"))) = 40,
    DDEventTypeDeviceLost __attribute__((swift_name("deviceLost"))) = 41,
    DDEventTypeDeviceChanged __attribute__((swift_name("deviceChanged"))) = 42
};
__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0)) extern NSString * _Nonnull DDEventTypeToString(DDEventType inValue);
typedef void (^DDEventHandler)(DDDeviceEvent * _Nonnull);

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0))
@interface DDDeviceEvent : NSObject
- (nonnull instancetype)initWithEventType:(DDEventType)type device:(nonnull DDDevice *)device;
@property (readonly, nonatomic, strong) DDDevice * _Nonnull device;
@property (readonly, assign, nonatomic) DDEventType eventType;
@end

#ifdef __cplusplus
}
#endif
