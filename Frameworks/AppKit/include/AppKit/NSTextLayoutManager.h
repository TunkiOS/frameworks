#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextContainer;
@class NSTextStorage;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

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
/// Makes an empty range at the location.
- (nonnull instancetype)initWithLocation:(nonnull id<NSTextLocation>)location NS_SWIFT_NAME(init(location:)) API_UNAVAILABLE(macCatalyst);
/// Whether the ranges start and end at equal locations.
- (BOOL)isEqualToTextRange:(nonnull NSTextRange *)textRange API_UNAVAILABLE(macCatalyst);
/// Whether the location is at or after the start and before the end.
- (BOOL)containsLocation:(nonnull id<NSTextLocation>)location NS_SWIFT_NAME(contains(_:)) API_UNAVAILABLE(macCatalyst);
/// Whether the other range starts at or after the start and ends at or before the end.
- (BOOL)containsRange:(nonnull NSTextRange *)textRange NS_SWIFT_NAME(contains(_:)) API_UNAVAILABLE(macCatalyst);
/// Whether the ranges share a stretch; ranges that only touch do not.
- (BOOL)intersectsWithTextRange:(nonnull NSTextRange *)textRange NS_SWIFT_NAME(intersects(_:)) API_UNAVAILABLE(macCatalyst);
/// The stretch the ranges share, or nil.
- (nullable instancetype)textRangeByIntersectingWithTextRange:(nonnull NSTextRange *)textRange NS_SWIFT_NAME(intersection(_:)) API_UNAVAILABLE(macCatalyst);
/// The range from the earlier start to the later end.
- (nonnull instancetype)textRangeByFormingUnionWithTextRange:(nonnull NSTextRange *)textRange NS_SWIFT_NAME(union(_:)) API_UNAVAILABLE(macCatalyst);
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
/// Reads a content manager; it has no layout managers.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Writes nothing: whoever owns the object sets it up.
- (void)encodeWithCoder:(nonnull NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Yes: these objects may be in secure archives.
@property (class, readonly) BOOL supportsSecureCoding API_UNAVAILABLE(macCatalyst);
/// The layout manager whose selection is the one edited; nil until set.
@property(strong, nullable) NSTextLayoutManager *primaryTextLayoutManager API_UNAVAILABLE(macCatalyst);
/// Brings the layout managers up to date with the content, then calls the handler with no error.
- (void)synchronizeTextLayoutManagers:(nullable void (^)(NSError * _Nullable __strong))completionHandler API_UNAVAILABLE(macCatalyst);
/// The elements that share a stretch with the range.
- (nonnull NSArray<NSTextElement *> *)textElementsForRange:(nonnull NSTextRange *)range API_UNAVAILABLE(macCatalyst);
/// Whether an editing transaction is running.
@property(readonly) BOOL hasEditingTransaction API_UNAVAILABLE(macCatalyst);
/// Records that the range changed into the new range: the layout managers lay it out again.
- (void)recordEditActionInRange:(nonnull NSTextRange *)originalTextRange newTextRange:(nonnull NSTextRange *)newTextRange API_UNAVAILABLE(macCatalyst);
/// Whether layout managers follow edits as they are made; yes to begin with.
@property BOOL automaticallySynchronizesTextLayoutManagers API_UNAVAILABLE(macCatalyst);
/// Whether edits made through elements go to the backing store at once; no to begin with.
@property BOOL automaticallySynchronizesToBackingStore API_UNAVAILABLE(macCatalyst);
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
/// A copy of the text storage's contents; setting it replaces them.
@property(copy, nullable) NSAttributedString *attributedString API_UNAVAILABLE(macCatalyst);
/// The text of a paragraph element.
- (nullable NSAttributedString *)attributedStringForTextElement:(nonnull NSTextElement *)textElement API_UNAVAILABLE(macCatalyst);
/// A paragraph element of the text, not placed in the document.
- (nullable NSTextElement *)textElementForAttributedString:(nonnull NSAttributedString *)attributedString API_UNAVAILABLE(macCatalyst);
/// The range grown so it does not split a composed character; nil when it needs no change.
- (nullable NSTextRange *)adjustedRangeFromRange:(nonnull NSTextRange *)textRange forEditingTextSelection:(BOOL)forEditingTextSelection API_UNAVAILABLE(macCatalyst);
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
/// Reads a layout manager; it has no container and no content.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Writes nothing: whoever owns the object sets it up.
- (void)encodeWithCoder:(nonnull NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Yes: these objects may be in secure archives.
@property (class, readonly) BOOL supportsSecureCoding API_UNAVAILABLE(macCatalyst);
/// The delegate, not retained.
@property(weak, nullable) id<NSTextLayoutManagerDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// Whether the leading of fonts counts in line heights; yes to begin with.
@property BOOL usesFontLeading API_UNAVAILABLE(macCatalyst);
/// Whether layout is cut short for text that would take too long; no to begin with.
@property BOOL limitsLayoutForSuspiciousContents API_UNAVAILABLE(macCatalyst);
/// Whether words are hyphenated at line ends; no to begin with.
@property BOOL usesHyphenation API_UNAVAILABLE(macCatalyst);
/// Whether natural alignment follows the paragraph's writing direction; yes to begin with.
@property BOOL resolvesNaturalAlignmentWithBaseWritingDirection API_UNAVAILABLE(macCatalyst);
/// Moves every layout manager of the current content manager to the other one.
- (void)replaceTextContentManager:(nonnull NSTextContentManager *)textContentManager NS_SWIFT_NAME(replace(_:)) API_UNAVAILABLE(macCatalyst);
/// The rectangle the laid-out fragments take in the container; zero before layout.
@property(readonly) CGRect usageBoundsForTextContainer API_UNAVAILABLE(macCatalyst);
/// The queue layout would run on; kept.
@property(strong, nullable) NSOperationQueue *layoutQueue API_UNAVAILABLE(macCatalyst);
/// Lays out the fragments down to the bottom of the rectangle.
- (void)ensureLayoutForBounds:(CGRect)bounds NS_SWIFT_NAME(ensureLayout(for:)) API_UNAVAILABLE(macCatalyst);
/// Drops the layout of the range.
- (void)invalidateLayoutForRange:(nonnull NSTextRange *)range API_UNAVAILABLE(macCatalyst);
/// The fragment whose frame spans the height of the point, or nil.
- (nullable NSTextLayoutFragment *)textLayoutFragmentForPosition:(CGPoint)position NS_SWIFT_NAME(textLayoutFragment(for:)) API_UNAVAILABLE(macCatalyst);
/// The fragment whose element holds the location, or nil.
- (nullable NSTextLayoutFragment *)textLayoutFragmentForLocation:(nonnull id<NSTextLocation>)location API_UNAVAILABLE(macCatalyst);
/// Hands the fragments from the location to the block, forward or in reverse, until it returns no; returns where it stopped.
- (nullable id<NSTextLocation>)enumerateTextLayoutFragmentsFromLocation:(nullable id<NSTextLocation>)location options:(NSTextLayoutFragmentEnumerationOptions)options usingBlock:(nonnull BOOL (^)(NSTextLayoutFragment * _Nonnull __strong))block API_UNAVAILABLE(macCatalyst);
/// The selections; none to begin with.
@property(strong) NSArray<NSTextSelection *> * _Nonnull textSelections API_UNAVAILABLE(macCatalyst);
/// The navigation over this layout manager, made the first time it is asked for.
@property(strong) NSTextSelectionNavigation * _Nonnull textSelectionNavigation API_UNAVAILABLE(macCatalyst);
/// Hands the runs of rendering attributes from the location to the block, until it returns no.
- (void)enumerateRenderingAttributesFromLocation:(nonnull id<NSTextLocation>)location reverse:(BOOL)reverse usingBlock:(nonnull BOOL (^)(NSTextLayoutManager * _Nonnull __strong, NSDictionary<NSAttributedStringKey,id> * _Nonnull __strong, NSTextRange * _Nonnull __strong))block API_UNAVAILABLE(macCatalyst);
/// Gives the range only these rendering attributes.
- (void)setRenderingAttributes:(nonnull NSDictionary<NSAttributedStringKey,id> *)renderingAttributes forTextRange:(nonnull NSTextRange *)textRange API_UNAVAILABLE(macCatalyst);
/// Adds a rendering attribute to the range; a nil value removes it.
- (void)addRenderingAttribute:(nonnull NSAttributedStringKey)renderingAttribute value:(nullable id)value forTextRange:(nonnull NSTextRange *)textRange API_UNAVAILABLE(macCatalyst);
/// Removes a rendering attribute from the range.
- (void)removeRenderingAttribute:(nonnull NSAttributedStringKey)renderingAttribute forTextRange:(nonnull NSTextRange *)textRange API_UNAVAILABLE(macCatalyst);
/// Drops the rendering attributes of the range and asks the validator for the fragments there.
- (void)invalidateRenderingAttributesForTextRange:(nonnull NSTextRange *)textRange API_UNAVAILABLE(macCatalyst);
/// Called for a fragment whose rendering attributes were dropped, to set them again.
@property(copy, nullable) void (^renderingAttributesValidator)(NSTextLayoutManager * _Nonnull __strong, NSTextLayoutFragment * _Nonnull __strong) API_UNAVAILABLE(macCatalyst);
/// The attributes links are drawn with: the link color, underlined.
@property(readonly, class) NSDictionary<NSAttributedStringKey,id> * _Nonnull linkRenderingAttributes API_UNAVAILABLE(macCatalyst);
/// The attributes the link at the location is drawn with: the delegate's, or the class's.
- (nonnull NSDictionary<NSAttributedStringKey,id> *)renderingAttributesForLink:(nonnull id)link atLocation:(nonnull id<NSTextLocation>)location API_UNAVAILABLE(macCatalyst);
/// Hands the block the rectangle of the range on each line, with the baseline's distance from the rectangle's top.
- (void)enumerateTextSegmentsInRange:(nonnull NSTextRange *)textRange type:(NSTextLayoutManagerSegmentType)type options:(NSTextLayoutManagerSegmentOptions)options usingBlock:(nonnull BOOL (^)(NSTextRange * _Nullable __strong, CGRect, CGFloat, NSTextContainer * _Nonnull __strong))block API_UNAVAILABLE(macCatalyst);
/// Replaces the range with the text of the elements.
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withTextElements:(nonnull NSArray<NSTextElement *> *)textElements API_UNAVAILABLE(macCatalyst);
/// Replaces the range with the attributed string.
- (void)replaceContentsInRange:(nonnull NSTextRange *)range withAttributedString:(nonnull NSAttributedString *)attributedString API_UNAVAILABLE(macCatalyst);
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
/// The part of the container that is visible, as the delegate last gave it; zero before layout.
@property(readonly) CGRect viewportBounds API_UNAVAILABLE(macCatalyst);
/// The text laid out at the last layout of the viewport; nil before.
@property(readonly, nullable) NSTextRange *viewportRange API_UNAVAILABLE(macCatalyst);
/// Moves the viewport so the location's fragment is at its top, and returns that fragment's top.
- (CGFloat)relocateViewportToTextLocation:(nonnull id<NSTextLocation>)textLocation API_UNAVAILABLE(macCatalyst);
/// Moves the viewport down by the offset (up when negative).
- (void)adjustViewportByVerticalOffset:(CGFloat)verticalOffset API_UNAVAILABLE(macCatalyst);
@end

/// References the system declares as not retained (weak). Their accessors are
/// written in Objective-C, so the class exports no setter the system lacks.
@interface NSTextLayoutManager (UnretainedReferences)

/// The content manager laid out, not retained.
@property (nullable, readonly, weak) NSTextContentManager *textContentManager;

@end

#endif

NS_ASSUME_NONNULL_END
