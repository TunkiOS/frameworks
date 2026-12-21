#import <AppKit/NSToolbarItem.h>

@class NSSearchField;

NS_ASSUME_NONNULL_BEGIN

/// A toolbar item holding a search field.
@interface NSSearchToolbarItem : NSToolbarItem
/// The search field, made the first time it is asked for.
@property (strong) NSSearchField *searchField;
/// Whether cancelling the search also ends the field's editing.
@property BOOL resignsFirstResponderWithCancel;
/// The width the search field would like.
@property CGFloat preferredWidthForSearchField;
/// Puts the search field in charge of typing.
- (void)beginSearchInteraction;
/// Ends a search interaction.
- (void)endSearchInteraction;
@end

NS_ASSUME_NONNULL_END
