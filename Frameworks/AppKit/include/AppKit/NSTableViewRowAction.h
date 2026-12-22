#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSColor, NSImage;

NS_ASSUME_NONNULL_BEGIN

/// A button a table row shows when it is swiped: its style, title, color and
/// image, and the block run with the row when it is pressed.
API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(macCatalyst)
@interface NSTableViewRowAction : NSObject <NSCopying>

/// Whether the action is regular or destructive.
@property (readonly) NSTableViewRowActionStyle style;
/// The title of the button.
@property (copy) NSString *title;
/// The button's color; red for a destructive action and blue otherwise, unless set.
@property (null_resettable, copy) NSColor *backgroundColor;
/// An image shown in place of the title, or nil.
@property (nullable, strong) NSImage *image API_AVAILABLE(macos(10.12));

@end

/// The factory, which Swift sees as an initializer; written in Objective-C.
@interface NSTableViewRowAction (NSTableViewRowActionFactory)
/// An action of the style and title that runs the handler with the action and the row.
+ (instancetype)rowActionWithStyle:(NSTableViewRowActionStyle)style title:(NSString *)title handler:(void (^)(NSTableViewRowAction *action, NSInteger row))handler;
@end

/// What the factory sets; for the factory only.
@interface NSTableViewRowAction (NSTableViewRowActionSetup)
/// Sets the style, title and handler of a new action.
- (void)_compatSetStyle:(NSTableViewRowActionStyle)style title:(NSString *)title handler:(void (^ _Nullable)(NSTableViewRowAction *action, NSInteger row))handler NS_SWIFT_NAME(_compatSet(style:title:handler:));
@end

NS_ASSUME_NONNULL_END
