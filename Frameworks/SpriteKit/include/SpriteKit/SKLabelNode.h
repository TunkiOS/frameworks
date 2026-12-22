#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
/// Which part of a label's text lines up with the node's position vertically.
typedef NS_ENUM(NSInteger, SKLabelVerticalAlignmentMode) {
    /// The baseline of the text, the line letters sit on, passes through the position.
    SKLabelVerticalAlignmentModeBaseline    = 0,
    /// The text's vertical middle is at the position.
    SKLabelVerticalAlignmentModeCenter      = 1,
    /// The top edge of the text is at the position, so the text hangs below it.
    SKLabelVerticalAlignmentModeTop         = 2,
    /// The bottom edge of the text is at the position, so the text stands above it.
    SKLabelVerticalAlignmentModeBottom      = 3,
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// Which part of a label's text lines up with the node's position horizontally.
typedef NS_ENUM(NSInteger, SKLabelHorizontalAlignmentMode) {
    /// The text's horizontal middle is at the position.
    SKLabelHorizontalAlignmentModeCenter    = 0,
    /// The text's left edge is at the position, so it runs to the right.
    SKLabelHorizontalAlignmentModeLeft      = 1,
    /// The text's right edge is at the position, so it runs to the left.
    SKLabelHorizontalAlignmentModeRight     = 2,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// A node that draws text, from a plain string in one font, size and color or from an attributed string.
/// See https://developer.apple.com/documentation/spritekit/sklabelnode
SK_EXPORT @interface SKLabelNode : SKNode
/// A label showing the string in the default font.
+ (instancetype)labelNodeWithText:(nullable NSString *)text;
/// A label showing the attributed string.
+ (instancetype)labelNodeWithAttributedText:(nullable NSAttributedString *)attributedText API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13));
/// Class form of `initWithFontNamed:`.
+ (instancetype)labelNodeWithFontNamed:(nullable NSString *)fontName;
/// Makes an empty label that will draw in the named font; nil keeps the default font.
- (instancetype)initWithFontNamed:(nullable NSString *)fontName;
/// Which part of the text sits at the node's position vertically; the baseline by default.
@property (nonatomic) SKLabelVerticalAlignmentMode verticalAlignmentMode;
/// Which part of the text sits at the node's position horizontally; the center by default.
@property (nonatomic) SKLabelHorizontalAlignmentMode horizontalAlignmentMode;
/// The most lines the text is laid out on; 0 allows any number. 1 by default.
@property(nonatomic) NSInteger numberOfLines API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// Stored and read back only: as observed in the system, setting it changes nothing. Truncation comes from the paragraph style of `attributedText`.
@property(nonatomic) NSLineBreakMode lineBreakMode API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The width, in points, past which text moves to the next line when more than one line is allowed; 0, the default, never wraps.
@property(nonatomic) CGFloat preferredMaxLayoutWidth API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The font plain text is drawn in, by name. Ours starts with Helvetica Neue UltraLight.
@property (nonatomic, copy, nullable) NSString *fontName;
/// The string drawn, in `fontName`, `fontSize` and `fontColor`.
@property (nonatomic, copy, nullable) NSString *text;
/// A string whose own fonts, sizes and colors are drawn as given. While it is set, the plain text and the font, size and color properties are not used.
@property (nonatomic, copy, nullable) NSAttributedString *attributedText API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The size of the plain text's font, in points; 32 by default.
@property (nonatomic) CGFloat fontSize;
/// The color plain text is drawn in; white by default.
@property (nonatomic, retain, nullable) SKColor *fontColor;
/// How far plain text's color is mixed toward `color`, from 0 (font color alone) to 1 (`color` alone); values outside are clamped. 0 by default.
@property (nonatomic) CGFloat colorBlendFactor;
/// The color plain text is mixed toward by `colorBlendFactor`.
@property (nonatomic, retain, nullable) SKColor *color;
/// How the drawn text is combined with what is already drawn behind it.
@property (nonatomic) SKBlendMode blendMode;
@end
NS_ASSUME_NONNULL_END
