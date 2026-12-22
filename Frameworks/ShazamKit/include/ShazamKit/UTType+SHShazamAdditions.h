#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ShazamKit/SHDefines.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0))
@interface UTType(SHShazamAdditions)
@property (readonly, atomic, strong, class) UTType *SHSignatureContentType __attribute__((swift_private));
@property (readonly, atomic, strong, class) UTType *SHCustomCatalogContentType __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
