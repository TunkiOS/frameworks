#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be previewed.
API_AVAILABLE(macos(10.6))
@protocol QLPreviewItem <NSObject>
/// The file to show, or nil if there is nothing to show yet.
@property (readonly) NSURL *previewItemURL;
@optional
/// The title, if it isn't the name of the file.
@property (readonly) NSString *previewItemTitle;
/// How the item is being shown, such as the page. Only the preview knows what it means.
@property (readonly) id previewItemDisplayState;
@end

/// A file's URL can be previewed as it is.
@interface NSURL(QLPreviewConvenienceAdditions) <QLPreviewItem>
@end

#ifdef __cplusplus
}
#endif
