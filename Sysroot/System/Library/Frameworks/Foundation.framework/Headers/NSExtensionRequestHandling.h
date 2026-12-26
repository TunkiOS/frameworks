/* What an extension's main class answers. See NSExtensionRequestHandling in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_EXTENSIONREQUESTHANDLING_H
#define _SYSROOT_NS_EXTENSIONREQUESTHANDLING_H

#include <Foundation/NSObject.h>

@class NSExtensionContext;

NS_ASSUME_NONNULL_BEGIN

@protocol NSExtensionRequestHandling <NSObject>
- (void)beginRequestWithExtensionContext:(NSExtensionContext *)context;
@end

NS_ASSUME_NONNULL_END

#endif
