#pragma once
#include <os/availability.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTType.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface NSString(UTAdditions)
- (nonnull NSString *)stringByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
- (nonnull NSString *)stringByAppendingPathExtensionForType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

@interface NSURL(UTAdditions)
- (nonnull NSURL *)URLByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
- (nonnull NSURL *)URLByAppendingPathExtensionForType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
