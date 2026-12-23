#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UIColor, UIFont, UIMenu;

/// When an accessory shows: always, or only while the cell is or is not editing.
typedef NS_ENUM(NSInteger, UICellAccessoryDisplayedState) {
    /// Whether or not the cell is editing.
    UICellAccessoryDisplayedAlways,
    /// Only while the cell is editing.
    UICellAccessoryDisplayedWhenEditing,
    /// Only while the cell is not editing.
    UICellAccessoryDisplayedWhenNotEditing
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Something shown at the leading or trailing edge of a list cell. Accessories are values:
/// copies are equal while their properties are.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessory : NSObject <NSCopying, NSSecureCoding>
/// When the accessory shows.
@property (nonatomic) UICellAccessoryDisplayedState displayedState;
/// Whether the accessory is hidden while keeping its space.
@property (nonatomic, getter=isHidden) BOOL hidden;
/// The width kept for the accessory: a width, 0 for its own, or the standard dimension.
@property (nonatomic) CGFloat reservedLayoutWidth;
/// The accessory's tint; nil for the cell's.
@property (nonatomic, strong, nullable) UIColor *tintColor;
/// Reads an accessory from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// An accessory with the class's defaults.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
@end

/// A chevron that shows the cell leads somewhere.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryDisclosureIndicator : UICellAccessory
@end

/// A button that shows details of the cell's item.
API_AVAILABLE(ios(15.4), tvos(15.4)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryDetail : UICellAccessory
/// What a tap on the button runs.
@property (nonatomic, copy, nullable) void (^actionHandler)(void);
@end

/// A checkmark.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryCheckmark : UICellAccessory
@end

/// A button that deletes the cell's item; shown while editing by default.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryDelete : UICellAccessory
/// The button's background; nil for the standard one.
@property (nonatomic, strong, nullable) UIColor *backgroundColor;
/// What a tap on the button runs.
@property (nonatomic, copy, nullable) void (^actionHandler)(void);
@end

/// A button that inserts an item; shown while editing by default.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryInsert : UICellAccessory
/// The button's background; nil for the standard one.
@property (nonatomic, strong, nullable) UIColor *backgroundColor;
/// What a tap on the button runs.
@property (nonatomic, copy, nullable) void (^actionHandler)(void);
@end

/// A handle that moves the cell; shown while editing by default.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryReorder : UICellAccessory
/// Whether a line separates the handle from the cell's content; YES by default.
@property (nonatomic) BOOL showsVerticalSeparator;
@end

/// A circle that shows whether the cell is selected; shown while editing by default.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryMultiselect : UICellAccessory
/// The circle's background; nil for the standard one.
@property (nonatomic, strong, nullable) UIColor *backgroundColor;
@end

/// How an outline disclosure acts.
typedef NS_ENUM(NSInteger, UICellAccessoryOutlineDisclosureStyle) {
    /// As a header when the cell is a section's header, otherwise as a cell.
    UICellAccessoryOutlineDisclosureStyleAutomatic,
    /// A tap anywhere on the cell expands or collapses it.
    UICellAccessoryOutlineDisclosureStyleHeader,
    /// Only a tap on the accessory expands or collapses the cell.
    UICellAccessoryOutlineDisclosureStyleCell
} API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_REFINED_FOR_SWIFT;

/// A chevron that expands or collapses the cell's children.
API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryOutlineDisclosure : UICellAccessory
/// How the disclosure acts.
@property (nonatomic) UICellAccessoryOutlineDisclosureStyle style;
/// What a tap runs in place of expanding or collapsing.
@property (nonatomic, copy, nullable) void (^actionHandler)(void);
@end

/// A pop-up menu of choices.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryPopUpMenu : UICellAccessory
/// An accessory showing a menu.
- (instancetype)initWithMenu:(UIMenu *)menu NS_DESIGNATED_INITIALIZER;
/// The menu.
@property (nonatomic, copy, readonly) UIMenu *menu;
/// What runs when the chosen element changes.
@property (nonatomic, copy, nullable) void (^selectedElementDidChangeHandler)(UIMenu *menu);
/// Reads an accessory from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// A line of text.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryLabel : UICellAccessory
/// An accessory showing text.
- (instancetype)initWithText:(NSString *)text NS_DESIGNATED_INITIALIZER;
/// The text.
@property (nonatomic, copy, readonly) NSString *text;
/// The text's font; the body style by default.
@property (nonatomic, strong) UIFont *font;
/// Whether the font follows the content size category; YES by default.
@property (nonatomic) BOOL adjustsFontForContentSizeCategory;
/// Reads an accessory from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The edge a custom accessory is placed at.
typedef NS_ENUM(NSInteger, UICellAccessoryPlacement) {
    /// The leading edge.
    UICellAccessoryPlacementLeading,
    /// The trailing edge.
    UICellAccessoryPlacementTrailing
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A block giving the index among an edge's other accessories a custom accessory goes at.
typedef NSUInteger (^UICellAccessoryPosition)(NSArray<__kindof UICellAccessory *> *accessories) API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// A position just before the first accessory of a class, or first of all when there is none.
extern UICellAccessoryPosition UICellAccessoryPositionBeforeAccessoryOfClass(Class accessoryClass) API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;
/// A position just after the last accessory of a class, or last of all when there is none.
extern UICellAccessoryPosition UICellAccessoryPositionAfterAccessoryOfClass(Class accessoryClass) API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// An accessory showing a view of the caller's.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UICellAccessoryCustomView : UICellAccessory
/// An accessory showing a view at an edge.
- (instancetype)initWithCustomView:(UIView *)customView placement:(UICellAccessoryPlacement)placement NS_DESIGNATED_INITIALIZER;
/// The view.
@property (nonatomic, strong, readonly) UIView *customView;
/// The edge the view is placed at.
@property (nonatomic, readonly) UICellAccessoryPlacement placement;
/// Whether the view keeps its size instead of being sized by the cell; NO by default.
@property (nonatomic) BOOL maintainsFixedSize;
/// Where among the edge's accessories the view goes: last at the leading edge and first at
/// the trailing edge by default, which a nil value restores.
@property (nonatomic, copy, null_resettable) UICellAccessoryPosition position;
/// Reads an accessory from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
