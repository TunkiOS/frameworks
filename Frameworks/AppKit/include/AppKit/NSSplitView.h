#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSColor;
@class NSNotification;
@protocol NSSplitViewDelegate;

NS_ASSUME_NONNULL_BEGIN

/// A view that lays its panes side by side (with vertical dividers) or one
/// above another, a divider between each that the user can drag.
NS_SWIFT_UI_ACTOR
@interface NSSplitView : NSView

/// Whether the dividers are vertical, the panes side by side.
@property (getter=isVertical) BOOL vertical;
/// How the dividers look and how thick they are.
@property NSSplitViewDividerStyle dividerStyle;
/// The name the panes' sizes are saved under in the user defaults.
@property (copy, nullable) NSSplitViewAutosaveName autosaveName;
/// The object that limits and lays out the panes.
@property (weak, nullable) id<NSSplitViewDelegate> delegate;
/// Draws a divider in the rectangle.
- (void)drawDividerInRect:(NSRect)rect;
/// The colour of the dividers.
@property (readonly, copy) NSColor *dividerColor API_UNAVAILABLE(macCatalyst);
/// The thickness of each divider.
@property (readonly) CGFloat dividerThickness;
/// Lays the panes out to fill the split view along the split.
- (void)adjustSubviews;
/// Whether a pane is collapsed (hidden).
- (BOOL)isSubviewCollapsed:(NSView *)subview;
/// The lowest place the divider can be dragged to.
- (CGFloat)minPossiblePositionOfDividerAtIndex:(NSInteger)dividerIndex;
/// The highest place the divider can be dragged to.
- (CGFloat)maxPossiblePositionOfDividerAtIndex:(NSInteger)dividerIndex;
/// Moves a divider, resizing the panes on either side of it.
- (void)setPosition:(CGFloat)position ofDividerAtIndex:(NSInteger)dividerIndex;
/// How strongly a pane keeps its size as the split view resizes.
- (NSLayoutPriority)holdingPriorityForSubviewAtIndex:(NSInteger)subviewIndex;
/// Sets how strongly a pane keeps its size.
- (void)setHoldingPriority:(NSLayoutPriority)priority forSubviewAtIndex:(NSInteger)subviewIndex;

@end

@interface NSSplitView (NSSplitViewArrangedSubviews)
/// Whether every subview is a pane.
@property BOOL arrangesAllSubviews;
/// The panes, in order.
@property (readonly, copy) NSArray<__kindof NSView *> *arrangedSubviews;
/// Adds a pane at the end, as a subview if it is not one.
- (void)addArrangedSubview:(NSView *)view;
/// Inserts a pane at the index.
- (void)insertArrangedSubview:(NSView *)view atIndex:(NSInteger)index;
/// Removes a pane; with every subview a pane, the subview goes too.
- (void)removeArrangedSubview:(NSView *)view;
@end

@interface NSSplitView (NSDeprecated)
/// Sets the pane splitter divider style, or the thick one.
- (void)setIsPaneSplitter:(BOOL)flag;
/// Whether the dividers are the pane splitter style.
- (BOOL)isPaneSplitter;
@end

/// What a split view asks of the object that limits and lays out its panes.
@protocol NSSplitViewDelegate <NSObject>
@optional
/// Whether the pane can be collapsed.
- (BOOL)splitView:(NSSplitView *)splitView canCollapseSubview:(NSView *)subview;
/// Whether a double click on the divider collapses the pane.
- (BOOL)splitView:(NSSplitView *)splitView shouldCollapseSubview:(NSView *)subview forDoubleClickOnDividerAtIndex:(NSInteger)dividerIndex;
/// The lowest place for the divider, given the lowest possible.
- (CGFloat)splitView:(NSSplitView *)splitView constrainMinCoordinate:(CGFloat)proposedMinimumPosition ofSubviewAt:(NSInteger)dividerIndex;
/// The highest place for the divider, given the highest possible.
- (CGFloat)splitView:(NSSplitView *)splitView constrainMaxCoordinate:(CGFloat)proposedMaximumPosition ofSubviewAt:(NSInteger)dividerIndex;
/// Where the divider goes, given where it was moved to.
- (CGFloat)splitView:(NSSplitView *)splitView constrainSplitPosition:(CGFloat)proposedPosition ofSubviewAt:(NSInteger)dividerIndex;
/// Lays the panes out after the split view changed size.
- (void)splitView:(NSSplitView *)splitView resizeSubviewsWithOldSize:(NSSize)oldSize;
/// Whether the pane changes size as the split view does.
- (BOOL)splitView:(NSSplitView *)splitView shouldAdjustSizeOfSubview:(NSView *)view;
/// Whether the divider is drawn when a pane beside it is collapsed.
- (BOOL)splitView:(NSSplitView *)splitView shouldHideDividerAtIndex:(NSInteger)dividerIndex;
/// The rectangle where the divider can be grabbed.
- (NSRect)splitView:(NSSplitView *)splitView effectiveRect:(NSRect)proposedEffectiveRect forDrawnRect:(NSRect)drawnRect ofDividerAtIndex:(NSInteger)dividerIndex;
/// A further rectangle where the divider can be grabbed.
- (NSRect)splitView:(NSSplitView *)splitView additionalEffectiveRectOfDividerAtIndex:(NSInteger)dividerIndex;
/// Called before the panes are laid out.
- (void)splitViewWillResizeSubviews:(NSNotification *)notification;
/// Called after the panes are laid out.
- (void)splitViewDidResizeSubviews:(NSNotification *)notification;
@end

NS_ASSUME_NONNULL_END
