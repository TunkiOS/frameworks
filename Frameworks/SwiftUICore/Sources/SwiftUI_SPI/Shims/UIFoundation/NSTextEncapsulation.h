//
//  NSTextEncapsulation.h
//  SwiftUI_SPI

#pragma once

#include "SwiftUIBase.h"

typedef unsigned long NSUInteger;

typedef SWIFTUI_CLOSED_ENUM(NSUInteger, NSTextEncapsulationScale) {
    NSTextEncapsulationScaleMedium = 0x0,
    NSTextEncapsulationScaleSmall = 0x1,
    NSTextEncapsulationScaleLarge = 0x2,
};

typedef SWIFTUI_CLOSED_ENUM(NSUInteger, NSTextEncapsulationShape) {
    NSTextEncapsulationShapeRoundedRectangle = 0x0,
    NSTextEncapsulationShapeRectangle = 0x1,
    NSTextEncapsulationShapeCapsule = 0x2,
};

typedef SWIFTUI_CLOSED_ENUM(NSUInteger, NSTextEncapsulationStyle) {
    NSTextEncapsulationStyleOutline = 0x0,
    NSTextEncapsulationStyleFill = 0x1,
};

typedef SWIFTUI_CLOSED_ENUM(NSUInteger, NSTextEncapsulationPlatterSize) {
    NSTextEncapsulationPlatterSizeRegular = 0x0,
    NSTextEncapsulationPlatterSizeLarge = 0x1,
};

#if __has_include(<Foundation/Foundation.h>) && __has_include(<CoreGraphics/CoreGraphics.h>)

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// The border or fill drawn around a run of text, as text layout reads it from
/// an attributed string. The class is the system's: Core Text has it on macOS
/// 27.0, and the SDK's stubs list it for AppKit and UIKitCore too. It is a
/// protocol here so that nothing links the class.
@protocol NSTextEncapsulation <NSObject>

@property (nonatomic) NSTextEncapsulationScale scale;
@property (nonatomic) NSTextEncapsulationShape shape;
@property (nonatomic) NSTextEncapsulationStyle style;
@property (nonatomic) NSTextEncapsulationPlatterSize platterSize;
@property (nonatomic) CGFloat lineWeight;
@property (nonatomic, strong, nullable) NSObject *color;
@property (nonatomic) CGFloat minimumWidth;

@end

/// A new encapsulation, or nil when no library of the process has the class.
id<NSTextEncapsulation> _Nullable _SwiftUIMakeTextEncapsulation(void) SWIFTUI_SWIFT_NAME(_makeTextEncapsulation());

/// The attribute that holds an encapsulation, or nil when no library of the process has it.
NSAttributedStringKey _Nullable _SwiftUITextEncapsulationAttributeName(void) SWIFTUI_SWIFT_NAME(_textEncapsulationAttributeName());

NS_ASSUME_NONNULL_END

#endif
