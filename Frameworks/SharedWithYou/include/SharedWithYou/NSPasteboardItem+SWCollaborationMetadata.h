#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYouCore/SWCollaborationMetadata.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0))
@interface NSPasteboardItem(SWCollaborationMetadata)
@property (readwrite, copy, nullable) SWCollaborationMetadata *collaborationMetadata;
@end

__attribute__((visibility("default"))) extern const NSPasteboardType NSPasteboardTypeCollaborationMetadata;

#ifdef __cplusplus
}
#endif
