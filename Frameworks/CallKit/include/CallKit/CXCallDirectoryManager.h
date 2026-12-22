#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXCallDirectoryEnabledStatus : NSInteger;
typedef enum CXCallDirectoryEnabledStatus CXCallDirectoryEnabledStatus;

enum API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos) CXCallDirectoryEnabledStatus : NSInteger {
    CXCallDirectoryEnabledStatusUnknown = 0,
    CXCallDirectoryEnabledStatusDisabled = 1,
    CXCallDirectoryEnabledStatusEnabled = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface CXCallDirectoryManager : NSObject
@property (readonly, class) CXCallDirectoryManager * _Nonnull sharedInstance;
- (void)reloadExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nullable void (^)(NSError * _Nullable))completion;
- (void)getEnabledStatusForExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(CXCallDirectoryEnabledStatus, NSError * _Nullable))completion;
- (void)openSettingsWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(13.4), macCatalyst(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
