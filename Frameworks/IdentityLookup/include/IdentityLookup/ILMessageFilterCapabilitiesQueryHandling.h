#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

@class ILMessageFilterExtensionContext;
@class ILMessageFilterCapabilitiesQueryRequest;
@class ILMessageFilterCapabilitiesQueryResponse;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macCatalyst(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol ILMessageFilterCapabilitiesQueryHandling <NSObject>
- (void)handleCapabilitiesQueryRequest:(nonnull ILMessageFilterCapabilitiesQueryRequest *)capabilitiesQueryRequest context:(nonnull ILMessageFilterExtensionContext *)context completion:(nonnull void (^)(ILMessageFilterCapabilitiesQueryResponse * _Nonnull))completion;
@end

#ifdef __cplusplus
}
#endif
