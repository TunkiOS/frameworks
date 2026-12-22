#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <ImageKit/ImageKitBase.h>

@class IKImageBrowserView;
@class IKImageBrowserCell;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    IKCellsStyleNone = 0,
    IKCellsStyleShadowed = 1,
    IKCellsStyleOutlined = 2,
    IKCellsStyleTitled = 4,
    IKCellsStyleSubtitled = 8
};

enum {
    IKGroupBezelStyle = 0,
    IKGroupDisclosureStyle
};

typedef enum {
    IKImageBrowserDropOn = 0,
    IKImageBrowserDropBefore = 1
} IKImageBrowserDropOperation;

@interface NSObject(IKImageBrowserDataSource)
- (NSUInteger)numberOfItemsInImageBrowser:(IKImageBrowserView *)aBrowser;
- (id)imageBrowser:(IKImageBrowserView *)aBrowser itemAtIndex:(NSUInteger)index;
- (void)imageBrowser:(IKImageBrowserView *)aBrowser removeItemsAtIndexes:(NSIndexSet *)indexes;
- (BOOL)imageBrowser:(IKImageBrowserView *)aBrowser moveItemsAtIndexes:(NSIndexSet *)indexes toIndex:(NSUInteger)destinationIndex;
- (NSUInteger)imageBrowser:(IKImageBrowserView *)aBrowser writeItemsAtIndexes:(NSIndexSet *)itemIndexes toPasteboard:(NSPasteboard *)pasteboard;
- (NSUInteger)numberOfGroupsInImageBrowser:(IKImageBrowserView *)aBrowser;
- (NSDictionary *)imageBrowser:(IKImageBrowserView *)aBrowser groupAtIndex:(NSUInteger)index;
@end

@interface NSObject(IKImageBrowserItem)
- (NSString *)imageUID;
- (NSString *)imageRepresentationType;
- (id)imageRepresentation;
- (NSUInteger)imageVersion;
- (NSString *)imageTitle;
- (NSString *)imageSubtitle;
@property (readonly, getter=isSelectable) BOOL selectable;
@end

API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@interface IKImageBrowserView : NSView <NSDraggingSource> {
@private
    id _dataSource;
    id _dragDestinationDelegate;
    NSScroller *_verticalScroller;
    NSScroller *_horizontalScroller;
    id _delegate;
    void *_reserved;
}
@end

@interface IKImageBrowserView(IKMainMethods)
- (id)initWithFrame:(NSRect)frame;
@property (assign) id dataSource;
- (void)reloadData;
@property (assign) id delegate;
@end

@interface IKImageBrowserView(IKAppearance)
- (void)setCellsStyleMask:(NSUInteger)mask;
- (NSUInteger)cellsStyleMask;
- (void)setConstrainsToOriginalSize:(BOOL)flag;
- (BOOL)constrainsToOriginalSize;
- (void)setBackgroundLayer:(CALayer *)aLayer;
- (CALayer *)backgroundLayer;
- (void)setForegroundLayer:(CALayer *)aLayer;
- (CALayer *)foregroundLayer;
- (IKImageBrowserCell *)newCellForRepresentedItem:(id)anItem;
- (IKImageBrowserCell *)cellForItemAtIndex:(NSUInteger)index;
@end

@interface IKImageBrowserView(IKBrowsing)
- (void)setZoomValue:(float)aValue;
- (float)zoomValue;
- (void)setContentResizingMask:(NSUInteger)mask;
- (NSUInteger)contentResizingMask;
- (void)scrollIndexToVisible:(NSInteger)index;
- (void)setCellSize:(NSSize)size;
- (NSSize)cellSize;
- (NSSize)intercellSpacing;
- (void)setIntercellSpacing:(NSSize)aSize;
- (NSInteger)indexOfItemAtPoint:(NSPoint)point;
- (NSRect)itemFrameAtIndex:(NSInteger)index;
- (NSIndexSet *)visibleItemIndexes;
- (NSIndexSet *)rowIndexesInRect:(NSRect)rect;
- (NSIndexSet *)columnIndexesInRect:(NSRect)rect;
- (NSRect)rectOfColumn:(NSUInteger)columnIndex;
- (NSRect)rectOfRow:(NSUInteger)rowIndex;
- (NSUInteger)numberOfRows;
- (NSUInteger)numberOfColumns;
- (void)setCanControlQuickLookPanel:(BOOL)flag;
- (BOOL)canControlQuickLookPanel;
@end

@interface IKImageBrowserView(IKSelectionReorderingAndGrouping)
- (NSIndexSet *)selectionIndexes;
- (void)setSelectionIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extendSelection;
- (void)setAllowsMultipleSelection:(BOOL)flag;
- (BOOL)allowsMultipleSelection;
- (void)setAllowsEmptySelection:(BOOL)flag;
- (BOOL)allowsEmptySelection;
- (void)setAllowsReordering:(BOOL)flag;
- (BOOL)allowsReordering;
- (void)setAnimates:(BOOL)flag;
- (BOOL)animates;
- (void)expandGroupAtIndex:(NSUInteger)index;
- (void)collapseGroupAtIndex:(NSUInteger)index;
- (BOOL)isGroupExpandedAtIndex:(NSUInteger)index;
@end

@interface IKImageBrowserView(IKDragNDrop)
- (void)setDraggingDestinationDelegate:(id)delegate;
- (id)draggingDestinationDelegate;
- (NSUInteger)indexAtLocationOfDroppedItem;
- (IKImageBrowserDropOperation)dropOperation;
- (void)setAllowsDroppingOnItems:(BOOL)flag;
- (BOOL)allowsDroppingOnItems;
- (void)setDropIndex:(NSInteger)index dropOperation:(IKImageBrowserDropOperation)operation;
@end

@interface NSObject(IKImageBrowserDelegate)
- (void)imageBrowserSelectionDidChange:(IKImageBrowserView *)aBrowser;
- (void)imageBrowser:(IKImageBrowserView *)aBrowser cellWasDoubleClickedAtIndex:(NSUInteger)index;
- (void)imageBrowser:(IKImageBrowserView *)aBrowser cellWasRightClickedAtIndex:(NSUInteger)index withEvent:(NSEvent *)event;
- (void)imageBrowser:(IKImageBrowserView *)aBrowser backgroundWasRightClickedWithEvent:(NSEvent *)event;
@end

extern NSString *const IKImageBrowserPathRepresentationType;
extern NSString *const IKImageBrowserNSURLRepresentationType;
extern NSString *const IKImageBrowserNSImageRepresentationType;
extern NSString *const IKImageBrowserCGImageRepresentationType;
extern NSString *const IKImageBrowserCGImageSourceRepresentationType;
extern NSString *const IKImageBrowserNSDataRepresentationType;
extern NSString *const IKImageBrowserNSBitmapImageRepresentationType;
extern NSString *const IKImageBrowserQTMovieRepresentationType;
extern NSString *const IKImageBrowserQTMoviePathRepresentationType;
extern NSString *const IKImageBrowserQCCompositionRepresentationType;
extern NSString *const IKImageBrowserQCCompositionPathRepresentationType;
extern NSString *const IKImageBrowserQuickLookPathRepresentationType;
extern NSString *const IKImageBrowserIconRefPathRepresentationType;
extern NSString *const IKImageBrowserIconRefRepresentationType;
extern NSString *const IKImageBrowserPDFPageRepresentationType;
extern NSString *const IKImageBrowserBackgroundColorKey;
extern NSString *const IKImageBrowserSelectionColorKey;
extern NSString *const IKImageBrowserCellsOutlineColorKey;
extern NSString *const IKImageBrowserCellsTitleAttributesKey;
extern NSString *const IKImageBrowserCellsHighlightedTitleAttributesKey;
extern NSString *const IKImageBrowserCellsSubtitleAttributesKey;
extern NSString *const IKImageBrowserGroupRangeKey;
extern NSString *const IKImageBrowserGroupBackgroundColorKey;
extern NSString *const IKImageBrowserGroupTitleKey;
extern NSString *const IKImageBrowserGroupStyleKey;
extern NSString *const IKImageBrowserGroupHeaderLayer;
extern NSString *const IKImageBrowserGroupFooterLayer;

#ifdef __cplusplus
}
#endif
