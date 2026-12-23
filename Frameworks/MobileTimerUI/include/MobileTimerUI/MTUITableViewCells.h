// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A row in Clock's colors.
@interface MTUIBaseTableViewCell : UITableViewCell
/// The height the row asks for, or -1 for the table's own.
- (double)preferredHeight;
@end

@interface MTUIBaseTableViewCell (WithoutStyle)
/// Makes a row with a second label below the first.
- (instancetype)init;
@end

/// A row that leads to another page, with an arrow at its end.
@interface MTUIChevronTableViewCell : MTUIBaseTableViewCell
@end

NS_ASSUME_NONNULL_END
