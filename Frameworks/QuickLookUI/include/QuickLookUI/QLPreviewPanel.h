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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6))
@interface QLPreviewPanel : NSPanel {
@private
    QLPreviewPanelReserved *_reserved;
}
+ (QLPreviewPanel *)sharedPreviewPanel;
+ (BOOL)sharedPreviewPanelExists;
@property (readonly) id currentController;
- (void)updateController;
@property (assign) id<QLPreviewPanelDataSource> dataSource;
- (void)reloadData;
- (void)refreshCurrentPreviewItem;
@property NSInteger currentPreviewItemIndex;
@property (readonly) id<QLPreviewItem> currentPreviewItem;
@property (retain) id displayState;
@property (assign) id delegate;
- (BOOL)enterFullScreenMode:(NSScreen *)screen withOptions:(NSDictionary *)options;
- (void)exitFullScreenModeWithOptions:(NSDictionary *)options;
@property (readonly, getter=isInFullScreenMode) BOOL inFullScreenMode;
@end

@interface NSObject(QLPreviewPanelController)
- (BOOL)acceptsPreviewPanelControl:(QLPreviewPanel *)panel;
- (void)beginPreviewPanelControl:(QLPreviewPanel *)panel;
- (void)endPreviewPanelControl:(QLPreviewPanel *)panel;
@end

@protocol QLPreviewPanelDataSource
- (NSInteger)numberOfPreviewItemsInPreviewPanel:(QLPreviewPanel *)panel;
- (id<QLPreviewItem>)previewPanel:(QLPreviewPanel *)panel previewItemAtIndex:(NSInteger)index;
@end

@protocol QLPreviewPanelDelegate <NSWindowDelegate>
@optional
- (BOOL)previewPanel:(QLPreviewPanel *)panel handleEvent:(NSEvent *)event;
- (NSRect)previewPanel:(QLPreviewPanel *)panel sourceFrameOnScreenForPreviewItem:(id<QLPreviewItem>)item;
- (id)previewPanel:(QLPreviewPanel *)panel transitionImageForPreviewItem:(id<QLPreviewItem>)item contentRect:(NSRect *)contentRect;
@end

#ifdef __cplusplus
}
#endif
