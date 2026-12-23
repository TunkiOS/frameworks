#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIFont.h>
#import <UIKit/UIColor.h>
#import <UIKit/NSParagraphStyle.h>

NS_ASSUME_NONNULL_BEGIN

/// Where shrunk text sits against the line it was set for.
typedef NS_ENUM(NSInteger, UIBaselineAdjustment) {
    /// Its baseline stays where the full-size text's was.
    UIBaselineAdjustmentAlignBaselines = 0,
    /// Its middle stays where the full-size text's was.
    UIBaselineAdjustmentAlignCenters,
    /// Its top stays where the full-size text's was.
    UIBaselineAdjustmentNone,
};

/// Whether a label's text takes on the vibrancy of what is behind it.
typedef NS_ENUM(NSInteger, UILabelVibrancy) {
    /// It does not.
    UILabelVibrancyNone,
    /// It does where the system decides.
    UILabelVibrancyAutomatic,
} API_AVAILABLE(visionos(1.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);

/// A view that shows text that cannot be edited: in one line or several, cut short or shrunk to fit.
NS_SWIFT_UI_ACTOR
API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UILabel : UIView
/// Makes an empty label at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reads a label from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Whether the label takes touches; NO at first, unlike other views.
@property (nonatomic, getter=isUserInteractionEnabled) BOOL userInteractionEnabled;
/// The text, nil for none. Setting it replaces the attributed text.
@property (nullable, nonatomic, copy) NSString *text;
/// The font of the text; nil resets it to the 17-point system font.
@property (null_resettable, nonatomic, strong) UIFont *font;
/// The color of the text; nil resets it to the label color.
@property (null_resettable, nonatomic, strong) UIColor *textColor;
/// The vibrancy of the text.
@property (nonatomic) UILabelVibrancy preferredVibrancy API_AVAILABLE(visionos(1.0), ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos);
/// The color of the text's shadow, nil for none (kept, not drawn).
@property (nullable, nonatomic, strong) UIColor *shadowColor;
/// The offset of the text's shadow.
@property (nonatomic) CGSize shadowOffset;
/// How the lines sit between the label's edges.
@property (nonatomic) NSTextAlignment textAlignment;
/// What happens to text that does not fit.
@property (nonatomic) NSLineBreakMode lineBreakMode;
/// The text with its attributes. Setting it replaces the text; the label's own font, color and alignment fill in
/// what it leaves out.
@property (nullable, nonatomic, copy) NSAttributedString *attributedText API_AVAILABLE(ios(6.0));
/// The color of the text while the label is highlighted, nil to keep the text color.
@property (nullable, nonatomic, strong) UIColor *highlightedTextColor;
/// Whether the label is highlighted.
@property (nonatomic, getter=isHighlighted) BOOL highlighted;
/// Whether the label is enabled; a disabled label's text is drawn dimmed.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// The most lines the text takes, 0 for any number.
@property (nonatomic) NSInteger numberOfLines;
/// Whether the font shrinks so the text fits.
@property (nonatomic) BOOL adjustsFontSizeToFitWidth;
/// Where shrunk text sits.
@property (nonatomic) UIBaselineAdjustment baselineAdjustment;
/// The smallest share of the font's size the text may shrink to, 0 for no limit.
@property (nonatomic) CGFloat minimumScaleFactor API_AVAILABLE(ios(6.0));
/// Whether text may be drawn a little tighter before it is truncated.
@property (nonatomic) BOOL allowsDefaultTighteningForTruncation API_AVAILABLE(ios(9.0));
/// The extra line breaking rules.
@property (nonatomic) NSLineBreakStrategy lineBreakStrategy API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// The rectangle the text takes in bounds, in at most a number of lines (0 for any).
- (CGRect)textRectForBounds:(CGRect)bounds limitedToNumberOfLines:(NSInteger)numberOfLines;
/// Draws the text in a rectangle; subclasses change the rectangle and call this.
- (void)drawTextInRect:(CGRect)rect;
/// The width the text wraps at when the label's size is worked out, 0 for none.
@property (nonatomic) CGFloat preferredMaxLayoutWidth API_AVAILABLE(ios(6.0));
/// Whether the whole of a truncated text shows when the pointer rests on it.
@property (nonatomic) BOOL showsExpansionTextWhenTruncated API_AVAILABLE(macCatalyst(15.0)) API_UNAVAILABLE(watchos);
/// Whether the font is meant to follow the content size category; kept, as the category does not change.
@property (nonatomic) BOOL adjustsFontForContentSizeCategory API_AVAILABLE(ios(10.0));
@end

/// Sizing properties from before iOS 7, implemented in Objective-C.
@interface UILabel (UIKitTextDeprecatedSizing)
/// The smallest font size the text may shrink to, as a size (an older form of the minimum scale factor).
@property (nonatomic) CGFloat minimumFontSize API_DEPRECATED("", ios(2.0, 6.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// Whether the letters may be drawn tighter to fit (kept, not applied).
@property (nonatomic) BOOL adjustsLetterSpacingToFitWidth API_DEPRECATED("", ios(6.0, 7.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
@end

NS_ASSUME_NONNULL_END
