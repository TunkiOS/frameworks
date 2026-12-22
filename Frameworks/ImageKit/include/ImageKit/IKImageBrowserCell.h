#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <ImageKit/ImageKitBase.h>

@class IKImageBrowserView;

typedef enum {
    IKImageStateNoImage = 0,
    IKImageStateInvalid,
    IKImageStateReady
} IKImageBrowserCellState;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const IKImageBrowserCellBackgroundLayer;
extern NSString *const IKImageBrowserCellForegroundLayer;
extern NSString *const IKImageBrowserCellSelectionLayer;
extern NSString *const IKImageBrowserCellPlaceHolderLayer;

@interface IKImageBrowserCell : NSObject {
@protected
    id _parent;
    void *_ibCellReserved;
}
- (IKImageBrowserView *)imageBrowserView;
- (id)representedItem;
- (NSUInteger)indexOfRepresentedItem;
- (NSRect)frame;
- (NSRect)imageContainerFrame;
- (NSRect)imageFrame;
- (NSRect)selectionFrame;
- (NSRect)titleFrame;
- (NSRect)subtitleFrame;
- (NSImageAlignment)imageAlignment;
- (BOOL)isSelected;
- (IKImageBrowserCellState)cellState;
- (CGFloat)opacity;
- (CALayer *)layerForType:(NSString *)type;
@end

#ifdef __cplusplus
}
#endif
