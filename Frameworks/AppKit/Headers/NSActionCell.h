#import <Foundation/Foundation.h>
#import <AppKit/NSCell.h>

NS_ASSUME_NONNULL_BEGIN

/// A cell that sends an action to a target, the base of the cells of buttons
/// and fields. Its tag starts at 0, unlike a plain cell's -1.
NS_SWIFT_UI_ACTOR
@interface NSActionCell : NSCell

/// Makes a cell that shows nothing, with the tag 0.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Makes a text cell holding the string.
- (instancetype)initTextCell:(NSString *)string NS_DESIGNATED_INITIALIZER;
/// Makes a cell for the image.
- (instancetype)initImageCell:(nullable NSImage *)image NS_DESIGNATED_INITIALIZER;

/// The object the action goes to, or nil to find one along the responder chain. Not retained.
@property (nullable, weak) id target;
/// The action, or nil.
@property (nullable) SEL action;

@end

NS_ASSUME_NONNULL_END
