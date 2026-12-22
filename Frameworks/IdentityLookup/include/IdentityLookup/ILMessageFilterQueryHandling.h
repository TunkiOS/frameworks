#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

@class ILMessageFilterQueryRequest;
@class ILMessageFilterExtensionContext;
@class ILMessageFilterQueryResponse;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol ILMessageFilterQueryHandling <NSObject>
- (void)handleQueryRequest:(nonnull ILMessageFilterQueryRequest *)queryRequest context:(nonnull ILMessageFilterExtensionContext *)context completion:(nonnull void (^)(ILMessageFilterQueryResponse * _Nonnull))completion;
@end

#ifdef __cplusplus
}
#endif
