#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSTextSelection;

NS_ASSUME_NONNULL_BEGIN

// Mac Catalyst has these from UIKit's headers, as with the SDK: they are declared here for macOS only.
#if !TARGET_OS_IPHONE

/// Works out where selections go when they move, grow or are made by a
/// click, from the text and layout of its data source.
API_UNAVAILABLE(macCatalyst) @interface NSTextSelectionNavigation : NSObject
/// Makes a navigation over the data source, which is not retained.
- (nonnull instancetype)initWithDataSource:(nonnull id<NSTextSelectionDataSource>)dataSource NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The data source, not retained.
@property(readonly, weak) id<NSTextSelectionDataSource> _Nullable textSelectionDataSource API_UNAVAILABLE(macCatalyst);
/// Whether a selection may have several ranges; yes to begin with.
@property BOOL allowsNonContiguousRanges API_UNAVAILABLE(macCatalyst);
/// Whether up and down follow the lines of vertical text; no to begin with.
@property BOOL rotatesCoordinateSystemForLayoutOrientation API_UNAVAILABLE(macCatalyst);
/// Forgets what was worked out of the layout.
- (void)flushLayoutCache API_UNAVAILABLE(macCatalyst);
/// The selection moved, or grown when `extending`, by one unit of the destination in the direction.
- (nullable NSTextSelection *)destinationSelectionForTextSelection:(nonnull NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination extending:(BOOL)extending confined:(BOOL)confined API_UNAVAILABLE(macCatalyst);
/// The selections a click at the point makes: an insertion point, or the anchors grown to the point when extending.
- (nonnull NSArray<NSTextSelection *> *)textSelectionsInteractingAtPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)containerLocation anchors:(nonnull NSArray<NSTextSelection *> *)anchors modifiers:(NSTextSelectionNavigationModifier)modifiers selecting:(BOOL)selecting bounds:(CGRect)bounds NS_SWIFT_NAME(textSelections(interactingAt:inContainerAt:anchors:modifiers:selecting:bounds:)) API_UNAVAILABLE(macCatalyst);
/// The selection grown to whole units of the granularity.
- (nonnull NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingTextSelection:(nonnull NSTextSelection *)textSelection NS_SWIFT_NAME(textSelection(for:enclosing:)) API_UNAVAILABLE(macCatalyst);
/// The unit of the granularity at the point, or nil.
- (nullable NSTextSelection *)textSelectionForSelectionGranularity:(NSTextSelectionGranularity)selectionGranularity enclosingPoint:(CGPoint)point inContainerAtLocation:(nonnull id<NSTextLocation>)location NS_SWIFT_NAME(textSelection(for:enclosing:inContainerAt:)) API_UNAVAILABLE(macCatalyst);
/// Where typing would insert: the start of the selection's first range.
- (nullable id<NSTextLocation>)resolvedInsertionLocationForTextSelection:(nonnull NSTextSelection *)textSelection writingDirection:(NSTextSelectionNavigationWritingDirection)writingDirection API_UNAVAILABLE(macCatalyst);
/// What deleting in the direction removes: the selection's ranges, or the unit next to an insertion point.
- (nonnull NSArray<NSTextRange *> *)deletionRangesForTextSelection:(nonnull NSTextSelection *)textSelection direction:(NSTextSelectionNavigationDirection)direction destination:(NSTextSelectionNavigationDestination)destination allowsDecomposition:(BOOL)allowsDecomposition API_UNAVAILABLE(macCatalyst);
@end

#endif

NS_ASSUME_NONNULL_END
