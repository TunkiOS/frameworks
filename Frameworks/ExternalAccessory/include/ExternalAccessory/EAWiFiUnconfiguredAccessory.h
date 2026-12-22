#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) EAWiFiUnconfiguredAccessoryProperties : NSUInteger;
typedef enum EAWiFiUnconfiguredAccessoryProperties EAWiFiUnconfiguredAccessoryProperties;

enum EAWiFiUnconfiguredAccessoryProperties : NSUInteger {
    EAWiFiUnconfiguredAccessoryPropertySupportsAirPlay = (1 << 0),
    EAWiFiUnconfiguredAccessoryPropertySupportsAirPrint = (1 << 1),
    EAWiFiUnconfiguredAccessoryPropertySupportsHomeKit = (1 << 2)
};

__attribute__((visibility("default"))) API_UNAVAILABLE(macos)
@interface EAWiFiUnconfiguredAccessory : NSObject
@property (readonly, copy, nonatomic) NSString * _Nonnull name;
@property (readonly, copy, nonatomic) NSString * _Nonnull manufacturer;
@property (readonly, copy, nonatomic) NSString * _Nonnull model;
@property (readonly, copy, nonatomic) NSString * _Nonnull ssid;
@property (readonly, copy, nonatomic) NSString * _Nonnull macAddress;
@property (readonly, nonatomic) EAWiFiUnconfiguredAccessoryProperties properties;
@end

#ifdef __cplusplus
}
#endif
