#pragma once
#include <os/availability.h>
#import <PencilKit/PKToolPickerItem.h>
#import <PencilKit/PKEraserTool.h>
#import <CoreGraphics/CoreGraphics.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(18.0), visionos(2.0), macos(26.0))
@interface PKToolPickerEraserItem : PKToolPickerItem
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType __attribute__((swift_private));
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType width:(CGFloat)width __attribute__((swift_private));
@property (readonly, nonatomic) PKEraserTool *eraserTool __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
