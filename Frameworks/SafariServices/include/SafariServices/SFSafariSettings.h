#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SafariServices/SFFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SFSafariSettingsError : NSInteger;
typedef enum SFSafariSettingsError SFSafariSettingsError;

enum SFSafariSettingsError : NSInteger {
    SFSafariSettingsErrorNotAllowed,
    SFSafariSettingsErrorFailed
};
__attribute__((visibility("default"))) extern NSString *const SFSafariSettingsErrorDomain __attribute__((weak_import));

__attribute__((visibility("default"))) __attribute__((weak_import))
@interface SFSafariSettings : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)checkAutoFillUserNamesAndPasswordsEnabledWithCompletionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler __attribute__((swift_async_name("getter:isAutoFillUserNamesAndPasswordsEnabled()")));
@end

#ifdef __cplusplus
}
#endif
