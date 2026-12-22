#pragma once
#include <os/availability.h>
#import <xpc/xpc.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SMAppServiceStatus : NSInteger;
typedef enum SMAppServiceStatus SMAppServiceStatus;

enum __attribute__((swift_name("SMAppService.Status"))) SMAppServiceStatus : NSInteger {
    SMAppServiceStatusNotRegistered,
    SMAppServiceStatusEnabled,
    SMAppServiceStatusRequiresApproval,
    SMAppServiceStatusNotFound
};
__attribute__((visibility("default"))) API_AVAILABLE(macos(15.0), macCatalyst(18.0)) API_UNAVAILABLE(ios, tvos, watchos) extern NSString *const _Nonnull SMAppServiceErrorDomain;

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos, watchos)
@interface SMAppService : NSObject
+ (nonnull instancetype)loginItemServiceWithIdentifier:(nonnull NSString *)identifier __attribute__((swift_name("loginItem(identifier:)"))) API_AVAILABLE(macos(13.0), macCatalyst(16.0));
@property (readonly, class) SMAppService *mainAppService NS_SWIFT_NAME(mainApp) __attribute__((swift_name("mainApp"))) API_AVAILABLE(macCatalyst(16.0), macos(13.0));
+ (nonnull instancetype)agentServiceWithPlistName:(nonnull NSString *)plistName __attribute__((swift_name("agent(plistName:)"))) API_AVAILABLE(macos(13.0), macCatalyst(16.0));
+ (nonnull instancetype)daemonServiceWithPlistName:(nonnull NSString *)plistName __attribute__((swift_name("daemon(plistName:)"))) API_AVAILABLE(macos(13.0), macCatalyst(16.0));
- (BOOL)registerAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), macCatalyst(16.0));
- (BOOL)unregisterAndReturnError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(13.0), macCatalyst(16.0));
- (void)unregisterWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))handler API_AVAILABLE(macos(13.0), macCatalyst(16.0));
@property (readonly) SMAppServiceStatus status API_AVAILABLE(macCatalyst(16.0), macos(13.0));
+ (SMAppServiceStatus)statusForLegacyURL:(nonnull NSURL *)url __attribute__((swift_name("statusForLegacyPlist(at:)"))) API_AVAILABLE(macos(13.0), macCatalyst(16.0));
+ (void)openSystemSettingsLoginItems API_AVAILABLE(macos(13.0), macCatalyst(16.0));
@end

#ifdef __cplusplus
}
#endif
