#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0))
@interface SWCollaborationMetadata(NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

__attribute__((visibility("default"))) extern NSString *const SWCollaborationMetadataTypeIdentifier API_AVAILABLE(ios(16.0), macos(13.0));
__attribute__((visibility("default"))) extern NSString *const SWCopyRepresentationTypeIdentifier API_AVAILABLE(ios(27.0), macos(27.0));

#ifdef __cplusplus
}
#endif
