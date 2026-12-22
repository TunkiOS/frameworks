#pragma once
#include <os/availability.h>
#import <UniformTypeIdentifiers/UTDefines.h>
#import <UniformTypeIdentifiers/UTType.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// File names with the extension of a type.
API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0), watchos(7.0))
@interface NSString(UTAdditions)
/// Adds a file name to a path, with the type's extension if it needs one.
- (nonnull NSString *)stringByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Adds the type's extension, unless the name already has one that fits.
- (nonnull NSString *)stringByAppendingPathExtensionForType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

/// File URLs with the extension of a type.
@interface NSURL(UTAdditions)
/// Adds a file name to a URL, with the type's extension if it needs one.
- (nonnull NSURL *)URLByAppendingPathComponent:(nonnull NSString *)partialName conformingToType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
/// Adds the type's extension, unless the name already has one that fits.
- (nonnull NSURL *)URLByAppendingPathExtensionForType:(nonnull UTType *)contentType API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
