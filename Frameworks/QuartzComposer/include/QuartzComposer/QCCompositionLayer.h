#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/CAOpenGLLayer.h>
#import <QuartzComposer/QCRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@interface QCCompositionLayer : CAOpenGLLayer <QCCompositionRenderer> {
@private
    void *_QCCompositionLayerPrivate;
}
+ (QCCompositionLayer *)compositionLayerWithFile:(NSString *)path;
+ (QCCompositionLayer *)compositionLayerWithComposition:(QCComposition *)composition;
- (id)initWithFile:(NSString *)path;
- (id)initWithComposition:(QCComposition *)composition;
- (QCComposition *)composition;
@end

#ifdef __cplusplus
}
#endif
