// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// The time of a stopwatch, to hundredths of a second.
@interface MTUITimeView : UILabel
/// The seconds to show, as in "1:02:03.45". Hours are left out while there are none.
@property (nonatomic) NSTimeInterval time;
/// Makes the text again.
- (void)handleLocaleChange;
@end

NS_ASSUME_NONNULL_END
