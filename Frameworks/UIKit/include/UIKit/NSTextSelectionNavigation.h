#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class NSTextSelectionNavigation;
@protocol NSTextSelectionDataSource;
@class NSTextRange, NSTextSelection;
@protocol NSTextLocation;

/// Which way a selection moves.
typedef NS_ENUM(NSInteger, NSTextSelectionNavigationDirection) {
    /// Toward the end of the text.
    NSTextSelectionNavigationDirectionForward,
    /// Toward the start of the text.
    NSTextSelectionNavigationDirectionBackward,
    /// To the right.
    NSTextSelectionNavigationDirectionRight,
    /// To the left.
    NSTextSelectionNavigationDirectionLeft,
    /// Up.
    NSTextSelectionNavigationDirectionUp,
    /// Down.
    NSTextSelectionNavigationDirectionDown,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelectionNavigation.Direction);

/// How far a selection moves.
typedef NS_ENUM(NSInteger, NSTextSelectionNavigationDestination) {
    /// By a character.
    NSTextSelectionNavigationDestinationCharacter,
    /// By a word.
    NSTextSelectionNavigationDestinationWord,
    /// By a line.
    NSTextSelectionNavigationDestinationLine,
    /// By a sentence.
    NSTextSelectionNavigationDestinationSentence,
    /// By a paragraph.
    NSTextSelectionNavigationDestinationParagraph,
    /// To the edge of the container.
    NSTextSelectionNavigationDestinationContainer,
    /// To the edge of the document.
    NSTextSelectionNavigationDestinationDocument,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelectionNavigation.Destination);

/// How a move changes the selection.
typedef NS_OPTIONS(NSUInteger, NSTextSelectionNavigationModifier) {
    /// The selection is extended instead of moved.
    NSTextSelectionNavigationModifierExtend = (1 << 0),
    /// Moves follow the screen rather than the order of the text.
    NSTextSelectionNavigationModifierVisual = (1 << 1),
    /// Each range of the selection moves on its own.
    NSTextSelectionNavigationModifierMultiple = (1 << 2),
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelectionNavigation.Modifier);

/// The direction a writing system runs in.
typedef NS_ENUM(NSInteger, NSTextSelectionNavigationWritingDirection) {
    /// From left to right.
    NSTextSelectionNavigationWritingDirectionLeftToRight = 0,
    /// From right to left.
    NSTextSelectionNavigationWritingDirectionRightToLeft = 1,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelectionNavigation.WritingDirection);

/// Which way lines run, for navigation.
typedef NS_ENUM(NSInteger, NSTextSelectionNavigationLayoutOrientation) {
    /// Lines run across.
    NSTextSelectionNavigationLayoutOrientationHorizontal = 0,
    /// Lines run down.
    NSTextSelectionNavigationLayoutOrientationVertical = 1,
} API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(NSTextSelectionNavigation.LayoutOrientation);

/// Works out how selections move and grow over the text of a data source.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface NSTextSelectionNavigation : NSObject
/// Makes a navigation over the data source.
- (instancetype)initWithDataSource:(id <NSTextSelectionDataSource>)dataSource NS_DESIGNATED_INITIALIZER;
/// The data source, not retained.
@property (readonly, weak) id <NSTextSelectionDataSource> textSelectionDataSource;
/// Whether a selection may hold ranges that are apart.
@property BOOL allowsNonContiguousRanges;
/// Whether points are turned with the lines when they run down.
@property BOOL rotatesCoordinateSystemForLayoutOrientation;
/// Drops what the navigation kept about the lines.
- (void)flushLayoutCache;
/// The selection after moving one in a direction, by a destination, or nil when it cannot move.
- (nullable NSTextSelection *)destinationSelectionForTextSelection:(NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination extending:(BOOL)extending confined:(BOOL)confined;
/// The selections made by a click or drag at a point.
- (NSArray<NSTextSelection *> *)textSelectionsInteractingAtPoint:(CGPoint)point inContainerAtLocation:(id <NSTextLocation>)containerLocation anchors:(NSArray <NSTextSelection *> *)anchors modifiers:(NSTextSelectionNavigationModifier)modifiers selecting:(BOOL)selecting bounds:(CGRect)bounds NS_SWIFT_NAME(textSelections(interactingAt:inContainerAt:anchors:modifiers:selecting:bounds:));
/// The selection grown to whole units of a granularity.
- (NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingTextSelection:(NSTextSelection *)textSelection NS_SWIFT_NAME(textSelection(for:enclosing:));
/// The selection of the unit of a granularity at a point, or nil.
- (nullable NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingPoint:(CGPoint)point inContainerAtLocation:(id <NSTextLocation>)location NS_SWIFT_NAME(textSelection(for:enclosing:inContainerAt:));
/// Where typed text goes for a selection, or nil.
- (nullable id <NSTextLocation>)resolvedInsertionLocationForTextSelection:(NSTextSelection *)textSelection writingDirection:(NSTextSelectionNavigationWritingDirection)writingDirection;
/// The ranges removed by deleting from a selection in a direction.
- (NSArray<NSTextRange *> *)deletionRangesForTextSelection:(NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination allowsDecomposition:(BOOL)allowsDecomposition;
@end

/// What a selection navigation needs from the text it moves over.
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol NSTextSelectionDataSource <NSObject>
@required
/// The range of the whole document.
@property (strong, readonly) NSTextRange *documentRange;
/// Calls the block for each substring of a kind from the location on.
- (void)enumerateSubstringsFromLocation:(id <NSTextLocation>)location options:(NSStringEnumerationOptions)options usingBlock:(void (NS_NOESCAPE ^)(NSString * _Nullable substring, NSTextRange *substringRange, NSTextRange * _Nullable enclosingRange, BOOL *stop))block;
/// The range of the unit of a granularity around a location, or nil.
- (nullable NSTextRange *)textRangeForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingLocation:(id <NSTextLocation>)location NS_SWIFT_NAME(textRange(for:enclosing:));
/// The location the offset away from another, or nil when it is outside the document.
- (nullable id <NSTextLocation>)locationFromLocation:(id <NSTextLocation>)location withOffset:(NSInteger)offset NS_SWIFT_NAME(location(_:offsetBy:));
/// The number of characters from one location to another.
- (NSInteger)offsetFromLocation:(id <NSTextLocation>)from toLocation:(id <NSTextLocation>)to;
/// The writing direction of the paragraph at a location.
- (NSTextSelectionNavigationWritingDirection)baseWritingDirectionAtLocation:(id <NSTextLocation>)location;
/// Calls the block for each caret position on the line holding a location.
- (void)enumerateCaretOffsetsInLineFragmentAtLocation:(id<NSTextLocation>)location usingBlock:(void (NS_NOESCAPE ^)(CGFloat caretOffset, id <NSTextLocation> location, BOOL leadingEdge, BOOL * stop))block;
/// The range of the line at a point in a container, or nil.
- (nullable NSTextRange *)lineFragmentRangeForPoint:(CGPoint)point inContainerAtLocation:(id <NSTextLocation>)location;
@optional
/// Calls the block for the start of each container from the location on.
- (void)enumerateContainerBoundariesFromLocation:(id <NSTextLocation>)location reverse:(BOOL)reverse usingBlock:(void (NS_NOESCAPE ^)(id <NSTextLocation> boundaryLocation, BOOL *stop))block;
/// Which way lines run at a location.
- (NSTextSelectionNavigationLayoutOrientation)textLayoutOrientationAtLocation:(id <NSTextLocation>)location;
/// Turns a point into the coordinates of the container at a location.
- (CGPoint)convertInteractionPoint:(CGPoint)point toContainerAtLocation:(id<NSTextLocation>)containerLocation API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
