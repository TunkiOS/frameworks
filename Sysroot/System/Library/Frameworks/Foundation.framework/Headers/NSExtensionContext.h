/* An app extension's side of the app that called it. See NSExtensionContext
 * in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_EXTENSIONCONTEXT_H
#define _SYSROOT_NS_EXTENSIONCONTEXT_H

#include <Foundation/NSObject.h>

@class NSArray, NSError, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSExtensionContext : NSObject

/* What the app gave: NSExtensionItem objects. */
@property (readonly, copy) NSArray *inputItems;

/* The end of the request, with something to give back or with an error. */
- (void)completeRequestReturningItems:(nullable NSArray *)items
                    completionHandler:(void (NS_SWIFT_SENDABLE ^_Nullable)(BOOL expired))done NS_SWIFT_DISABLE_ASYNC
    NS_SWIFT_NAME(completeRequest(returningItems:completionHandler:));
- (void)cancelRequestWithError:(NSError *)error NS_SWIFT_NAME(cancelRequest(withError:));

- (void)openURL:(NSURL *)url completionHandler:(void (NS_SWIFT_SENDABLE ^_Nullable)(BOOL opened))done;

@end

/* In the error of a cancelled request: which items failed, and why. */
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionItemsAndErrorsKey;

NS_ASSUME_NONNULL_END

#endif
