#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@interface IMAVControl : NSObject {
@protected
    id _contents;
}
- (id)target API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setTarget:(id)anObject API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (SEL)action API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setAction:(SEL)aSelector API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSInteger)tag API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setTag:(NSInteger)anInt API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (BOOL)isEnabled API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setEnabled:(BOOL)flag API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (NSInteger)integerValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setIntegerValue:(NSInteger)anInteger API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (int)intValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setIntValue:(int)anInt API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (float)floatValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setFloatValue:(float)aFloat API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (double)doubleValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setDoubleValue:(double)aDouble API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMAVButton : IMAVControl
- (NSInteger)state API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setState:(NSInteger)value API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMAVButton(StandardControls)
+ (IMAVButton *)playPauseButton API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (IMAVButton *)forwardButton API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (IMAVButton *)backwardButton API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
+ (IMAVButton *)muteButton API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMAVSlider : IMAVControl
- (double)minValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setMinValue:(double)aDouble API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (double)maxValue API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)setMaxValue:(double)aDouble API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMAVSlider(StandardControls)
+ (IMAVSlider *)timeSlider API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end

@interface IMAVControlBar : NSObject
- (NSArray *)controls API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)addControl:(IMAVControl *)control API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)removeControl:(IMAVControl *)control API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
- (void)removeAllControls API_DEPRECATED("No longer supported.", macos(10.5, 10.9));
@end
