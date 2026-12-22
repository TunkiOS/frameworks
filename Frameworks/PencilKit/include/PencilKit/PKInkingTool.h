#pragma once
#include <os/availability.h>
#import <PencilKit/PKTool.h>
#import <PencilKit/PKInkType.h>
#import <PencilKit/PKContentVersion.h>
#import <Cocoa/Cocoa.h>

@class PKInk;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), macos(10.15))
@interface PKInkingTool : PKTool
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color width:(CGFloat)width __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color width:(CGFloat)width azimuth:(CGFloat)angle __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)type color:(nonnull NSColor *)color;
- (nonnull instancetype)initWithInk:(nonnull PKInk *)ink width:(CGFloat)width API_AVAILABLE(ios(14.0));
+ (CGFloat)defaultWidthForInkType:(nonnull PKInkType)inkType;
+ (CGFloat)minimumWidthForInkType:(nonnull PKInkType)inkType;
+ (CGFloat)maximumWidthForInkType:(nonnull PKInkType)inkType;
@property (readonly, nonatomic) PKInkType _Nonnull inkType;
+ (nonnull CGColorRef)invertColor:(nonnull CGColorRef)color API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0));
@property (readonly, nonatomic) NSColor * _Nonnull color;
@property (readonly, nonatomic) CGFloat width;
@property (readonly, nonatomic) CGFloat azimuth API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0));
@property (readonly, nonatomic) PKInk *ink API_AVAILABLE(ios(14.0));
@property (readonly, nonatomic) PKContentVersion requiredContentVersion API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
