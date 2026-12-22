// Placeholder bodies for what ImageKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImageKit/ImageKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"CoreImage\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ImageCaptureCore\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImageKit: %s is not implemented\n", name);
    abort();
}


@implementation IKCameraDeviceView
- (id<IKCameraDeviceViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<IKCameraDeviceViewDelegate>)value { Stop(__func__); }
- (ICCameraDevice *)cameraDevice { Stop(__func__); }
- (void)setCameraDevice:(ICCameraDevice *)value { Stop(__func__); }
- (IKCameraDeviceViewDisplayMode)mode { Stop(__func__); }
- (void)setMode:(IKCameraDeviceViewDisplayMode)value { Stop(__func__); }
- (BOOL)hasDisplayModeTable { Stop(__func__); }
- (void)setHasDisplayModeTable:(BOOL)value { Stop(__func__); }
- (BOOL)hasDisplayModeIcon { Stop(__func__); }
- (void)setHasDisplayModeIcon:(BOOL)value { Stop(__func__); }
- (NSString *)downloadAllControlLabel { Stop(__func__); }
- (void)setDownloadAllControlLabel:(NSString *)value { Stop(__func__); }
- (NSString *)downloadSelectedControlLabel { Stop(__func__); }
- (void)setDownloadSelectedControlLabel:(NSString *)value { Stop(__func__); }
- (NSUInteger)iconSize { Stop(__func__); }
- (void)setIconSize:(NSUInteger)value { Stop(__func__); }
- (IKCameraDeviceViewTransferMode)transferMode { Stop(__func__); }
- (void)setTransferMode:(IKCameraDeviceViewTransferMode)value { Stop(__func__); }
- (BOOL)displaysDownloadsDirectoryControl { Stop(__func__); }
- (void)setDisplaysDownloadsDirectoryControl:(BOOL)value { Stop(__func__); }
- (NSURL *)downloadsDirectory { Stop(__func__); }
- (void)setDownloadsDirectory:(NSURL *)value { Stop(__func__); }
- (BOOL)displaysPostProcessApplicationControl { Stop(__func__); }
- (void)setDisplaysPostProcessApplicationControl:(BOOL)value { Stop(__func__); }
- (NSURL *)postProcessApplication { Stop(__func__); }
- (void)setPostProcessApplication:(NSURL *)value { Stop(__func__); }
- (BOOL)canRotateSelectedItemsLeft { Stop(__func__); }
- (BOOL)canRotateSelectedItemsRight { Stop(__func__); }
- (BOOL)canDeleteSelectedItems { Stop(__func__); }
- (BOOL)canDownloadSelectedItems { Stop(__func__); }
- (NSIndexSet *)selectedIndexes { Stop(__func__); }
- (void)selectIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extend { Stop(__func__); }
- (void)rotateLeft:(id)sender { Stop(__func__); }
- (void)rotateRight:(id)sender { Stop(__func__); }
- (void)deleteSelectedItems:(id)sender { Stop(__func__); }
- (void)downloadSelectedItems:(id)sender { Stop(__func__); }
- (void)downloadAllItems:(id)sender { Stop(__func__); }
- (void)setCustomIconSizeSlider:(NSSlider *)slider { Stop(__func__); }
- (void)setCustomModeControl:(NSSegmentedControl *)control { Stop(__func__); }
- (void)setCustomActionControl:(NSSegmentedControl *)control { Stop(__func__); }
- (void)setCustomRotateControl:(NSSegmentedControl *)control { Stop(__func__); }
- (void)setCustomDeleteControl:(NSSegmentedControl *)control { Stop(__func__); }
- (void)setShowStatusInfoAsWindowSubtitle:(BOOL)value { Stop(__func__); }
@end

@implementation IKDeviceBrowserView
- (id<IKDeviceBrowserViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<IKDeviceBrowserViewDelegate>)value { Stop(__func__); }
- (BOOL)displaysLocalCameras { Stop(__func__); }
- (void)setDisplaysLocalCameras:(BOOL)value { Stop(__func__); }
- (BOOL)displaysNetworkCameras { Stop(__func__); }
- (void)setDisplaysNetworkCameras:(BOOL)value { Stop(__func__); }
- (BOOL)displaysLocalScanners { Stop(__func__); }
- (void)setDisplaysLocalScanners:(BOOL)value { Stop(__func__); }
- (BOOL)displaysNetworkScanners { Stop(__func__); }
- (void)setDisplaysNetworkScanners:(BOOL)value { Stop(__func__); }
- (IKDeviceBrowserViewDisplayMode)mode { Stop(__func__); }
- (void)setMode:(IKDeviceBrowserViewDisplayMode)value { Stop(__func__); }
- (ICDevice *)selectedDevice { Stop(__func__); }
@end

@implementation IKFilterBrowserPanel
+ (id)filterBrowserPanelWithStyleMask:(unsigned int)styleMask { Stop(__func__); }
- (NSString *)filterName { Stop(__func__); }
- (void)beginWithOptions:(NSDictionary *)inOptions modelessDelegate:(id)modelessDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)beginSheetWithOptions:(NSDictionary *)inOptions modalForWindow:(NSWindow *)docWindow modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (int)runModalWithOptions:(NSDictionary *)inOptions { Stop(__func__); }
- (IKFilterBrowserView *)filterBrowserViewWithOptions:(NSDictionary *)inOptions { Stop(__func__); }
- (void)finish:(id)sender { Stop(__func__); }
@end

@implementation IKFilterBrowserView
- (void)setPreviewState:(BOOL)inState { Stop(__func__); }
- (NSString *)filterName { Stop(__func__); }
@end

@implementation IKFilterUIView
+ (id)viewWithFrame:(NSRect)frameRect filter:(CIFilter *)inFilter { Stop(__func__); }
- (id)initWithFrame:(NSRect)frameRect filter:(CIFilter *)inFilter { Stop(__func__); }
- (CIFilter *)filter { Stop(__func__); }
- (NSObjectController *)objectController { Stop(__func__); }
@end

@implementation IKImageBrowserCell
- (IKImageBrowserView *)imageBrowserView { Stop(__func__); }
- (id)representedItem { Stop(__func__); }
- (NSUInteger)indexOfRepresentedItem { Stop(__func__); }
- (NSRect)frame { Stop(__func__); }
- (NSRect)imageContainerFrame { Stop(__func__); }
- (NSRect)imageFrame { Stop(__func__); }
- (NSRect)selectionFrame { Stop(__func__); }
- (NSRect)titleFrame { Stop(__func__); }
- (NSRect)subtitleFrame { Stop(__func__); }
- (NSImageAlignment)imageAlignment { Stop(__func__); }
- (BOOL)isSelected { Stop(__func__); }
- (IKImageBrowserCellState)cellState { Stop(__func__); }
- (CGFloat)opacity { Stop(__func__); }
- (CALayer *)layerForType:(NSString *)type { Stop(__func__); }
@end

@implementation IKImageBrowserView
- (id)initWithFrame:(NSRect)frame { Stop(__func__); }
- (id)dataSource { Stop(__func__); }
- (void)setDataSource:(id)value { Stop(__func__); }
- (void)reloadData { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)value { Stop(__func__); }
- (void)setCellsStyleMask:(NSUInteger)mask { Stop(__func__); }
- (NSUInteger)cellsStyleMask { Stop(__func__); }
- (void)setConstrainsToOriginalSize:(BOOL)flag { Stop(__func__); }
- (BOOL)constrainsToOriginalSize { Stop(__func__); }
- (void)setBackgroundLayer:(CALayer *)aLayer { Stop(__func__); }
- (CALayer *)backgroundLayer { Stop(__func__); }
- (void)setForegroundLayer:(CALayer *)aLayer { Stop(__func__); }
- (CALayer *)foregroundLayer { Stop(__func__); }
- (IKImageBrowserCell *)newCellForRepresentedItem:(id)anItem { Stop(__func__); }
- (IKImageBrowserCell *)cellForItemAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setZoomValue:(float)aValue { Stop(__func__); }
- (float)zoomValue { Stop(__func__); }
- (void)setContentResizingMask:(NSUInteger)mask { Stop(__func__); }
- (NSUInteger)contentResizingMask { Stop(__func__); }
- (void)scrollIndexToVisible:(NSInteger)index { Stop(__func__); }
- (void)setCellSize:(NSSize)size { Stop(__func__); }
- (NSSize)cellSize { Stop(__func__); }
- (NSSize)intercellSpacing { Stop(__func__); }
- (void)setIntercellSpacing:(NSSize)aSize { Stop(__func__); }
- (NSInteger)indexOfItemAtPoint:(NSPoint)point { Stop(__func__); }
- (NSRect)itemFrameAtIndex:(NSInteger)index { Stop(__func__); }
- (NSIndexSet *)visibleItemIndexes { Stop(__func__); }
- (NSIndexSet *)rowIndexesInRect:(NSRect)rect { Stop(__func__); }
- (NSIndexSet *)columnIndexesInRect:(NSRect)rect { Stop(__func__); }
- (NSRect)rectOfColumn:(NSUInteger)columnIndex { Stop(__func__); }
- (NSRect)rectOfRow:(NSUInteger)rowIndex { Stop(__func__); }
- (NSUInteger)numberOfRows { Stop(__func__); }
- (NSUInteger)numberOfColumns { Stop(__func__); }
- (void)setCanControlQuickLookPanel:(BOOL)flag { Stop(__func__); }
- (BOOL)canControlQuickLookPanel { Stop(__func__); }
- (NSIndexSet *)selectionIndexes { Stop(__func__); }
- (void)setSelectionIndexes:(NSIndexSet *)indexes byExtendingSelection:(BOOL)extendSelection { Stop(__func__); }
- (void)setAllowsMultipleSelection:(BOOL)flag { Stop(__func__); }
- (BOOL)allowsMultipleSelection { Stop(__func__); }
- (void)setAllowsEmptySelection:(BOOL)flag { Stop(__func__); }
- (BOOL)allowsEmptySelection { Stop(__func__); }
- (void)setAllowsReordering:(BOOL)flag { Stop(__func__); }
- (BOOL)allowsReordering { Stop(__func__); }
- (void)setAnimates:(BOOL)flag { Stop(__func__); }
- (BOOL)animates { Stop(__func__); }
- (void)expandGroupAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)collapseGroupAtIndex:(NSUInteger)index { Stop(__func__); }
- (BOOL)isGroupExpandedAtIndex:(NSUInteger)index { Stop(__func__); }
- (void)setDraggingDestinationDelegate:(id)delegate { Stop(__func__); }
- (id)draggingDestinationDelegate { Stop(__func__); }
- (NSUInteger)indexAtLocationOfDroppedItem { Stop(__func__); }
- (IKImageBrowserDropOperation)dropOperation { Stop(__func__); }
- (void)setAllowsDroppingOnItems:(BOOL)flag { Stop(__func__); }
- (BOOL)allowsDroppingOnItems { Stop(__func__); }
- (void)setDropIndex:(NSInteger)index dropOperation:(IKImageBrowserDropOperation)operation { Stop(__func__); }
- (NSDragOperation)draggingSession:(nonnull NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context { Stop(__func__); }
@end

@implementation IKImageEditPanel
- (id<IKImageEditPanelDataSource>)dataSource { Stop(__func__); }
- (void)setDataSource:(id<IKImageEditPanelDataSource>)value { Stop(__func__); }
- (NSArray *)filterArray { Stop(__func__); }
+ (IKImageEditPanel *)sharedImageEditPanel { Stop(__func__); }
- (void)reloadData { Stop(__func__); }
@end

@implementation IKImageView
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)value { Stop(__func__); }
- (CGFloat)zoomFactor { Stop(__func__); }
- (void)setZoomFactor:(CGFloat)value { Stop(__func__); }
- (CGFloat)rotationAngle { Stop(__func__); }
- (void)setRotationAngle:(CGFloat)value { Stop(__func__); }
- (NSString *)currentToolMode { Stop(__func__); }
- (void)setCurrentToolMode:(NSString *)value { Stop(__func__); }
- (BOOL)autoresizes { Stop(__func__); }
- (void)setAutoresizes:(BOOL)value { Stop(__func__); }
- (BOOL)hasHorizontalScroller { Stop(__func__); }
- (void)setHasHorizontalScroller:(BOOL)value { Stop(__func__); }
- (BOOL)hasVerticalScroller { Stop(__func__); }
- (void)setHasVerticalScroller:(BOOL)value { Stop(__func__); }
- (BOOL)autohidesScrollers { Stop(__func__); }
- (void)setAutohidesScrollers:(BOOL)value { Stop(__func__); }
- (BOOL)supportsDragAndDrop { Stop(__func__); }
- (void)setSupportsDragAndDrop:(BOOL)value { Stop(__func__); }
- (BOOL)editable { Stop(__func__); }
- (void)setEditable:(BOOL)value { Stop(__func__); }
- (BOOL)doubleClickOpensImageEditPanel { Stop(__func__); }
- (void)setDoubleClickOpensImageEditPanel:(BOOL)value { Stop(__func__); }
- (CIFilter *)imageCorrection { Stop(__func__); }
- (void)setImageCorrection:(CIFilter *)value { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)value { Stop(__func__); }
- (void)setImage:(CGImageRef)image imageProperties:(NSDictionary *)metaData { Stop(__func__); }
- (void)setImageWithURL:(NSURL *)url { Stop(__func__); }
- (CGImageRef)image { Stop(__func__); }
- (NSSize)imageSize { Stop(__func__); }
- (NSDictionary *)imageProperties { Stop(__func__); }
- (void)setRotationAngle:(CGFloat)rotationAngle centerPoint:(NSPoint)centerPoint { Stop(__func__); }
- (void)rotateImageLeft:(id)sender { Stop(__func__); }
- (void)rotateImageRight:(id)sender { Stop(__func__); }
- (void)setImageZoomFactor:(CGFloat)zoomFactor centerPoint:(NSPoint)centerPoint { Stop(__func__); }
- (void)zoomImageToRect:(NSRect)rect { Stop(__func__); }
- (void)zoomImageToFit:(id)sender { Stop(__func__); }
- (void)zoomImageToActualSize:(id)sender { Stop(__func__); }
- (void)zoomIn:(id)sender { Stop(__func__); }
- (void)zoomOut:(id)sender { Stop(__func__); }
- (void)flipImageHorizontal:(id)sender { Stop(__func__); }
- (void)flipImageVertical:(id)sender { Stop(__func__); }
- (void)crop:(id)sender { Stop(__func__); }
- (void)setOverlay:(CALayer *)layer forType:(NSString *)layerType { Stop(__func__); }
- (CALayer *)overlayForType:(NSString *)layerType { Stop(__func__); }
- (void)scrollToPoint:(NSPoint)point { Stop(__func__); }
- (void)scrollToRect:(NSRect)rect { Stop(__func__); }
- (NSPoint)convertViewPointToImagePoint:(NSPoint)viewPoint { Stop(__func__); }
- (NSRect)convertViewRectToImageRect:(NSRect)viewRect { Stop(__func__); }
- (NSPoint)convertImagePointToViewPoint:(NSPoint)imagePoint { Stop(__func__); }
- (NSRect)convertImageRectToViewRect:(NSRect)imageRect { Stop(__func__); }
@end

@implementation IKPictureTaker
+ (IKPictureTaker *)pictureTaker { Stop(__func__); }
- (NSInteger)runModal { Stop(__func__); }
- (void)beginPictureTakerWithDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)beginPictureTakerSheetForWindow:(NSWindow *)aWindow withDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)popUpRecentsMenuForView:(NSView *)aView withDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)setInputImage:(NSImage *)image { Stop(__func__); }
- (NSImage *)inputImage { Stop(__func__); }
- (NSImage *)outputImage { Stop(__func__); }
- (void)setMirroring:(BOOL)b { Stop(__func__); }
- (BOOL)mirroring { Stop(__func__); }
@end

@implementation IKSaveOptions
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)value { Stop(__func__); }
- (NSDictionary *)imageProperties { Stop(__func__); }
- (NSString *)imageUTType { Stop(__func__); }
- (NSDictionary *)userSelection { Stop(__func__); }
- (instancetype)initWithImageProperties:(NSDictionary *)imageProperties imageUTType:(NSString *)imageUTType { Stop(__func__); }
- (void)addSaveOptionsAccessoryViewToSavePanel:(NSSavePanel *)savePanel { Stop(__func__); }
- (void)addSaveOptionsToView:(NSView *)view { Stop(__func__); }
- (BOOL)rememberLastSetting { Stop(__func__); }
- (void)setRememberLastSetting:(BOOL)value { Stop(__func__); }
@end

@implementation IKScannerDeviceView
- (id<IKScannerDeviceViewDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<IKScannerDeviceViewDelegate>)value { Stop(__func__); }
- (ICScannerDevice *)scannerDevice { Stop(__func__); }
- (void)setScannerDevice:(ICScannerDevice *)value { Stop(__func__); }
- (IKScannerDeviceViewDisplayMode)mode { Stop(__func__); }
- (void)setMode:(IKScannerDeviceViewDisplayMode)value { Stop(__func__); }
- (BOOL)hasDisplayModeSimple { Stop(__func__); }
- (void)setHasDisplayModeSimple:(BOOL)value { Stop(__func__); }
- (BOOL)hasDisplayModeAdvanced { Stop(__func__); }
- (void)setHasDisplayModeAdvanced:(BOOL)value { Stop(__func__); }
- (IKScannerDeviceViewTransferMode)transferMode { Stop(__func__); }
- (void)setTransferMode:(IKScannerDeviceViewTransferMode)value { Stop(__func__); }
- (NSString *)scanControlLabel { Stop(__func__); }
- (void)setScanControlLabel:(NSString *)value { Stop(__func__); }
- (NSString *)overviewControlLabel { Stop(__func__); }
- (void)setOverviewControlLabel:(NSString *)value { Stop(__func__); }
- (BOOL)displaysDownloadsDirectoryControl { Stop(__func__); }
- (void)setDisplaysDownloadsDirectoryControl:(BOOL)value { Stop(__func__); }
- (NSURL *)downloadsDirectory { Stop(__func__); }
- (void)setDownloadsDirectory:(NSURL *)value { Stop(__func__); }
- (NSString *)documentName { Stop(__func__); }
- (void)setDocumentName:(NSString *)value { Stop(__func__); }
- (BOOL)displaysPostProcessApplicationControl { Stop(__func__); }
- (void)setDisplaysPostProcessApplicationControl:(BOOL)value { Stop(__func__); }
- (NSURL *)postProcessApplication { Stop(__func__); }
- (void)setPostProcessApplication:(NSURL *)value { Stop(__func__); }
@end

@implementation IKSlideshow
- (NSTimeInterval)autoPlayDelay { Stop(__func__); }
- (void)setAutoPlayDelay:(NSTimeInterval)value { Stop(__func__); }
+ (IKSlideshow *)sharedSlideshow { Stop(__func__); }
- (void)runSlideshowWithDataSource:(id<IKSlideshowDataSource>)dataSource inMode:(NSString *)slideshowMode options:(NSDictionary *)slideshowOptions { Stop(__func__); }
- (void)stopSlideshow:(id)sender { Stop(__func__); }
- (void)reloadData { Stop(__func__); }
- (void)reloadSlideshowItemAtIndex:(NSUInteger)index { Stop(__func__); }
- (NSUInteger)indexOfCurrentSlideshowItem { Stop(__func__); }
+ (BOOL)canExportToApplication:(NSString *)applicationBundleIdentifier { Stop(__func__); }
+ (void)exportSlideshowItem:(id)item toApplication:(NSString *)applicationBundleIdentifier { Stop(__func__); }
@end

@implementation CIFilter (ImageKitPlaceholders)
- (IKFilterUIView *)viewForUIConfiguration:(NSDictionary *)inUIConfiguration excludedKeys:(NSArray *)inKeys { Stop(__func__); }
@end

@implementation NSObject (ImageKitPlaceholders)
- (NSString *)imageTitle { Stop(__func__); }
- (NSString *)imageSubtitle { Stop(__func__); }
@end
