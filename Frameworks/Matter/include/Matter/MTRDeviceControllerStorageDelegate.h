#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceController.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTRStorageSecurityLevel : NSUInteger;
typedef enum MTRStorageSecurityLevel MTRStorageSecurityLevel;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) MTRStorageSecurityLevel : NSUInteger {
    MTRStorageSecurityLevelSecure,
    MTRStorageSecurityLevelNotSecure
};
enum __attribute__((enum_extensibility(open))) MTRStorageSharingType : NSUInteger;
typedef enum MTRStorageSharingType MTRStorageSharingType;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) MTRStorageSharingType : NSUInteger {
    MTRStorageSharingTypeNotShared,
    MTRStorageSharingTypeSameIdentity,
    MTRStorageSharingTypeSameACLs,
    MTRStorageSharingTypeSameFabric
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6))
@protocol MTRDeviceControllerStorageDelegate <NSObject>
- (nullable id<NSSecureCoding>)controller:(nonnull MTRDeviceController *)controller valueForKey:(nonnull NSString *)key securityLevel:(MTRStorageSecurityLevel)securityLevel sharingType:(MTRStorageSharingType)sharingType;
- (BOOL)controller:(nonnull MTRDeviceController *)controller storeValue:(nonnull id<NSSecureCoding>)value forKey:(nonnull NSString *)key securityLevel:(MTRStorageSecurityLevel)securityLevel sharingType:(MTRStorageSharingType)sharingType;
- (BOOL)controller:(nonnull MTRDeviceController *)controller removeValueForKey:(nonnull NSString *)key securityLevel:(MTRStorageSecurityLevel)securityLevel sharingType:(MTRStorageSharingType)sharingType;
@optional
- (nullable NSDictionary<NSString *,id<NSSecureCoding>> *)valuesForController:(nonnull MTRDeviceController *)controller securityLevel:(MTRStorageSecurityLevel)securityLevel sharingType:(MTRStorageSharingType)sharingType;
- (BOOL)controller:(nonnull MTRDeviceController *)controller storeValues:(nonnull NSDictionary<NSString *,id<NSSecureCoding>> *)values securityLevel:(MTRStorageSecurityLevel)securityLevel sharingType:(MTRStorageSharingType)sharingType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6)) extern NSSet<Class> * _Nonnull MTRDeviceControllerStorageClasses(void);

#ifdef __cplusplus
}
#endif
