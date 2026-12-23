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

/// What a preview view has besides the preview.
enum QLPreviewViewStyle : NSUInteger {
    /// The usual controls.
    QLPreviewViewStyleNormal = 0,
    /// Smaller controls, for small views.
    QLPreviewViewStyleCompact = 1
};

/// A view that shows the preview of an item.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface QLPreviewView : NSView {
@private
    QLPreviewViewReserved *_reserved;
}
/// Makes a view with a style, or returns nil if it can't be made.
- (id)initWithFrame:(NSRect)frame style:(QLPreviewViewStyle)style API_AVAILABLE(macos(10.7));
/// Makes a view with the normal style.
- (id)initWithFrame:(NSRect)frame;
/// The item to show.
@property (retain) id<QLPreviewItem> previewItem;
/// Makes the preview again.
- (void)refreshPreviewItem;
/// How the item is being shown. It can be kept and set again later.
@property (retain) id displayState;
/// Ends the preview for good. Afterwards the view shows nothing.
- (void)close;
/// Whether the preview ends when the view's window closes, which is so at first.
@property BOOL shouldCloseWithWindow;
/// Whether movies and sounds start to play by themselves.
@property BOOL autostarts;
@end

#ifdef __cplusplus
}
#endif
