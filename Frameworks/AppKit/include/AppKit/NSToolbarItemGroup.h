#import <AppKit/NSToolbarItem.h>

NS_ASSUME_NONNULL_BEGIN

/// How many of a group's items may be selected.
typedef NS_ENUM(NSInteger, NSToolbarItemGroupSelectionMode) {
    /// One at a time.
    NSToolbarItemGroupSelectionModeSelectOne = 0,
    /// Any number.
    NSToolbarItemGroupSelectionModeSelectAny = 1,
    /// None stay selected.
    NSToolbarItemGroupSelectionModeMomentary = 2
} NS_SWIFT_NAME(NSToolbarItemGroup.SelectionMode);

/// How a group is shown.
typedef NS_ENUM(NSInteger, NSToolbarItemGroupControlRepresentation) {
    /// As there is room.
    NSToolbarItemGroupControlRepresentationAutomatic,
    /// Each item apart.
    NSToolbarItemGroupControlRepresentationExpanded,
    /// One control for all.
    NSToolbarItemGroupControlRepresentationCollapsed
} NS_SWIFT_NAME(NSToolbarItemGroup.ControlRepresentation);

/// What a group is for.
typedef NS_ENUM(NSInteger, NSToolbarItemGroupRole) {
    /// Decided from the items.
    NSToolbarItemGroupRoleAutomatic = 0,
    /// Switching between tabs.
    NSToolbarItemGroupRoleTabs = 1,
    /// Picking a value.
    NSToolbarItemGroupRoleValueSelection = 2,
} NS_SWIFT_NAME(NSToolbarItemGroup.Role) API_AVAILABLE(macos(27.0));

/// A toolbar item made of others, shown side by side or as one control,
/// that may keep a selection.
@interface NSToolbarItemGroup : NSToolbarItem

/// The items of the group.
@property (copy) NSArray<__kindof NSToolbarItem *> *subitems;
/// Whether the group shows its items or one control.
@property NSToolbarItemGroupControlRepresentation controlRepresentation;
/// Whether one, any or none of the items stays selected.
@property NSToolbarItemGroupSelectionMode selectionMode;
/// What the group is for.
@property NSToolbarItemGroupRole role API_AVAILABLE(macos(27.0));
/// The index of the selected item, the last one selected when several are; -1 for none.
@property NSInteger selectedIndex;
/// Selects or deselects the item at an index.
- (void)setSelected:(BOOL)selected atIndex:(NSInteger)index;
/// Whether the item at an index is selected.
- (BOOL)isSelectedAtIndex:(NSInteger)index;

@end

/// The ways to make a group of buttons.
@interface NSToolbarItemGroup (NSToolbarItemGroupFactories)
/// A group of buttons with titles.
+ (instancetype)groupWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier titles:(NSArray<NSString *> *)titles selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action;
/// A group of buttons with images.
+ (instancetype)groupWithItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier images:(NSArray<NSImage *> *)images selectionMode:(NSToolbarItemGroupSelectionMode)selectionMode labels:(nullable NSArray<NSString *> *)labels target:(nullable id)target action:(nullable SEL)action;
@end

NS_ASSUME_NONNULL_END
