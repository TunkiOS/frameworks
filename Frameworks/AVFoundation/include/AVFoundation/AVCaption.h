#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CMTimeRange.h>

@class AVCaptionRuby;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVCaptionUnitsType : NSInteger;
typedef enum AVCaptionUnitsType AVCaptionUnitsType;

enum AVCaptionUnitsType : NSInteger {
    AVCaptionUnitsTypeUnspecified = 0,
    AVCaptionUnitsTypeCells,
    AVCaptionUnitsTypePercent
};

struct AVCaptionDimension {
    CGFloat value;
    AVCaptionUnitsType units;
};
typedef struct AVCaptionDimension AVCaptionDimension;

struct AVCaptionPoint {
    AVCaptionDimension x;
    AVCaptionDimension y;
};
typedef struct AVCaptionPoint AVCaptionPoint;

struct AVCaptionSize {
    AVCaptionDimension width;
    AVCaptionDimension height;
};
typedef struct AVCaptionSize AVCaptionSize;
extern AVCaptionDimension AVCaptionDimensionMake(CGFloat value, AVCaptionUnitsType units) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
extern AVCaptionPoint AVCaptionPointMake(AVCaptionDimension x, AVCaptionDimension y) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
extern AVCaptionSize AVCaptionSizeMake(AVCaptionDimension width, AVCaptionDimension height) API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos);
enum __attribute__((enum_extensibility(open))) AVCaptionRegionDisplayAlignment : NSInteger;
typedef enum AVCaptionRegionDisplayAlignment AVCaptionRegionDisplayAlignment;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionRegionDisplayAlignment : NSInteger {
    AVCaptionRegionDisplayAlignmentBefore = 0,
    AVCaptionRegionDisplayAlignmentCenter = 1,
    AVCaptionRegionDisplayAlignmentAfter = 2
};
enum __attribute__((enum_extensibility(open))) AVCaptionRegionWritingMode : NSInteger;
typedef enum AVCaptionRegionWritingMode AVCaptionRegionWritingMode;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionRegionWritingMode : NSInteger {
    AVCaptionRegionWritingModeLeftToRightAndTopToBottom = 0,
    AVCaptionRegionWritingModeTopToBottomAndRightToLeft = 2
};
enum __attribute__((enum_extensibility(open))) AVCaptionRegionScroll : NSInteger;
typedef enum AVCaptionRegionScroll AVCaptionRegionScroll;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionRegionScroll : NSInteger {
    AVCaptionRegionScrollNone = 0,
    AVCaptionRegionScrollRollUp = 1
};

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionRegion : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
@property (readonly, class) AVCaptionRegion * _Nonnull appleITTTopRegion;
@property (readonly, class) AVCaptionRegion * _Nonnull appleITTBottomRegion;
@property (readonly, class) AVCaptionRegion * _Nonnull appleITTLeftRegion;
@property (readonly, class) AVCaptionRegion * _Nonnull appleITTRightRegion;
@property (readonly, class) AVCaptionRegion * _Nonnull subRipTextBottomRegion;
@property (readonly, nonatomic, nullable) NSString *identifier;
@property (readonly, nonatomic) AVCaptionPoint origin;
@property (readonly, nonatomic) AVCaptionSize size;
@property (readonly, nonatomic) AVCaptionRegionScroll scroll;
@property (readonly, nonatomic) AVCaptionRegionDisplayAlignment displayAlignment;
@property (readonly, nonatomic) AVCaptionRegionWritingMode writingMode;
- (void)encodeWithCoder:(nonnull NSCoder *)encoder;
- (BOOL)isEqual:(nonnull id)object;
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone;
@end

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVMutableCaptionRegion : AVCaptionRegion
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier;
@property (assign, nonatomic) AVCaptionPoint origin;
@property (assign, nonatomic) AVCaptionSize size;
@property (assign, nonatomic) AVCaptionRegionScroll scroll;
@property (assign, nonatomic) AVCaptionRegionDisplayAlignment displayAlignment API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (assign, nonatomic) AVCaptionRegionWritingMode writingMode API_AVAILABLE(ios(18.0), macCatalyst(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@end

enum __attribute__((enum_extensibility(open))) AVCaptionAnimation : NSInteger;
typedef enum AVCaptionAnimation AVCaptionAnimation;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionAnimation : NSInteger {
    AVCaptionAnimationNone = 0,
    AVCaptionAnimationCharacterReveal = 1
};

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaption : NSObject <NSCopying, NSMutableCopying, NSSecureCoding>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithText:(nonnull NSString *)text timeRange:(CMTimeRange)timeRange __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSString * _Nonnull text;
/// The part of the time that it is about.
@property (readonly, nonatomic) CMTimeRange timeRange;
@end

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVMutableCaption : AVCaption
@property (copy, nonatomic) NSString * _Nonnull text;
/// The part of the time that it is about.
@property (assign, nonatomic) CMTimeRange timeRange;
@end

enum __attribute__((enum_extensibility(open))) AVCaptionFontWeight : NSInteger;
typedef enum AVCaptionFontWeight AVCaptionFontWeight;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionFontWeight : NSInteger {
    AVCaptionFontWeightUnknown = 0,
    AVCaptionFontWeightNormal = 1,
    AVCaptionFontWeightBold = 2
};
enum __attribute__((enum_extensibility(open))) AVCaptionFontStyle : NSInteger;
typedef enum AVCaptionFontStyle AVCaptionFontStyle;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionFontStyle : NSInteger {
    AVCaptionFontStyleUnknown = 0,
    AVCaptionFontStyleNormal = 1,
    AVCaptionFontStyleItalic = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVCaptionDecoration : NSUInteger;
typedef enum AVCaptionDecoration AVCaptionDecoration;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionDecoration : NSUInteger {
    AVCaptionDecorationNone = 0,
    AVCaptionDecorationUnderline = 1 << 0,
    AVCaptionDecorationLineThrough = 1 << 1,
    AVCaptionDecorationOverline = 1 << 2
};
enum __attribute__((enum_extensibility(open))) AVCaptionTextCombine : NSInteger;
typedef enum AVCaptionTextCombine AVCaptionTextCombine;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionTextCombine : NSInteger {
    AVCaptionTextCombineAll = -1,
    AVCaptionTextCombineNone = 0,
    AVCaptionTextCombineOneDigit = 1,
    AVCaptionTextCombineTwoDigits = 2,
    AVCaptionTextCombineThreeDigits = 3,
    AVCaptionTextCombineFourDigits = 4
};
enum __attribute__((enum_extensibility(open))) AVCaptionTextAlignment : NSInteger;
typedef enum AVCaptionTextAlignment AVCaptionTextAlignment;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionTextAlignment : NSInteger {
    AVCaptionTextAlignmentStart = 0,
    AVCaptionTextAlignmentEnd = 1,
    AVCaptionTextAlignmentCenter = 2,
    AVCaptionTextAlignmentLeft = 3,
    AVCaptionTextAlignmentRight = 4
};

@interface AVCaption(Styling)
- (nullable CGColorRef)textColorAtIndex:(NSInteger)index range:(nullable NSRange *)outRange __attribute__((cf_returns_retained));
- (nullable CGColorRef)backgroundColorAtIndex:(NSInteger)index range:(nullable NSRange *)outRange __attribute__((cf_returns_retained));
- (AVCaptionFontWeight)fontWeightAtIndex:(NSInteger)index range:(nullable NSRange *)outRange;
- (AVCaptionFontStyle)fontStyleAtIndex:(NSInteger)index range:(nullable NSRange *)outRange;
- (AVCaptionDecoration)decorationAtIndex:(NSInteger)index range:(nullable NSRange *)outRange;
- (AVCaptionTextCombine)textCombineAtIndex:(NSInteger)index range:(nullable NSRange *)outRange;
- (nullable AVCaptionRuby *)rubyAtIndex:(NSInteger)index range:(nullable NSRange *)outRange;
@end

@interface AVCaption(Region)
@property (readonly, nonatomic, nullable) AVCaptionRegion *region;
@property (readonly, nonatomic) AVCaptionTextAlignment textAlignment;
@end

@interface AVCaption(Animation)
@property (readonly, nonatomic) AVCaptionAnimation animation;
@end

@interface AVMutableCaption(Styling)
- (void)setTextColor:(nonnull CGColorRef)color inRange:(NSRange)range;
- (void)setBackgroundColor:(nonnull CGColorRef)color inRange:(NSRange)range;
- (void)setFontWeight:(AVCaptionFontWeight)fontWeight inRange:(NSRange)range;
- (void)setFontStyle:(AVCaptionFontStyle)fontStyle inRange:(NSRange)range;
- (void)setDecoration:(AVCaptionDecoration)decoration inRange:(NSRange)range;
- (void)setTextCombine:(AVCaptionTextCombine)textCombine inRange:(NSRange)range;
- (void)setRuby:(nonnull AVCaptionRuby *)ruby inRange:(NSRange)range;
- (void)removeTextColorInRange:(NSRange)range;
- (void)removeBackgroundColorInRange:(NSRange)range;
- (void)removeFontWeightInRange:(NSRange)range;
- (void)removeFontStyleInRange:(NSRange)range;
- (void)removeDecorationInRange:(NSRange)range;
- (void)removeTextCombineInRange:(NSRange)range;
- (void)removeRubyInRange:(NSRange)range;
@end

@interface AVMutableCaption(Region)
@property (copy, nonatomic) AVCaptionRegion * _Nonnull region;
@property (assign, nonatomic) AVCaptionTextAlignment textAlignment;
@end

@interface AVMutableCaption(Animation)
@property (assign, nonatomic) AVCaptionAnimation animation;
@end

enum __attribute__((enum_extensibility(open))) AVCaptionRubyPosition : NSInteger;
typedef enum AVCaptionRubyPosition AVCaptionRubyPosition;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionRubyPosition : NSInteger {
    AVCaptionRubyPositionBefore = 0,
    AVCaptionRubyPositionAfter = 1
};
enum __attribute__((enum_extensibility(open))) AVCaptionRubyAlignment : NSInteger;
typedef enum AVCaptionRubyAlignment AVCaptionRubyAlignment;

enum API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos) AVCaptionRubyAlignment : NSInteger {
    AVCaptionRubyAlignmentStart = 0,
    AVCaptionRubyAlignmentCenter = 1,
    AVCaptionRubyAlignmentDistributeSpaceBetween = 2,
    AVCaptionRubyAlignmentDistributeSpaceAround = 3
};

API_AVAILABLE(macos(12.0), ios(18.0), macCatalyst(15.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface AVCaptionRuby : NSObject <NSCopying, NSSecureCoding>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithText:(nonnull NSString *)text __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithText:(nonnull NSString *)text position:(AVCaptionRubyPosition)position alignment:(AVCaptionRubyAlignment)alignment;
@property (readonly, nonatomic) NSString * _Nonnull text;
@property (readonly, nonatomic) AVCaptionRubyPosition position;
@property (readonly, nonatomic) AVCaptionRubyAlignment alignment;
@end

#ifdef __cplusplus
}
#endif
