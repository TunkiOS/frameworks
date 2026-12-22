#pragma once
#include <os/availability.h>
#import <AccessoryAccess/AADefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption : NSInteger;
typedef enum AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption;

enum __attribute__((swift_name("AAUSBAccessoryMatchingCriteria.InterfaceMatchingOption"))) API_AVAILABLE(macos(27.0)) AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption : NSInteger {
    AAUSBAccessoryMatchingCriteriaInterfaceMatchingOptionMatchAll,
    AAUSBAccessoryMatchingCriteriaInterfaceMatchingOptionMatchAny
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface AAUSBAccessoryMatchingCriteria : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithDeviceMatchingDictionary:(nonnull NSDictionary<NSString *,id> *)dictionary __attribute__((swift_name("init(deviceMatchingDictionary:)"))) __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithDeviceMatchingDictionary:(NSDictionary<NSString *,id> * _Nullable)deviceMatchingDictionary interfaceMatchingDictionaries:(nonnull NSArray<NSDictionary<NSString *,id> *> *)interfaceMatchingDictionaries interfaceMatchingOption:(AAUSBAccessoryMatchingCriteriaInterfaceMatchingOption)interfaceMatchingOption __attribute__((swift_name("init(deviceMatchingDictionary:interfaceMatchingDictionaries:interfaceMatchingOption:)"))) __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
