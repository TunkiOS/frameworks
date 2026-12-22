#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderExtension.h>
#import <FileProvider/NSFileProviderItem.h>
#import <FileProvider/NSFileProviderManager.h>

@class NSXPCListenerEndpoint;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderServiceSource
@property (readonly, copy, nonatomic) NSFileProviderServiceName _Nonnull serviceName;
- (nullable NSXPCListenerEndpoint *)makeListenerEndpointAndReturnError:(NSError * _Nullable * _Nullable)error;
@optional
@property (readonly, getter=isRestricted, nonatomic) BOOL restricted API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos);
@end

API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos)
@interface NSFileProviderExtension(NSFileProviderService)
- (nullable NSArray<id<NSFileProviderServiceSource>> *)supportedServiceSourcesForItemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("supportedServiceSources(for:)"))) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, macCatalyst, watchos, tvos);
@end

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@interface NSFileProviderManager(NSFileProviderService)
- (void)getServiceWithName:(nonnull NSFileProviderServiceName)serviceName itemIdentifier:(nonnull NSFileProviderItemIdentifier)itemIdentifier completionHandler:(nonnull void (^)(NSFileProviderService * _Nullable_result __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("getService(named:for:completionHandler:)"))) __attribute__((swift_async_name("service(named:for:)")));
@end

#ifdef __cplusplus
}
#endif
