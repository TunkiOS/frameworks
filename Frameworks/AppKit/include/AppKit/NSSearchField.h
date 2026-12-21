#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSTextField.h>
#import <AppKit/NSTextFieldCell.h>

@class NSButtonCell;
@class NSMenu;

NS_ASSUME_NONNULL_BEGIN

/// A text field for a search: a magnifying glass on the left, a button that
/// clears the text on the right, and a list of recent searches. Its cell is a
/// search field cell, which keeps the settings the field passes on.
NS_SWIFT_UI_ACTOR
@interface NSSearchField : NSTextField
/// The part of the bounds the text is shown in, between the two buttons.
@property (readonly) NSRect searchTextBounds;
/// The part of the bounds the magnifying glass takes.
@property (readonly) NSRect searchButtonBounds;
/// The part of the bounds the clear button takes.
@property (readonly) NSRect cancelButtonBounds;
/// The recent searches, newest first; kept by the cell.
@property (copy) NSArray<NSString *> *recentSearches;
/// The name the recent searches would be saved under; kept by the cell.
@property (nullable, copy) NSSearchFieldRecentsAutosaveName recentsAutosaveName;
/// The menu the search menu is made from; kept by the cell.
@property (nullable, strong) NSMenu *searchMenuTemplate;
/// Whether the action is sent only when the user presses Return; kept by the cell.
@property BOOL sendsWholeSearchString;
/// How many recent searches are kept; kept by the cell.
@property NSInteger maximumRecents;
/// Whether the action is sent at once on each change; kept by the cell.
@property BOOL sendsSearchStringImmediately;
@end

/// The cell of a search field: the rectangles of its parts and the search settings.
NS_SWIFT_UI_ACTOR
@interface NSSearchFieldCell : NSTextFieldCell
/// Makes a rounded search cell, as a text field cell begins.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a rounded search cell holding the string.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a search cell from an archive, with whether it sends the whole search string.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The cell of the magnifying glass button, a plain button cell made when first asked for.
@property (nullable, strong) NSButtonCell *searchButtonCell;
/// The cell of the clear button, a plain button cell made when first asked for.
@property (nullable, strong) NSButtonCell *cancelButtonCell;
/// The text's rectangle: inside the bounds, leaving room for both buttons.
- (NSRect)searchTextRectForBounds:(NSRect)rect;
/// The magnifying glass's rectangle: 16 points wide, 4 in from the left.
- (NSRect)searchButtonRectForBounds:(NSRect)rect;
/// The clear button's rectangle: 16 points wide, 4 in from the right.
- (NSRect)cancelButtonRectForBounds:(NSRect)rect;
/// The menu the search menu is made from.
@property (nullable, strong) NSMenu *searchMenuTemplate;
/// Whether the action is sent only when the user presses Return.
@property BOOL sendsWholeSearchString;
/// How many recent searches are kept; -1, no limit, until set.
@property NSInteger maximumRecents;
/// The recent searches, newest first; setting nil empties them.
@property (null_resettable, copy) NSArray<NSString *> *recentSearches;
/// The name the recent searches would be saved under.
@property (nullable, copy) NSSearchFieldRecentsAutosaveName recentsAutosaveName;
/// Whether the action is sent at once on each change.
@property BOOL sendsSearchStringImmediately;
@end

NS_ASSUME_NONNULL_END
