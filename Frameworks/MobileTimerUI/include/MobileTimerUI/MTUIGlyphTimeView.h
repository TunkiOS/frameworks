// Written for this project: Apple publishes no header for this. The names and types are those the Objective-C runtime lists on macOS 27.0.
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A symbol and a time beside it.
@interface MTUIGlyphTimeView : UIView
/// Makes one with a system symbol, sized for the font. Style 1 has more room between both.
- (instancetype)initWithFont:(nullable UIFont *)font textColor:(nullable UIColor *)textColor glyphName:(nullable NSString *)glyphName style:(NSUInteger)style;
/// The label for the time, whose text is the program's to set.
@property (nonatomic, strong) UILabel *timeLabel;
/// The view with the symbol.
@property (nonatomic, strong) UIImageView *glyphImageView;
/// The name of the symbol. Setting it doesn't change what is shown.
@property (nonatomic, strong, nullable) NSString *glyphName;
/// The style. Setting it doesn't change what is shown.
@property (nonatomic) NSUInteger style;
/// Shows another symbol, in a size and a color.
- (void)setupGlyphName:(nullable NSString *)glyphName size:(double)size glyphColor:(nullable UIColor *)color;
/// Gives both a color.
- (void)setComponentColor:(nullable UIColor *)color;
@end

NS_ASSUME_NONNULL_END
