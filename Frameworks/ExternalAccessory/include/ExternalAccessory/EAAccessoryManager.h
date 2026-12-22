#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ExternalAccessory/ExternalAccessoryDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EABluetoothAccessoryPickerErrorCode : NSInteger;
typedef enum EABluetoothAccessoryPickerErrorCode EABluetoothAccessoryPickerErrorCode;

enum EABluetoothAccessoryPickerErrorCode : NSInteger {
    EABluetoothAccessoryPickerAlreadyConnected,
    EABluetoothAccessoryPickerResultNotFound,
    EABluetoothAccessoryPickerResultCancelled,
    EABluetoothAccessoryPickerResultFailed
};
__attribute__((visibility("default"))) extern NSString *const _Nonnull EABluetoothAccessoryPickerErrorDomain;
typedef void (^EABluetoothAccessoryPickerCompletion)(NSError * _Nullable);
__attribute__((visibility("default"))) extern NSString *const EAAccessoryDidConnectNotification API_AVAILABLE(macos(10.13), tvos(10.0));
__attribute__((visibility("default"))) extern NSString *const EAAccessoryDidDisconnectNotification API_AVAILABLE(macos(10.13), tvos(10.0));
__attribute__((visibility("default"))) extern NSString *const EAAccessoryKey API_AVAILABLE(macos(10.13), tvos(10.0));
__attribute__((visibility("default"))) extern NSString *const EAAccessorySelectedKey API_AVAILABLE(tvos(10.0)) API_UNAVAILABLE(macos);
@class EAAccessory;

API_AVAILABLE(macos(10.13))
@interface EAAccessoryManager : NSObject {
@private
    NSMutableArray *_connectedAccessories;
}
+ (nonnull EAAccessoryManager *)sharedAccessoryManager API_AVAILABLE(macos(10.13), tvos(10.0));
- (void)showBluetoothAccessoryPickerWithNameFilter:(nullable NSPredicate *)predicate completion:(nullable EABluetoothAccessoryPickerCompletion)completion API_AVAILABLE(ios(6), macCatalyst(14)) API_UNAVAILABLE(macos);
- (void)registerForLocalNotifications API_AVAILABLE(macos(10.13), tvos(10.0));
- (void)unregisterForLocalNotifications API_AVAILABLE(macos(10.13), tvos(10.0));
@property (readonly, nonatomic) NSArray<EAAccessory *> *connectedAccessories API_AVAILABLE(macos(10.13), tvos(10.0));
@end

#ifdef __cplusplus
}
#endif
