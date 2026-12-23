#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>

@class QLPreviewPanelReserved;
@protocol QLPreviewPanelDelegate;
@protocol QLPreviewPanelDataSource;
@protocol QLPreviewItem;

#ifdef __cplusplus
extern "C" {
#endif

/// The panel that shows previews over all windows. Each program has one.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface QLPreviewPanel : NSPanel {
@private
    QLPreviewPanelReserved *_reserved;
}
/// The panel, which is made if it isn't there.
+ (QLPreviewPanel *)sharedPreviewPanel;
/// Whether the panel was made already.
+ (BOOL)sharedPreviewPanelExists;
/// The first object in the responder chain that took control of the panel.
@property (readonly) id currentController;
/// Looks through the responder chain again for something to control the panel.
- (void)updateController;
/// What gives the items.
@property (assign) id<QLPreviewPanelDataSource> dataSource;
/// Asks the data source for everything again.
- (void)reloadData;
/// Makes the preview of the current item again.
- (void)refreshCurrentPreviewItem;
/// Which item is shown.
@property NSInteger currentPreviewItemIndex;
/// The item that is shown.
@property (readonly) id<QLPreviewItem> currentPreviewItem;
/// How the current item is being shown.
@property (retain) id displayState;
/// What gets events, and says where items come from on the screen.
@property (assign) id delegate;
/// Fills the screen, and returns whether that worked.
- (BOOL)enterFullScreenMode:(NSScreen *)screen withOptions:(NSDictionary *)options;
/// Goes back to a panel.
- (void)exitFullScreenModeWithOptions:(NSDictionary *)options;
/// Whether the panel fills the screen.
@property (readonly, getter=isInFullScreenMode) BOOL inFullScreenMode;
@end

/// What an object in the responder chain does to control the panel.
@interface NSObject(QLPreviewPanelController)
/// Whether the object wants to control the panel. It doesn't unless this is overridden.
- (BOOL)acceptsPreviewPanelControl:(QLPreviewPanel *)panel;
/// The object now controls the panel, and can set its data source and delegate.
- (void)beginPreviewPanelControl:(QLPreviewPanel *)panel;
/// The object no longer controls the panel, and must leave it alone.
- (void)endPreviewPanelControl:(QLPreviewPanel *)panel;
@end

/// Gives a preview panel its items.
@protocol QLPreviewPanelDataSource
/// How many items there are.
- (NSInteger)numberOfPreviewItemsInPreviewPanel:(QLPreviewPanel *)panel;
/// The item at an index.
- (id<QLPreviewItem>)previewPanel:(QLPreviewPanel *)panel previewItemAtIndex:(NSInteger)index;
@end

/// Follows a preview panel.
@protocol QLPreviewPanelDelegate <NSWindowDelegate>
@optional
/// The panel got an event that it doesn't use. The answer is whether the delegate did.
- (BOOL)previewPanel:(QLPreviewPanel *)panel handleEvent:(NSEvent *)event;
/// Where the item is on the screen, for the panel to grow out of. An empty rectangle makes it fade in.
- (NSRect)previewPanel:(QLPreviewPanel *)panel sourceFrameOnScreenForPreviewItem:(id<QLPreviewItem>)item;
/// An image to show while the panel grows, and the part of it that has the content.
- (id)previewPanel:(QLPreviewPanel *)panel transitionImageForPreviewItem:(id<QLPreviewItem>)item contentRect:(NSRect *)contentRect;
@end

#ifdef __cplusplus
}
#endif
