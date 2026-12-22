#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyName API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyManufacturer API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyModel API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyHardwareVersion API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyFirmwareVersion API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeySoftwareVersion API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyLocalIdentifier API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull HKDevicePropertyKeyUDIDeviceIdentifier API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKDevice : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nullable) NSString *name;
@property (readonly, nullable) NSString *manufacturer;
@property (readonly, nullable) NSString *model;
@property (readonly, nullable) NSString *hardwareVersion;
@property (readonly, nullable) NSString *firmwareVersion;
@property (readonly, nullable) NSString *softwareVersion;
@property (readonly, nullable) NSString *localIdentifier;
@property (readonly, nullable) NSString *UDIDeviceIdentifier;
- (nonnull instancetype)initWithName:(nullable NSString *)name manufacturer:(NSString * _Nullable)manufacturer model:(NSString * _Nullable)model hardwareVersion:(NSString * _Nullable)hardwareVersion firmwareVersion:(NSString * _Nullable)firmwareVersion softwareVersion:(NSString * _Nullable)softwareVersion localIdentifier:(NSString * _Nullable)localIdentifier UDIDeviceIdentifier:(NSString * _Nullable)UDIDeviceIdentifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull HKDevice *)localDevice;
@end

#ifdef __cplusplus
}
#endif
