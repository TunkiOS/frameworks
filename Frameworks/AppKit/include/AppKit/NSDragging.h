#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSPasteboard.h>

NS_ASSUME_NONNULL_BEGIN

@class NSDraggingItem, NSDraggingSession, NSImage, NSPasteboard, NSView, NSWindow;

/// What a drop target is told about a drag in progress: where it is, what it carries and what the
/// source allows.
@protocol NSDraggingInfo <NSObject>
@required
/// The window the drag is over.
@property (nullable, readonly) NSWindow *draggingDestinationWindow NS_SWIFT_UI_ACTOR;
/// The operations the source allows, narrowed by the modifier keys held.
@property (readonly) NSDragOperation draggingSourceOperationMask NS_SWIFT_UI_ACTOR;
/// The pointer, in the coordinates of the destination window.
@property (readonly) NSPoint draggingLocation NS_SWIFT_UI_ACTOR;
/// The origin of the dragged image, in the coordinates of the destination window.
@property (readonly) NSPoint draggedImageLocation NS_SWIFT_UI_ACTOR;
/// The image being dragged.
@property (nullable, readonly) NSImage *draggedImage API_DEPRECATED("Use NSDraggingItem objects instead", macos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
/// The pasteboard that holds the dragged data.
@property (readonly) NSPasteboard *draggingPasteboard NS_SWIFT_UI_ACTOR;
/// The object that started the drag, when it is in this application.
@property (nullable, readonly) id draggingSource NS_SWIFT_UI_ACTOR;
/// A number that names this drag among all drags.
@property (readonly) NSInteger draggingSequenceNumber NS_SWIFT_UI_ACTOR;
/// Moves the dragged image to a point on the screen.
- (void)slideDraggedImageTo:(NSPoint)screenPoint NS_SWIFT_UI_ACTOR;
/// The names of the promised files written into a folder.
- (nullable NSArray<NSString *> *)namesOfPromisedFilesDroppedAtDestination:(NSURL *)dropDestination API_DEPRECATED("Use NSFilePromiseReceiver objects instead", macos(10.0,10.13));
/// How the dragged items are arranged while over the destination.
@property NSDraggingFormation draggingFormation NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.7));
/// Whether a drop animates the items to their places in the destination.
@property BOOL animatesToDestination NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.7));
/// How many of the items the destination would take.
@property NSInteger numberOfValidItemsForDrop NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.7));
/// Calls the block with an item for each object on the pasteboard of the classes given.
- (void)enumerateDraggingItemsWithOptions:(NSDraggingItemEnumerationOptions)enumOpts forView:(nullable  NSView *)view classes:(NSArray<Class> *)classArray searchOptions:(NSDictionary<NSPasteboardReadingOptionKey, id> *)searchOptions usingBlock:(void (^)(NSDraggingItem *draggingItem, NSInteger idx, BOOL *stop))block NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.7));
/// How the destination should show that it springs open.
@property (readonly) NSSpringLoadingHighlight springLoadingHighlight NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
/// Starts the spring-loading delay again.
- (void)resetSpringLoading NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
@end

/// What a view or window that takes drops answers as a drag moves over it.
@protocol NSDraggingDestination <NSObject>
@optional
/// A drag came over the destination; the answer is the operation it would do.
- (NSDragOperation)draggingEntered:(id <NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// The drag moved over the destination; the answer is the operation it would do now.
- (NSDragOperation)draggingUpdated:(id <NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// The drag left the destination.
- (void)draggingExited:(nullable id <NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// The items were let go over the destination; no turns the drop down.
- (BOOL)prepareForDragOperation:(id <NSDraggingInfo>)sender NS_SWIFT_NAME(prepareForDragOperation(_:)) NS_SWIFT_UI_ACTOR;
/// Takes the dropped data; no means nothing was taken.
- (BOOL)performDragOperation:(id <NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// The drop is done.
- (void)concludeDragOperation:(nullable id <NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// The drag ended, whether or not it dropped here.
- (void)draggingEnded:(id<NSDraggingInfo>)sender NS_SWIFT_UI_ACTOR;
/// Whether the destination wants updates while the pointer stays still.
- (BOOL)wantsPeriodicDraggingUpdates NS_SWIFT_UI_ACTOR;
/// A chance to change the images of the items to how they would look when dropped.
- (void)updateDraggingItemsForDrag:(nullable id <NSDraggingInfo>)sender NS_SWIFT_NAME(updateDraggingItemsForDrag(_:)) NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.7));
@end

/// What the object that starts a drag answers about it.
@protocol NSDraggingSource <NSObject>
@required
/// The operations the source allows, inside or outside the application.
- (NSDragOperation)draggingSession:(NSDraggingSession *)session sourceOperationMaskForDraggingContext:(NSDraggingContext)context NS_SWIFT_UI_ACTOR;
@optional
/// The drag is about to start at a point on the screen.
- (void)draggingSession:(NSDraggingSession *)session willBeginAtPoint:(NSPoint)screenPoint NS_SWIFT_UI_ACTOR;
/// The drag moved to a point on the screen.
- (void)draggingSession:(NSDraggingSession *)session movedToPoint:(NSPoint)screenPoint NS_SWIFT_UI_ACTOR;
/// The drag ended at a point on the screen with the operation done, none when nothing took it.
- (void)draggingSession:(NSDraggingSession *)session endedAtPoint:(NSPoint)screenPoint operation:(NSDragOperation)operation NS_SWIFT_UI_ACTOR;
/// Whether the modifier keys leave the allowed operations alone.
- (BOOL)ignoreModifierKeysForDraggingSession:(NSDraggingSession *)session NS_SWIFT_UI_ACTOR;
@end

/// What a destination that opens when a drag rests on it answers.
@protocol NSSpringLoadingDestination <NSObject>
@required
/// The destination should open, or close again.
- (void)springLoadingActivated:(BOOL)activated draggingInfo:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
/// The highlight the destination shows changed.
- (void)springLoadingHighlightChanged:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
@optional
/// A drag came over the destination; the answer is how it springs open.
- (NSSpringLoadingOptions)springLoadingEntered:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
/// The drag moved over the destination; the answer is how it springs open now.
- (NSSpringLoadingOptions)springLoadingUpdated:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
/// The drag left the destination.
- (void)springLoadingExited:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
/// The drag ended.
- (void)draggingEnded:(id <NSDraggingInfo>)draggingInfo NS_SWIFT_UI_ACTOR API_AVAILABLE(macos(10.11));
@end

NS_ASSUME_NONNULL_END
