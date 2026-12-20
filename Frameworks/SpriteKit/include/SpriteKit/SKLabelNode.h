#pragma once
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKLabelVerticalAlignmentMode) {
    /// Label vertical alignment mode baseline.
    SKLabelVerticalAlignmentModeBaseline    = 0,
    /// Label vertical alignment mode center.
    SKLabelVerticalAlignmentModeCenter      = 1,
    /// Label vertical alignment mode top.
    SKLabelVerticalAlignmentModeTop         = 2,
    /// Label vertical alignment mode bottom.
    SKLabelVerticalAlignmentModeBottom      = 3,
} NS_ENUM_AVAILABLE(10_9, 7_0);
/// A set of related constants.
typedef NS_ENUM(NSInteger, SKLabelHorizontalAlignmentMode) {
    /// Label horizontal alignment mode center.
    SKLabelHorizontalAlignmentModeCenter    = 0,
    /// Label horizontal alignment mode left.
    SKLabelHorizontalAlignmentModeLeft      = 1,
    /// Label horizontal alignment mode right.
    SKLabelHorizontalAlignmentModeRight     = 2,
} NS_ENUM_AVAILABLE(10_9, 7_0);
NS_ASSUME_NONNULL_BEGIN
/// The label node class.
SK_EXPORT @interface SKLabelNode : SKNode
/// Class method: label node with text.
+ (instancetype)labelNodeWithText:(nullable NSString *)text;
/// Class method: label node with attributed text.
+ (instancetype)labelNodeWithAttributedText:(nullable NSAttributedString *)attributedText API_AVAILABLE(ios(11.0), tvos(11.0), watchos(4.0), macos(10.13));
/// Class method: label node with font named.
+ (instancetype)labelNodeWithFontNamed:(nullable NSString *)fontName;
/// Instance method: init with font named.
- (instancetype)initWithFontNamed:(nullable NSString *)fontName;
/// The vertical alignment mode.
@property (nonatomic) SKLabelVerticalAlignmentMode verticalAlignmentMode;
/// The horizontal alignment mode.
@property (nonatomic) SKLabelHorizontalAlignmentMode horizontalAlignmentMode;
/// The number of lines.
@property(nonatomic) NSInteger numberOfLines API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The line break mode.
@property(nonatomic) NSLineBreakMode lineBreakMode API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The preferred max layout width.
@property(nonatomic) CGFloat preferredMaxLayoutWidth API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The font name.
@property (nonatomic, copy, nullable) NSString *fontName;
/// The text.
@property (nonatomic, copy, nullable) NSString *text;
/// The attributed text.
@property (nonatomic, copy, nullable) NSAttributedString *attributedText API_AVAILABLE(ios(11.0), tvos(11.0), macos(10.13), watchos(4.0));
/// The font size.
@property (nonatomic) CGFloat fontSize;
/// The font color.
@property (nonatomic, retain, nullable) SKColor *fontColor;
/// The color blend factor.
@property (nonatomic) CGFloat colorBlendFactor;
/// The color.
@property (nonatomic, retain, nullable) SKColor *color;
/// The blend mode.
@property (nonatomic) SKBlendMode blendMode;
@end
NS_ASSUME_NONNULL_END
