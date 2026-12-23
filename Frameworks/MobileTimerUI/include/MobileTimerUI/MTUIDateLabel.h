// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A time of day, whose word for morning or afternoon can have a font of its own.
@interface MTUIDateLabel : UIView
/// The time, or nil for no text.
@property (nonatomic, copy, nullable) NSDate *date;
/// Where the time is for. It is the system's at first.
@property (nonatomic, strong, null_resettable) NSTimeZone *timeZone;
/// The label with the text.
@property (nonatomic, readonly) UILabel *dateLabel;
/// A text in place of the time.
@property (nonatomic, copy, nullable) NSString *dateLabelText;
/// The font of the digits.
@property (nonatomic, strong) UIFont *font;
/// The font of the word.
@property (nonatomic, strong) UIFont *timeDesignatorFont;
/// The color of both.
@property (nonatomic, strong) UIColor *textColor;
@end

/// A time of day in large digits.
@interface MTUIDigitalClockLabel : MTUIDateLabel
/// Shows an hour and a minute, and says whether they were others before.
- (BOOL)setHour:(NSInteger)hour minute:(NSInteger)minute;
/// Shows an hour and a minute, also when they are shown already.
- (void)forceSetHour:(NSInteger)hour minute:(NSInteger)minute;
/// Makes the text again, for the settings there are now.
- (void)refreshUI;
@end

NS_ASSUME_NONNULL_END
