#pragma once
#include <os/availability.h>
#import <PencilKit/PKToolPickerItem.h>
#import <PencilKit/PKInkType.h>
#import <CoreGraphics/CoreGraphics.h>

@class PKInkingTool;
@class UIColor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), visionos(2.0), macos(26.0))
@interface PKToolPickerInkingItem : PKToolPickerItem
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType __attribute__((swift_private));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color __attribute__((swift_private));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType width:(CGFloat)width __attribute__((swift_private));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width __attribute__((swift_private));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width identifier:(nullable NSString *)identifier __attribute__((swift_private));
- (nonnull instancetype)initWithInkType:(nonnull PKInkType)inkType color:(nonnull NSColor *)color width:(CGFloat)width azimuth:(CGFloat)azimuth identifier:(nullable NSString *)identifier __attribute__((swift_private));
@property (readonly, nonatomic) PKInkingTool *inkingTool __attribute__((swift_private));
@property (assign, nonatomic) BOOL allowsColorSelection;
@end

#ifdef __cplusplus
}
#endif
