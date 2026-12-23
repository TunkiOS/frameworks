#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <SafariServices/SFError.h>

@class SFContentBlockerState;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

#if !TARGET_OS_OSX
/// The domain of a content blocker's errors, which is `SFErrorDomain`.
__attribute__((visibility("default"))) extern NSString *const _Nonnull SFContentBlockerErrorDomain API_DEPRECATED_WITH_REPLACEMENT("SFErrorDomain", ios(9.0, 10.0), macCatalyst(13.4, 13.4));
/// What went wrong with a content blocker, in the numbers of `SFErrorCode`.
typedef NS_ENUM(NSInteger, SFContentBlockerErrorCode) {
    /// There is no content blocker with that identifier.
    SFContentBlockerNoExtensionFound API_DEPRECATED_WITH_REPLACEMENT("SFErrorNoExtensionFound", ios(9.0, 10.0), macCatalyst(13.4, 13.4)) = SFErrorNoExtensionFound,
    /// The content blocker gave no rules.
    SFContentBlockerNoAttachmentFound API_DEPRECATED_WITH_REPLACEMENT("SFErrorNoAttachmentFound", ios(9.0, 10.0), macCatalyst(13.4, 13.4)) = SFErrorNoAttachmentFound,
    /// The rules couldn't be loaded to the end.
    SFContentBlockerLoadingInterrupted API_DEPRECATED_WITH_REPLACEMENT("SFErrorLoadingInterrupted", ios(9.0, 10.0), macCatalyst(13.4, 13.4)) = SFErrorLoadingInterrupted,
} API_DEPRECATED_WITH_REPLACEMENT("SFErrorCode", ios(9.0, 10.0), macCatalyst(13.4, 13.4));
#endif

/// Asks Safari about the extensions that keep parts of web pages from loading. There is no Safari here, so that it finds none.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12), ios(9.0), macCatalyst(13.4))
@interface SFContentBlockerManager : NSObject
/// Has Safari read a content blocker's rules again.
+ (void)reloadContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler;
/// Says whether the user has turned a content blocker on.
+ (void)getStateOfContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(SFContentBlockerState * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.4));
@end

#endif

#ifdef __cplusplus
}
#endif
