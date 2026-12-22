#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextLayoutManager;
@protocol NSTextLayoutManagerDelegate;
@class NSTextAttachment, NSTextAttachmentViewProvider, NSTextContainer, NSTextContentManager, NSTextElement, NSTextLayoutFragment, NSTextRange, NSTextSelection, NSTextSelectionNavigation, NSTextViewportLayoutController;
@protocol NSTextLocation, NSTextSelectionDataSource;

/// What a segment of a range is measured for.
typedef NS_ENUM(NSInteger, NSTextLayoutManagerSegmentType) {
    /// The extent of the text itself.
    NSTextLayoutManagerSegmentTypeStandard = 0,
    /// The area a selection is drawn over.
    NSTextLayoutManagerSegmentTypeSelection = 1,
    /// The area a highlight is drawn over.
    NSTextLayoutManagerSegmentTypeHighlight = 2,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextLayoutManager.SegmentType);

/// Choices for walking the segments of a range.
typedef NS_OPTIONS(NSUInteger, NSTextLayoutManagerSegmentOptions) {
    /// No choices.
    NSTextLayoutManagerSegmentOptionsNone = 0,
    /// The block may be given nil for a segment's range.
    NSTextLayoutManagerSegmentOptionsRangeNotRequired = (1 << 0),
    /// Lines in the middle of the range are left out.
    NSTextLayoutManagerSegmentOptionsMiddleFragmentsExcluded = (1 << 1),
    /// The first segment reaches out to the edge of the container.
    NSTextLayoutManagerSegmentOptionsHeadSegmentExtended = (1 << 2),
    /// The last segment reaches out to the edge of the container.
    NSTextLayoutManagerSegmentOptionsTailSegmentExtended = (1 << 3),
    /// At a line break, the segment of the line before it is used.
    NSTextLayoutManagerSegmentOptionsUpstreamAffinity = (1 << 4),
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextLayoutManager.SegmentOptions);

/// Lays out a content manager's document in a text container. The layout
/// is made by a layout manager kept inside it, so text views show it the
/// way they show other text.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextLayoutManager : NSObject <NSSecureCoding, NSTextSelectionDataSource>
/// Makes a layout manager with no container and no content.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a layout manager; it has no container and no content.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The delegate, not retained.
@property (nullable, weak) id <NSTextLayoutManagerDelegate> delegate;
/// Whether the leading of fonts counts in line heights; yes to begin with.
@property BOOL usesFontLeading;
/// Whether layout is cut short for text that would take too long; no to begin with.
@property BOOL limitsLayoutForSuspiciousContents;
/// Whether words are hyphenated at line ends; no to begin with.
@property BOOL usesHyphenation;
/// Whether natural alignment follows the paragraph's writing direction; yes to begin with.
@property BOOL resolvesNaturalAlignmentWithBaseWritingDirection API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Moves every layout manager of the current content manager to the other one.
- (void)replaceTextContentManager:(NSTextContentManager *)textContentManager NS_SWIFT_NAME(replace(_:));
/// The container the text is laid out in.
@property (nullable, strong, readwrite) NSTextContainer *textContainer;
/// The rectangle the laid-out fragments take in the container; zero before layout.
@property (readonly) CGRect usageBoundsForTextContainer;
/// The controller of the visible part of the layout, made when first asked for.
@property (readonly, strong) NSTextViewportLayoutController *textViewportLayoutController;
/// The queue layout would run on; kept.
@property (nullable, strong) NSOperationQueue *layoutQueue;
/// Lays out the range: the text view showing the container is redrawn.
- (void)ensureLayoutForRange:(NSTextRange *)range;
/// Lays out the fragments down to the bottom of the rectangle.
- (void)ensureLayoutForBounds:(CGRect)bounds NS_SWIFT_NAME(ensureLayout(for:));
/// Drops the layout of the range.
- (void)invalidateLayoutForRange:(NSTextRange *)range;
/// The fragment whose frame spans the height of the point, or nil.
- (nullable NSTextLayoutFragment *)textLayoutFragmentForPosition:(CGPoint)position NS_SWIFT_NAME(textLayoutFragment(for:));
/// The fragment whose element holds the location, or nil.
- (nullable NSTextLayoutFragment *)textLayoutFragmentForLocation:(id <NSTextLocation>)location;
/// Hands the fragments from the location to the block, forward or in reverse, until it returns no; returns where it stopped.
- (nullable id <NSTextLocation>)enumerateTextLayoutFragmentsFromLocation:(nullable id <NSTextLocation>)location options:(NSTextLayoutFragmentEnumerationOptions)options usingBlock:(BOOL (NS_NOESCAPE ^)(NSTextLayoutFragment *layoutFragment))block;
/// The selections; none to begin with.
@property (strong) NSArray<NSTextSelection *> *textSelections;
/// The navigation over this layout manager, made the first time it is asked for.
@property (strong) NSTextSelectionNavigation *textSelectionNavigation;
/// Hands the runs of rendering attributes from the location to the block, until it returns no.
- (void)enumerateRenderingAttributesFromLocation:(id <NSTextLocation> )location reverse:(BOOL)reverse usingBlock:(BOOL (NS_NOESCAPE ^)(NSTextLayoutManager *textLayoutManager, NSDictionary<NSAttributedStringKey, id> *attributes, NSTextRange *textRange))block;
/// Gives the range only these rendering attributes.
- (void)setRenderingAttributes:(NSDictionary<NSAttributedStringKey, id> *)renderingAttributes forTextRange:(NSTextRange *)textRange;
/// Adds a rendering attribute to the range; a nil value removes it.
- (void)addRenderingAttribute:(NSAttributedStringKey)renderingAttribute value:(nullable id)value forTextRange:(NSTextRange *)textRange;
/// Removes a rendering attribute from the range.
- (void)removeRenderingAttribute:(NSAttributedStringKey)renderingAttribute forTextRange:(NSTextRange *)textRange;
/// Drops the rendering attributes of the range and asks the validator for the fragments there.
- (void)invalidateRenderingAttributesForTextRange:(NSTextRange *)textRange;
@property (nullable, copy) void (^renderingAttributesValidator)(NSTextLayoutManager *textLayoutManager, NSTextLayoutFragment *textLayoutFragment);
/// The attributes links are drawn with: the link color, underlined.
@property (class, readonly) NSDictionary<NSAttributedStringKey, id> *linkRenderingAttributes;
/// The attributes the link at the location is drawn with: the delegate's, or the class's.
- (NSDictionary<NSAttributedStringKey, id> *)renderingAttributesForLink:(id)link atLocation:(id <NSTextLocation>)location;
/// Hands the block the rectangle of the range on each line, with the baseline's distance from the rectangle's top.
- (void)enumerateTextSegmentsInRange:(NSTextRange *)textRange type:(NSTextLayoutManagerSegmentType)type options:(NSTextLayoutManagerSegmentOptions)options usingBlock:(BOOL (NS_NOESCAPE ^)(NSTextRange * _Nullable textSegmentRange, CGRect textSegmentFrame, CGFloat baselinePosition, NSTextContainer *textContainer))block;
/// Replaces the range with the text of the elements.
- (void)replaceContentsInRange:(NSTextRange *)range withTextElements:(NSArray<NSTextElement *> *)textElements;
/// Replaces the range with the attributed string.
- (void)replaceContentsInRange:(NSTextRange *)range withAttributedString:(NSAttributedString *)attributedString;
@end

/// What a TextKit 2 layout manager's delegate can decide.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextLayoutManagerDelegate <NSObject>
@optional
/// Gives the layout fragment for an element in place of the one the layout manager makes.
- (NSTextLayoutFragment *)textLayoutManager:(NSTextLayoutManager *)textLayoutManager textLayoutFragmentForLocation:(id <NSTextLocation>)location inTextElement:(NSTextElement *)textElement;
/// Whether a line may break before the location.
- (BOOL)textLayoutManager:(NSTextLayoutManager *)textLayoutManager shouldBreakLineBeforeLocation:(id <NSTextLocation>)location hyphenating:(BOOL)hyphenating;
/// The attributes a link is drawn with.
- (nullable NSDictionary<NSAttributedStringKey, id> *)textLayoutManager:(NSTextLayoutManager *)textLayoutManager renderingAttributesForLink:(id)link atLocation:(id <NSTextLocation>)location defaultAttributes:(NSDictionary<NSAttributedStringKey, id> *)renderingAttributes;
/// Keeps the view provider of an attachment for later.
- (void)textLayoutManager:(NSTextLayoutManager *)textLayoutManager cacheTextAttachmentViewProvider:(NSTextAttachmentViewProvider *)viewProvider forTextAttachment:(NSTextAttachment *)textAttachment API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// A view provider kept earlier for an attachment, or nil.
- (nullable NSTextAttachmentViewProvider *)textLayoutManager:(NSTextLayoutManager *)textLayoutManager retrieveCachedTextAttachmentViewProviderForTextAttachment:(NSTextAttachment *)attachment API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

@interface NSTextLayoutManager (UnretainedReferences)
/// The content manager laid out, not retained.
@property (nullable, weak, readonly) NSTextContentManager *textContentManager API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

NS_ASSUME_NONNULL_END
