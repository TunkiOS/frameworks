#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.6))
@protocol QLPreviewItem <NSObject>
@property (readonly) NSURL *previewItemURL;
@optional
@property (readonly) NSString *previewItemTitle;
@property (readonly) id previewItemDisplayState;
@end

@interface NSURL(QLPreviewConvenienceAdditions) <QLPreviewItem>
@end

#ifdef __cplusplus
}
#endif
