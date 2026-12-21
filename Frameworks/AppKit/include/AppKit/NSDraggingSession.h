#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSDragging.h>

NS_ASSUME_NONNULL_BEGIN

@class NSDraggingItem, NSGestureRecognizer, NSImage, NSPasteboard;

/// A drag in progress, started by a view or window with its items; the source can change how the
/// items are shown while it runs.
API_AVAILABLE(macos(10.7))
@interface NSDraggingSession : NSObject
/// How the items are arranged while they move; the default arrangement until set.
@property NSDraggingFormation draggingFormation;
/// Whether the items slide back where they came from when no destination takes them; yes at first.
@property BOOL animatesToStartingPositionsOnCancelOrFail;
/// The item the others follow; the first at first.
@property NSInteger draggingLeaderIndex;
/// The pasteboard the items were written to.
@property(readonly) NSPasteboard *draggingPasteboard;
/// A number that names this drag among all drags.
@property(readonly) NSInteger draggingSequenceNumber;
/// The pointer, in screen coordinates.
@property(readonly) NSPoint draggingLocation;
/// Calls the block with each item of the drag whose object is of one of the classes.
- (void)enumerateDraggingItemsWithOptions:(NSDraggingItemEnumerationOptions)enumOpts forView:(nullable NSView *)view classes:(NSArray<Class> *)classArray searchOptions:(NSDictionary<NSPasteboardReadingOptionKey, id> *)searchOptions usingBlock:(void (NS_NOESCAPE ^)(NSDraggingItem *draggingItem, NSInteger idx, BOOL *stop))block;
@end

NS_ASSUME_NONNULL_END
