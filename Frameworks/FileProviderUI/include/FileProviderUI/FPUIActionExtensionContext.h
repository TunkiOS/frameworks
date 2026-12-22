#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/FileProvider.h>
#import <FileProviderUI/FPUIBase.h>
#import <FileProviderUI/FPUIActionExtensionContext.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const FPUIErrorDomain API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, tvos);
typedef NSString *FPUIActionIdentifier __attribute__((swift_wrapper(struct)));
enum __attribute__((enum_extensibility(open))) FPUIExtensionErrorCode : NSUInteger;
typedef enum FPUIExtensionErrorCode FPUIExtensionErrorCode;

enum API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, tvos) FPUIExtensionErrorCode : NSUInteger {
    FPUIExtensionErrorCodeUserCancelled,
    FPUIExtensionErrorCodeFailed
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(macCatalyst)
@interface FPUIActionExtensionContext : NSExtensionContext
@property (readonly, copy, nullable) NSFileProviderDomainIdentifier domainIdentifier;
- (void)completeRequest;
- (void)completeRequestReturningItems:(nullable NSArray *)items completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((unavailable));
- (void)cancelRequestWithError:(nonnull NSError *)error;
@end

#ifdef __cplusplus
}
#endif
