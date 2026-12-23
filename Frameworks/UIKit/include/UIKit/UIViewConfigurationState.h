#import <Foundation/Foundation.h>
#import <UIKit/UIContentConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UITraitCollection;

/// Where a cell is in a drag.
typedef NS_ENUM(NSInteger, UICellConfigurationDragState) {
    /// Not dragged.
    UICellConfigurationDragStateNone,
    /// Lifting at the start of a drag.
    UICellConfigurationDragStateLifting,
    /// Dragged.
    UICellConfigurationDragStateDragging
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

/// Where a cell is in a drop.
typedef NS_ENUM(NSInteger, UICellConfigurationDropState) {
    /// No drop is going on.
    UICellConfigurationDropStateNone,
    /// A drop is going on elsewhere.
    UICellConfigurationDropStateNotTargeted,
    /// A drop is over the cell.
    UICellConfigurationDropStateTargeted
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

/// The state of a view: its traits and whether it is disabled, highlighted, selected, focused or pinned.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIViewConfigurationState : NSObject <UIConfigurationState>
/// Makes a state with a trait collection and every flag off.
- (instancetype)initWithTraitCollection:(UITraitCollection *)traitCollection NS_DESIGNATED_INITIALIZER;
/// Reads a state from a keyed archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The view's traits.
@property (nonatomic, strong) UITraitCollection *traitCollection;
/// Whether the view is disabled.
@property (nonatomic, getter=isDisabled) BOOL disabled;
/// Whether the view is highlighted.
@property (nonatomic, getter=isHighlighted) BOOL highlighted;
/// Whether the view is selected.
@property (nonatomic, getter=isSelected) BOOL selected;
/// Whether the view is focused.
@property (nonatomic, getter=isFocused) BOOL focused;
/// Whether the view is pinned, as a floating header is.
@property (nonatomic, getter=isPinned) BOOL pinned API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@end

/// The state of a cell: a view's state plus editing, expansion, swiping, reordering and drag and drop.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellConfigurationState : UIViewConfigurationState
/// Whether the cell is editing.
@property (nonatomic, getter=isEditing) BOOL editing;
/// Whether the cell is expanded.
@property (nonatomic, getter=isExpanded) BOOL expanded;
/// Whether the cell is swiped open.
@property (nonatomic, getter=isSwiped) BOOL swiped;
/// Whether the cell is being reordered.
@property (nonatomic, getter=isReordering) BOOL reordering;
/// Where the cell is in a drag.
@property (nonatomic) UICellConfigurationDragState cellDragState API_UNAVAILABLE(tvos, watchos);
/// Where the cell is in a drop.
@property (nonatomic) UICellConfigurationDropState cellDropState API_UNAVAILABLE(tvos, watchos);
@end

NS_ASSUME_NONNULL_END
