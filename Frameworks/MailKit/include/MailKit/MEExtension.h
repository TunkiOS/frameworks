#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class MEComposeSession;
@protocol MEComposeSessionHandler;
@protocol MEContentBlocker;
@protocol MEMessageActionHandler;
@protocol MEMessageSecurityHandler;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, macCatalyst, tvos, watchos)
@protocol MEExtension <NSObject>
@optional
- (nonnull id<MEComposeSessionHandler>)handlerForComposeSession:(nonnull MEComposeSession *)session;
- (nonnull id<MEMessageActionHandler>)handlerForMessageActions;
- (nonnull id<MEContentBlocker>)handlerForContentBlocker;
- (nonnull id<MEMessageSecurityHandler>)handlerForMessageSecurity;
@end

#ifdef __cplusplus
}
#endif
