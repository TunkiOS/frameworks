#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FileProvider/NSFileProviderDefines.h>
#import <FileProvider/NSFileProviderItem.h>

typedef NSString *NSFileProviderItemDecorationIdentifier API_AVAILABLE(macos(11.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos, macCatalyst) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(11.0)) API_UNAVAILABLE(macCatalyst, tvos, watchos)
@protocol NSFileProviderItemDecorating <NSFileProviderItem>
@property (readonly, nonatomic, strong, nullable) NSArray<NSFileProviderItemDecorationIdentifier> *decorations;
@end

#ifdef __cplusplus
}
#endif
