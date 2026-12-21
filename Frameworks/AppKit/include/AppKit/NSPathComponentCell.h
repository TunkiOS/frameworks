#import <Foundation/Foundation.h>
#import <AppKit/NSTextFieldCell.h>

NS_ASSUME_NONNULL_BEGIN

/// The cell for one part of a path shown by a path cell.
API_AVAILABLE(macos(10.5)) NS_SWIFT_UI_ACTOR
@interface NSPathComponentCell : NSTextFieldCell

/// The location of this part of the path.
@property (nullable, copy) NSURL *URL;

@end

NS_ASSUME_NONNULL_END
