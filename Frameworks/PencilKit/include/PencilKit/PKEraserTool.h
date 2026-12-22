#pragma once
#include <os/availability.h>
#import <PencilKit/PKTool.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKEraserType : NSInteger;
typedef enum PKEraserType PKEraserType API_AVAILABLE(ios(13.0), macos(10.15));

enum __attribute__((swift_private)) PKEraserType : NSInteger {
    PKEraserTypeVector,
    PKEraserTypeBitmap,
    PKEraserTypeFixedWidthBitmap API_AVAILABLE(ios(16.4), macos(13.3))
};

API_AVAILABLE(ios(13.0), macos(10.15))
@interface PKEraserTool : PKTool
@property (readonly, nonatomic) PKEraserType eraserType;
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithEraserType:(PKEraserType)eraserType width:(CGFloat)width __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(16.4), macos(13.3));
@property (readonly, nonatomic) CGFloat width API_AVAILABLE(ios(16.4), macos(13.3));
+ (CGFloat)defaultWidthForEraserType:(PKEraserType)eraserType API_AVAILABLE(ios(16.4), macos(13.3));
+ (CGFloat)minimumWidthForEraserType:(PKEraserType)eraserType API_AVAILABLE(ios(16.4), macos(13.3));
+ (CGFloat)maximumWidthForEraserType:(PKEraserType)eraserType API_AVAILABLE(ios(16.4), macos(13.3));
@end

#ifdef __cplusplus
}
#endif
