#import <Foundation/Foundation.h>

@class UIGraphicsRendererContext;

NS_ASSUME_NONNULL_BEGIN

/// The code a renderer runs with its context.
typedef void (^UIGraphicsDrawingActions)(__kindof UIGraphicsRendererContext *rendererContext) API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
