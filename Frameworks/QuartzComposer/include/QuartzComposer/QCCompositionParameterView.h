#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <AppKit/AppKit.h>
#import <QuartzComposer/QCRenderer.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCCompositionParameterView : NSView {
@private
    void *_QCCompositionParameterViewPrivate;
}
- (void)setCompositionRenderer:(id<QCCompositionRenderer>)renderer;
- (id<QCCompositionRenderer>)compositionRenderer;
- (BOOL)hasParameters;
- (void)setBackgroundColor:(NSColor *)color;
- (NSColor *)backgroundColor;
- (void)setDrawsBackground:(BOOL)flag;
- (BOOL)drawsBackground;
- (void)setDelegate:(id)delegate;
- (id)delegate;
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface NSObject(QCCompositionParameterViewDelegate)
- (BOOL)compositionParameterView:(QCCompositionParameterView *)parameterView shouldDisplayParameterWithKey:(NSString *)portKey attributes:(NSDictionary *)portAttributes;
- (void)compositionParameterView:(QCCompositionParameterView *)parameterView didChangeParameterWithKey:(NSString *)portKey;
@end

#ifdef __cplusplus
}
#endif
