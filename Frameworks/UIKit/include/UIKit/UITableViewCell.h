#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIGestureRecognizer.h>

@class UITableViewCell, UICellConfigurationState;

NS_ASSUME_NONNULL_BEGIN

/// A block that configures a table cell for a state.
typedef void (^UITableViewCellConfigurationUpdateHandler)(__kindof UITableViewCell *cell, UICellConfigurationState *state) API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

@class UITableView;

/// The standard arrangements of a cell's text and image.
typedef NS_ENUM(NSInteger, UITableViewCellStyle) {
    /// A text line, with an optional image before it.
    UITableViewCellStyleDefault,
    /// Text at the leading edge and a value at the trailing edge.
    UITableViewCellStyleValue1,
    /// A short label before a value.
    UITableViewCellStyleValue2,
    /// Text over a smaller second line.
    UITableViewCellStyleSubtitle
} NS_SWIFT_NAME(UITableViewCell.CellStyle) API_UNAVAILABLE(watchos);

/// Whether lines separate a table's rows.
typedef NS_ENUM(NSInteger, UITableViewCellSeparatorStyle) {
    /// No lines.
    UITableViewCellSeparatorStyleNone,
    /// A thin line.
    UITableViewCellSeparatorStyleSingleLine,
    /// A thin line, in the old etched look.
    UITableViewCellSeparatorStyleSingleLineEtched API_DEPRECATED("Use UITableViewCellSeparatorStyleSingleLine for a single line separator.", ios(2.0, 11.0)) API_UNAVAILABLE(visionos, watchos)
} NS_SWIFT_NAME(UITableViewCell.SeparatorStyle) API_UNAVAILABLE(tvos, watchos);

/// How a selected cell looks.
typedef NS_ENUM(NSInteger, UITableViewCellSelectionStyle) {
    /// No change.
    UITableViewCellSelectionStyleNone,
    /// The standard highlight (once blue).
    UITableViewCellSelectionStyleBlue,
    /// The standard highlight (once gray).
    UITableViewCellSelectionStyleGray,
    /// The standard highlight.
    UITableViewCellSelectionStyleDefault API_AVAILABLE(ios(7.0))
} NS_SWIFT_NAME(UITableViewCell.SelectionStyle) API_UNAVAILABLE(watchos);

/// How a focused cell looks.
typedef NS_ENUM(NSInteger, UITableViewCellFocusStyle) {
    /// The standard focus look.
    UITableViewCellFocusStyleDefault,
    /// The cell draws its own.
    UITableViewCellFocusStyleCustom
} NS_SWIFT_NAME(UITableViewCell.FocusStyle) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos);

/// The control a row shows while its table is editing.
typedef NS_ENUM(NSInteger, UITableViewCellEditingStyle) {
    /// None.
    UITableViewCellEditingStyleNone,
    /// A delete control.
    UITableViewCellEditingStyleDelete,
    /// An insert control.
    UITableViewCellEditingStyleInsert
} NS_SWIFT_NAME(UITableViewCell.EditingStyle) API_UNAVAILABLE(watchos);

/// The standard accessory at a cell's trailing edge.
typedef NS_ENUM(NSInteger, UITableViewCellAccessoryType) {
    /// None.
    UITableViewCellAccessoryNone,
    /// A chevron.
    UITableViewCellAccessoryDisclosureIndicator,
    /// An info button and a chevron.
    UITableViewCellAccessoryDetailDisclosureButton API_UNAVAILABLE(tvos),
    /// A checkmark.
    UITableViewCellAccessoryCheckmark,
    /// An info button.
    UITableViewCellAccessoryDetailButton API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos)
} NS_SWIFT_NAME(UITableViewCell.AccessoryType) API_UNAVAILABLE(watchos);

/// The editing states a cell moves between.
typedef NS_OPTIONS(NSUInteger, UITableViewCellStateMask) {
    /// Neither control showing.
    UITableViewCellStateDefaultMask = 0,
    /// The editing control showing.
    UITableViewCellStateShowingEditControlMask NS_SWIFT_NAME(showingEditControl) = 1 << 0,
    /// The delete confirmation showing.
    UITableViewCellStateShowingDeleteConfirmationMask NS_SWIFT_NAME(showingDeleteConfirmation) = 1 << 1
} NS_SWIFT_NAME(UITableViewCell.StateMask) API_UNAVAILABLE(watchos);

/// The old name of the edit control mask.
#define UITableViewCellStateEditingMask UITableViewCellStateShowingEditControlMask

/// Where a cell is in a drag.
typedef NS_ENUM(NSInteger, UITableViewCellDragState) {
    /// Not being dragged.
    UITableViewCellDragStateNone,
    /// Lifting at the start of a drag.
    UITableViewCellDragStateLifting,
    /// Being dragged.
    UITableViewCellDragStateDragging
} NS_SWIFT_NAME(UITableViewCell.DragState) API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);

/// A view that shows one row of a table: its content goes in `contentView`, with an accessory at
/// the trailing edge and background views behind.
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewCell : UIView

/// Makes a cell of a style, 320 by 44 points, to be reused under an identifier.
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(nullable NSString *)reuseIdentifier NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(3.0));
/// Reads a cell from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

/// The view the cell's content goes in; it fills the cell, less the accessory.
@property (nonatomic, readonly, strong) UIView *contentView;

/// A view behind the content.
@property (nonatomic, strong, nullable) UIView *backgroundView;
/// A view behind the content while the cell is selected or highlighted.
@property (nonatomic, strong, nullable) UIView *selectedBackgroundView;
/// The selected background while several rows can be selected.
@property (nonatomic, strong, nullable) UIView *multipleSelectionBackgroundView API_AVAILABLE(ios(5.0));

/// The identifier the cell is reused under.
@property (nonatomic, readonly, copy, nullable) NSString *reuseIdentifier;
/// Called before a table hands the cell out again; clears its selection and highlight. Subclasses call super.
- (void)prepareForReuse NS_REQUIRES_SUPER;

/// How the cell looks when selected.
@property (nonatomic) UITableViewCellSelectionStyle selectionStyle;
/// Whether the cell is selected.
@property (nonatomic, getter=isSelected) BOOL selected;
/// Whether the cell is highlighted, as while a finger is on it.
@property (nonatomic, getter=isHighlighted) BOOL highlighted;
/// Selects or deselects the cell.
- (void)setSelected:(BOOL)selected animated:(BOOL)animated;
/// Highlights the cell or takes its highlight away.
- (void)setHighlighted:(BOOL)highlighted animated:(BOOL)animated;

/// The control the cell shows while editing; set by the table.
@property (nonatomic, readonly) UITableViewCellEditingStyle editingStyle;
/// Whether the cell shows a reorder control while editing.
@property (nonatomic) BOOL showsReorderControl;
/// Whether the cell's content moves in while editing.
@property (nonatomic) BOOL shouldIndentWhileEditing;

/// The standard accessory.
@property (nonatomic) UITableViewCellAccessoryType accessoryType;
/// A view shown in place of the standard accessory.
@property (nonatomic, strong, nullable) UIView *accessoryView;
/// The standard accessory while editing.
@property (nonatomic) UITableViewCellAccessoryType editingAccessoryType;
/// A view shown as the accessory while editing.
@property (nonatomic, strong, nullable) UIView *editingAccessoryView;

/// How many steps in the content is indented.
@property (nonatomic) NSInteger indentationLevel;
/// The width of one step of indentation, 10 points by default.
@property (nonatomic) CGFloat indentationWidth;
/// Where the separator line below the cell starts and ends.
@property (nonatomic) UIEdgeInsets separatorInset API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);

/// Whether the cell is in editing mode.
@property (nonatomic, getter=isEditing) BOOL editing;
/// Enters or leaves editing mode.
- (void)setEditing:(BOOL)editing animated:(BOOL)animated;
/// Whether the delete confirmation shows.
@property (nonatomic, readonly) BOOL showingDeleteConfirmation;

/// How the cell looks when focused.
@property (nonatomic) UITableViewCellFocusStyle focusStyle API_AVAILABLE(ios(9.0));

/// Called before the cell moves to an editing state.
- (void)willTransitionToState:(UITableViewCellStateMask)state API_AVAILABLE(ios(3.0));
/// Called after the cell moved to an editing state.
- (void)didTransitionToState:(UITableViewCellStateMask)state API_AVAILABLE(ios(3.0));
/// Called when the cell's place in a drag changes.
- (void)dragStateDidChange:(UITableViewCellDragState)dragState API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Whether the cell takes touches while dragged.
@property (nonatomic) BOOL userInteractionEnabledWhileDragging API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos);

@end

NS_ASSUME_NONNULL_END
