#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
/// Where the label's text sits vertically relative to the node's position.
typedef NS_ENUM(NSInteger, SKLabelVerticalAlignmentMode) {
    /// The text baseline is at the node's position.
    SKLabelVerticalAlignmentModeBaseline    = 0,
    /// The text is centered vertically on the node's position.
    SKLabelVerticalAlignmentModeCenter      = 1,
    /// The top of the text is at the node's position.
    SKLabelVerticalAlignmentModeTop         = 2,
    /// The bottom of the text is at the node's position.
    SKLabelVerticalAlignmentModeBottom      = 3,
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// Where the label's text sits horizontally relative to the node's position.
typedef NS_ENUM(NSInteger, SKLabelHorizontalAlignmentMode) {
    /// The text is centered horizontally on the node's position.
    SKLabelHorizontalAlignmentModeCenter    = 0,
    /// The text starts at the node's position and extends to the right.
    SKLabelHorizontalAlignmentModeLeft      = 1,
    /// The text ends at the node's position.
    SKLabelHorizontalAlignmentModeRight     = 2,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// A node that draws a string of text.
SK_EXPORT @interface SKLabelNode : SKNode
/// Creates a label showing the given text.
+ (instancetype)labelNodeWithText:(nullable NSString *)text;
/// Creates a label showing the given styled text.
+ (instancetype)labelNodeWithAttributedText:(nullable NSAttributedString *)attributedText API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13));
/// Creates a label that uses the named font.
+ (instancetype)labelNodeWithFontNamed:(nullable NSString *)fontName;
/// Creates a label that uses the named font.
- (instancetype)initWithFontNamed:(nullable NSString *)fontName;
/// How the text is aligned vertically to the node's position.
@property (nonatomic) SKLabelVerticalAlignmentMode verticalAlignmentMode;
/// How the text is aligned horizontally to the node's position.
@property (nonatomic) SKLabelHorizontalAlignmentMode horizontalAlignmentMode;
/// The maximum number of lines to lay out; 0 means no limit.
@property(nonatomic) NSInteger numberOfLines API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// How text is broken or truncated when it exceeds the layout width.
@property(nonatomic) NSLineBreakMode lineBreakMode API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The width in points at which text wraps; 0 disables wrapping.
@property(nonatomic) CGFloat preferredMaxLayoutWidth API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The name of the font used to draw the text.
@property (nonatomic, copy, nullable) NSString *fontName;
/// The plain string to display.
@property (nonatomic, copy, nullable) NSString *text;
/// The styled string to display; overrides the plain text and font properties.
@property (nonatomic, copy, nullable) NSAttributedString *attributedText API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The font size in points.
@property (nonatomic) CGFloat fontSize;
/// The color of the text.
@property (nonatomic, retain, nullable) SKColor *fontColor;
/// How strongly the node's color tints the text, from 0.0 to 1.0.
@property (nonatomic) CGFloat colorBlendFactor;
/// The tint color blended into the text according to colorBlendFactor.
@property (nonatomic, retain, nullable) SKColor *color;
/// How the label is blended with what is behind it.
@property (nonatomic) SKBlendMode blendMode;
@end
NS_ASSUME_NONNULL_END
