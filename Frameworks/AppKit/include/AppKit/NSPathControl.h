#import <Foundation/Foundation.h>
#import <AppKit/NSControl.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor, NSPathComponentCell;

NS_ASSUME_NONNULL_BEGIN

/// A control that shows a file location as the parts of its path. Its path
/// cell keeps the location and the parts.
API_AVAILABLE(macos(10.5)) NS_SWIFT_UI_ACTOR
@interface NSPathControl : NSControl

/// The location shown.
@property (nullable, copy) NSURL *URL;
/// The message sent to the target on a double click.
@property (nullable) SEL doubleAction;
/// How the path is shown.
@property NSPathStyle pathStyle;
/// The color behind the path, or nil for none.
@property (nullable, copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// The object told about drags, menus and panels.
@property (nullable, weak) id <NSPathControlDelegate> delegate;

@end

/// The cell class of a path control.
@interface NSPathControl (NSPathControlCellClass)
/// The class of a path control's cell: NSPathCell.
@property (class, readonly) Class cellClass;
@end

/// Component cell access, from before path items.
@interface NSPathControl (NSDeprecated)
/// Sets the component cells of the control's cell.
- (void)setPathComponentCells:(NSArray<NSPathComponentCell *> *)cells API_DEPRECATED("Use the pathItems property instead", macos(10.0,10.14));
/// The component cell clicked while the action is sent; nil otherwise.
- (nullable NSPathComponentCell *)clickedPathComponentCell API_DEPRECATED("Use the clickedPathItem property instead", macos(10.0,10.14));
/// The component cells of the control's cell.
- (NSArray<NSPathComponentCell *> *)pathComponentCells API_DEPRECATED("Use the pathItems property instead", macos(10.0,10.14));
@end

NS_ASSUME_NONNULL_END
