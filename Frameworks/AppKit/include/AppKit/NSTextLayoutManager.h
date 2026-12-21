#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextContainer;
@class NSTextStorage;

NS_ASSUME_NONNULL_BEGIN

/// A stretch of a document between two locations. An empty range starts
/// and ends at the same location.
@interface NSTextRange : NSObject
/// Makes a range from the location to the end location (the location itself when nil); nil when the end comes before the start.
- (nullable instancetype)initWithLocation:(id<NSTextLocation>)location endLocation:(nullable id<NSTextLocation>)endLocation NS_DESIGNATED_INITIALIZER;
/// Whether the range starts and ends at the same location.
@property (readonly, getter=isEmpty) BOOL empty;
/// Where the range starts.
@property (readonly, strong) id<NSTextLocation> location;
/// Where the range ends.
@property (readonly, strong) id<NSTextLocation> endLocation;
@end

/// The keeper of a document's content for the layout managers that show it.
@interface NSTextContentManager : NSObject
/// Makes a content manager with no layout managers.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The delegate, not retained.
@property (nullable, weak) id<NSTextContentManagerDelegate> delegate;
/// The layout managers showing the content.
@property (readonly, copy) NSArray<NSTextLayoutManager *> *textLayoutManagers;
/// Adds a layout manager; it leaves the content manager it had.
- (void)addTextLayoutManager:(NSTextLayoutManager *)textLayoutManager;
/// Removes a layout manager.
- (void)removeTextLayoutManager:(NSTextLayoutManager *)textLayoutManager;
/// Runs the block as one change of the content.
- (void)performEditingTransactionUsingBlock:(void (NS_NOESCAPE ^)(void))transaction;
/// The whole document: empty here, as a plain content manager holds no text.
@property (readonly, strong) NSTextRange *documentRange;
@end

/// A content manager over a text storage; a location is an offset in its string.
@interface NSTextContentStorage : NSTextContentManager
/// Whether the markers of text lists are part of the content; no by default.
@property BOOL includesTextListMarkers;
/// The location the offset away from the location, or nil outside the document.
- (nullable id<NSTextLocation>)locationFromLocation:(id<NSTextLocation>)location withOffset:(NSInteger)offset NS_SWIFT_NAME(location(_:offsetBy:));
/// The number of characters from one location to the other.
- (NSInteger)offsetFromLocation:(id<NSTextLocation>)from toLocation:(id<NSTextLocation>)to NS_SWIFT_NAME(offset(from:to:));
/// The text storage the content is kept in; a new, empty one to begin with.
@property (nullable, strong) NSTextStorage *textStorage;
@end

/// The delegate of a content storage, with the type the storage gives it. It
/// is the content manager's delegate, which keeps and answers it.
@interface NSTextContentStorage (NSTextContentStorageDelegateType)
/// The delegate, not retained.
@property (weak, nullable) id<NSTextContentStorageDelegate> delegate;
@end

/// Lays out a content manager's document in a text container. The layout
/// is made by a layout manager kept inside it, so text views show it the
/// way they show other text.
@interface NSTextLayoutManager : NSObject
/// Makes a layout manager with no container and no content.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// The container the text is laid out in.
@property (nullable, strong, readwrite) NSTextContainer *textContainer;
/// The controller of the visible part of the layout, made when first asked for.
@property (readonly, strong) NSTextViewportLayoutController *textViewportLayoutController;
/// Lays out the range: the text view showing the container is redrawn.
- (void)ensureLayoutForRange:(NSTextRange *)range;
/// The content manager's whole document; an empty range without one.
@property (readonly, strong) NSTextRange *documentRange;
@end

/// Lays out the part of a document that can be seen, telling its delegate before and after.
@interface NSTextViewportLayoutController : NSObject
/// Makes a controller for the layout manager, which is not retained.
- (instancetype)initWithTextLayoutManager:(NSTextLayoutManager *)textLayoutManager NS_DESIGNATED_INITIALIZER;
/// The delegate, not retained.
@property (nullable, weak) id<NSTextViewportLayoutControllerDelegate> delegate;
/// The layout manager, not retained.
@property (nullable, readonly, weak) NSTextLayoutManager *textLayoutManager;
/// Lays out the document: the delegate hears before and after.
- (void)layoutViewport;
@end

/// References the system declares as not retained (weak). Their accessors are
/// written in Objective-C, so the class exports no setter the system lacks.
@interface NSTextLayoutManager (UnretainedReferences)

/// The content manager laid out, not retained.
@property (nullable, readonly, weak) NSTextContentManager *textContentManager;

@end

NS_ASSUME_NONNULL_END
