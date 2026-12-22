#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UTDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Tags that are filename extensions, without the dot.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern NSString *const UTTagClassFilenameExtension __attribute__((swift_private));
/// Tags that are MIME types.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(14.0), watchos(7.0), tvos(14.0)) extern NSString *const UTTagClassMIMEType __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
