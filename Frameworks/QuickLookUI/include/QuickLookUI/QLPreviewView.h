#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <QuickLook/QuickLook.h>

@protocol QLPreviewItem;
@class QLPreviewViewReserved;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) QLPreviewViewStyle : NSUInteger;
typedef enum QLPreviewViewStyle QLPreviewViewStyle API_AVAILABLE(macos(10.7));

enum QLPreviewViewStyle : NSUInteger {
    QLPreviewViewStyleNormal = 0,
    QLPreviewViewStyleCompact = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface QLPreviewView : NSView {
@private
    QLPreviewViewReserved *_reserved;
}
- (id)initWithFrame:(NSRect)frame style:(QLPreviewViewStyle)style API_AVAILABLE(macos(10.7));
- (id)initWithFrame:(NSRect)frame;
@property (retain) id<QLPreviewItem> previewItem;
- (void)refreshPreviewItem;
@property (retain) id displayState;
- (void)close;
@property BOOL shouldCloseWithWindow;
@property BOOL autostarts;
@end

#ifdef __cplusplus
}
#endif
