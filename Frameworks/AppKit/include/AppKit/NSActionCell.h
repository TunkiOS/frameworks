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
/// Makes an action cell from an archive, with its action and target.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@end

NS_ASSUME_NONNULL_END
