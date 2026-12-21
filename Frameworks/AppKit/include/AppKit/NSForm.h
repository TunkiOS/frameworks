#import <Foundation/Foundation.h>
#import <AppKit/NSMatrix.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSFont;
@class NSFormCell;

NS_ASSUME_NONNULL_BEGIN

/// A matrix of form cells in one column: each entry is a title and a field.
/// Its settings apply to every entry.
NS_SWIFT_UI_ACTOR
@interface NSForm : NSMatrix

/// The index of the entry being edited, or -1.
- (NSInteger)indexOfSelectedItem;
/// Resizes the form; its entries take the new width.
- (void)setFrameSize:(NSSize)newSize;
/// Sets the width of the entries.
- (void)setEntryWidth:(CGFloat)width;
/// Sets the space between entries.
- (void)setInterlineSpacing:(CGFloat)spacing;
/// Sets whether every entry's field has a plain border.
- (void)setBordered:(BOOL)flag;
/// Sets whether every entry's field has a bezel.
- (void)setBezeled:(BOOL)flag;
/// Sets the alignment of every entry's title.
- (void)setTitleAlignment:(NSTextAlignment)mode;
/// Sets the alignment of every entry's text.
- (void)setTextAlignment:(NSTextAlignment)mode;
/// Sets the font of every entry's title.
- (void)setTitleFont:(NSFont *)fontObj;
/// Sets the font of every entry's text.
- (void)setTextFont:(NSFont *)fontObj;
/// The entry at the index, or nil.
- (null_unspecified id)cellAtIndex:(NSInteger)index;
/// Marks the entry at the index for drawing.
- (void)drawCellAtIndex:(NSInteger)index;
/// Adds an entry with the title at the end.
- (NSFormCell *)addEntry:(NSString *)title;
/// Inserts an entry with the title at the index.
- (null_unspecified NSFormCell *)insertEntry:(NSString *)title atIndex:(NSInteger)index;
/// Removes the entry at the index.
- (void)removeEntryAtIndex:(NSInteger)index;
/// The index of the first entry with the tag, or -1.
- (NSInteger)indexOfCellWithTag:(NSInteger)tag;
/// Makes the entry at the index the one being edited.
- (void)selectTextAtIndex:(NSInteger)index;
/// Sets the writing direction of every entry's title.
- (void)setTitleBaseWritingDirection:(NSWritingDirection)writingDirection;
/// Sets the writing direction of every entry's text.
- (void)setTextBaseWritingDirection:(NSWritingDirection)writingDirection;
/// Sets the field width every entry would like.
- (void)setPreferredTextFieldWidth:(CGFloat)preferredWidth;
/// The field width the first entry would like, or -1.
- (CGFloat)preferredTextFieldWidth;

@end

NS_ASSUME_NONNULL_END
