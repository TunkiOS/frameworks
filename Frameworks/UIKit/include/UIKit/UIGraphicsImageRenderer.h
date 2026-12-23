#import <Foundation/Foundation.h>

@class UIGraphicsImageRendererContext;

NS_ASSUME_NONNULL_BEGIN

/// The code that draws an image.
typedef void (^UIGraphicsImageDrawingActions)(UIGraphicsImageRendererContext *rendererContext) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UIGraphicsImageRenderer.DrawingActions);

NS_ASSUME_NONNULL_END
