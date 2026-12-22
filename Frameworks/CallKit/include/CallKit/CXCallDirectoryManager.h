#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXCallDirectoryEnabledStatus : NSInteger;
typedef enum CXCallDirectoryEnabledStatus CXCallDirectoryEnabledStatus;

/// Whether the user lets an extension block and name numbers.
enum API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos) CXCallDirectoryEnabledStatus : NSInteger {
    /// It isn't known.
    CXCallDirectoryEnabledStatusUnknown = 0,
    /// The extension is off.
    CXCallDirectoryEnabledStatusDisabled = 1,
    /// The extension is on.
    CXCallDirectoryEnabledStatusEnabled = 2
};

/// Lets a program look after its extension that blocks and names numbers.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface CXCallDirectoryManager : NSObject
/// The program's manager.
@property (readonly, class) CXCallDirectoryManager * _Nonnull sharedInstance;
/// Asks an extension for its numbers again.
- (void)reloadExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nullable void (^)(NSError * _Nullable))completion;
/// Finds whether an extension is on.
- (void)getEnabledStatusForExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(CXCallDirectoryEnabledStatus, NSError * _Nullable))completion;
/// Opens the settings where extensions can be turned on.
- (void)openSettingsWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(13.4), macCatalyst(14.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
