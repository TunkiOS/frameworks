#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCCompositionPickerViewDidSelectCompositionNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.15));
@class QCComposition;

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCCompositionPickerView : NSView {
@private
    void *_QCCompositionPickerViewPrivate;
}
- (void)setCompositionsFromRepositoryWithProtocol:(NSString *)protocol andAttributes:(NSDictionary *)attributes;
- (NSArray *)compositions;
- (void)setDelegate:(id)delegate;
- (id)delegate;
- (void)setShowsCompositionNames:(BOOL)flag;
- (BOOL)showsCompositionNames;
- (void)setAllowsEmptySelection:(BOOL)flag;
- (BOOL)allowsEmptySelection;
- (void)setCompositionAspectRatio:(NSSize)ratio;
- (NSSize)compositionAspectRatio;
- (void)setDefaultValue:(id)value forInputKey:(NSString *)key;
- (void)resetDefaultInputValues;
- (void)setSelectedComposition:(QCComposition *)composition;
- (QCComposition *)selectedComposition;
- (void)startAnimation:(id)sender;
- (void)stopAnimation:(id)sender;
- (BOOL)isAnimating;
- (void)setMaxAnimationFrameRate:(float)maxFPS;
- (float)maxAnimationFrameRate;
- (void)setBackgroundColor:(NSColor *)color;
- (NSColor *)backgroundColor;
- (void)setDrawsBackground:(BOOL)flag;
- (BOOL)drawsBackground;
- (NSUInteger)numberOfColumns;
- (void)setNumberOfColumns:(NSUInteger)columns;
- (NSUInteger)numberOfRows;
- (void)setNumberOfRows:(NSUInteger)rows;
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface NSObject(QCCompositionPickerViewDelegate)
- (void)compositionPickerView:(QCCompositionPickerView *)pickerView didSelectComposition:(QCComposition *)composition;
- (void)compositionPickerViewDidStartAnimating:(QCCompositionPickerView *)pickerView;
- (void)compositionPickerViewWillStopAnimating:(QCCompositionPickerView *)pickerView;
@end

#ifdef __cplusplus
}
#endif
