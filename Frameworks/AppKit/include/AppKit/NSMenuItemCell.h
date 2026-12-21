#import <Foundation/Foundation.h>
#import <AppKit/NSButtonCell.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSMenuItem;

NS_ASSUME_NONNULL_BEGIN

/// A button cell that shows a menu item: its title and image come from the
/// item. It is the base of the pop-up button's cell.
NS_SWIFT_UI_ACTOR
@interface NSMenuItemCell : NSButtonCell

/// Makes a cell with no item.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a cell with no item, titled with the text.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;

/// The item the cell shows, or nil.
@property (strong, nullable) NSMenuItem *menuItem;
/// Whether the cell's sizes must be worked out again before it is drawn.
@property BOOL needsSizing;
/// Works out the sizes, clearing needsSizing.
- (void)calcSize;
/// Whether the cell must be drawn again.
@property BOOL needsDisplay;

@end

NS_ASSUME_NONNULL_END
