#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSView.h>

@class NSColor;
@class NSFont;
@class NSImage;
@class NSViewController;
@class NSTabView;
@protocol NSTabViewDelegate;

NS_ASSUME_NONNULL_BEGIN

/// One page of a tab view: a label for its tab and the view shown when it is selected.
NS_SWIFT_UI_ACTOR
@interface NSTabViewItem : NSObject <NSCoding>

/// Reads a page from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Makes an item with the identifier and an empty label.
- (instancetype)initWithIdentifier:(nullable id)identifier;
/// An object that names the item.
@property (strong, nullable) id identifier;
/// The colour of the item's tab.
@property (copy) NSColor *color API_UNAVAILABLE(macCatalyst);
/// The text on the item's tab.
@property (copy) NSString *label;
/// An image for the item's tab.
@property (strong, nullable) NSImage *image;
/// The view shown when the item is selected.
@property (strong, nullable) NSView *view;
/// The controller whose view the item shows.
@property (strong, nullable) NSViewController *viewController;
/// Whether the item is the selected one.
@property (readonly) NSTabState tabState;
/// The tab view the item is in.
@property (readonly, nullable) NSTabView *tabView;
/// The view to make first responder when the item is selected.
@property (weak, nullable) NSView *initialFirstResponder;
/// The help text for the item's tab.
@property (copy, nullable) NSString *toolTip;
/// Draws the label in the rectangle.
- (void)drawLabel:(BOOL)shouldTruncateLabel inRect:(NSRect)labelRect;
/// The size of the label in the tab view's font.
- (NSSize)sizeOfLabel:(BOOL)computeMin NS_SWIFT_NAME(sizeOfLabel(_:));

@end

@interface NSTabViewItem (NSTabViewItemFactory)
/// Makes an item that shows the view controller's view, labelled with its title.
+ (instancetype)tabViewItemWithViewController:(NSViewController *)viewController;
@end

/// A view that shows one of its items' views at a time, chosen by a row of tabs.
NS_SWIFT_UI_ACTOR
@interface NSTabView : NSView

/// Shows an item; it must be in the tab view.
- (void)selectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Shows the item at the index.
- (void)selectTabViewItemAtIndex:(NSInteger)index NS_SWIFT_NAME(selectTabViewItem(at:));
/// Shows the item with the identifier.
- (void)selectTabViewItemWithIdentifier:(id)identifier NS_SWIFT_NAME(selectTabViewItem(withIdentifier:));
/// Shows the item at the sender's selected index.
- (void)takeSelectedTabViewItemFromSender:(nullable id)sender;
/// Shows the first item.
- (void)selectFirstTabViewItem:(nullable id)sender;
/// Shows the last item.
- (void)selectLastTabViewItem:(nullable id)sender;
/// Shows the item after the selected one, if there is one.
- (void)selectNextTabViewItem:(nullable id)sender;
/// Shows the item before the selected one, if there is one.
- (void)selectPreviousTabViewItem:(nullable id)sender;
/// The item shown.
@property (readonly, strong, nullable) NSTabViewItem *selectedTabViewItem;
/// The font of the tabs' labels.
@property (strong) NSFont *font;
/// Where the tabs are and what border there is.
@property NSTabViewType tabViewType;
/// The side the tabs are on, or none.
@property NSTabPosition tabPosition;
/// The border around the content.
@property NSTabViewBorderType tabViewBorderType;
/// The items, in tab order.
@property (copy) NSArray<__kindof NSTabViewItem *> *tabViewItems;
/// Whether labels too long for their tabs are cut short.
@property BOOL allowsTruncatedLabels;
/// The smallest size that shows the border and tabs.
@property (readonly) NSSize minimumSize;
/// Whether the content area is filled.
@property BOOL drawsBackground;
/// The size of the tabs.
@property NSControlSize controlSize;
/// Adds an item at the end, selecting it if there was none.
- (void)addTabViewItem:(NSTabViewItem *)tabViewItem NS_SWIFT_NAME(addTabViewItem(_:));
/// Inserts an item at the index.
- (void)insertTabViewItem:(NSTabViewItem *)tabViewItem atIndex:(NSInteger)index;
/// Removes an item, selecting another if it was the one shown.
- (void)removeTabViewItem:(NSTabViewItem *)tabViewItem;
/// The object told about and asked to allow selection changes.
@property (weak, nullable) id<NSTabViewDelegate> delegate;
/// The item whose tab is under the point.
- (nullable NSTabViewItem *)tabViewItemAtPoint:(NSPoint)point;
/// Where the selected item's view goes.
@property (readonly) NSRect contentRect;
/// How many items there are.
@property (readonly) NSInteger numberOfTabViewItems;
/// The item's index, or NSNotFound.
- (NSInteger)indexOfTabViewItem:(NSTabViewItem *)tabViewItem NS_SWIFT_NAME(indexOfTabViewItem(_:));
/// The item at the index.
- (NSTabViewItem *)tabViewItemAtIndex:(NSInteger)index;
/// The index of the item with the identifier, or NSNotFound.
- (NSInteger)indexOfTabViewItemWithIdentifier:(id)identifier;
/// The tint of the tabs; ignored.
@property NSControlTint controlTint;

@end

/// What a tab view asks and tells about its selection and items.
@protocol NSTabViewDelegate <NSObject>
@optional
/// Whether the item may be selected.
- (BOOL)tabView:(NSTabView *)tabView shouldSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Called before the item is shown.
- (void)tabView:(NSTabView *)tabView willSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Called after the item is shown.
- (void)tabView:(NSTabView *)tabView didSelectTabViewItem:(nullable NSTabViewItem *)tabViewItem;
/// Called after items were added or removed.
- (void)tabViewDidChangeNumberOfTabViewItems:(NSTabView *)tabView NS_SWIFT_NAME(tabViewDidChangeNumberOfTabViewItems(_:));
@end

NS_ASSUME_NONNULL_END
