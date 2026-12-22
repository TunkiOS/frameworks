// Placeholder bodies for what InstantMessage declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <InstantMessage/IMAVControl.h>
#import <InstantMessage/IMAVManager.h>
#import <InstantMessage/IMService.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreVideo\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "InstantMessage: %s is not implemented\n", name);
    abort();
}

NSComparisonResult IMComparePersonStatus(IMPersonStatus status, IMPersonStatus compareTo) { Stop(__func__); }

@implementation IMAVButton
- (NSInteger)state { Stop(__func__); }
- (void)setState:(NSInteger)value { Stop(__func__); }
+ (IMAVButton *)playPauseButton { Stop(__func__); }
+ (IMAVButton *)forwardButton { Stop(__func__); }
+ (IMAVButton *)backwardButton { Stop(__func__); }
+ (IMAVButton *)muteButton { Stop(__func__); }
@end

@implementation IMAVControl
- (id)target { Stop(__func__); }
- (void)setTarget:(id)anObject { Stop(__func__); }
- (SEL)action { Stop(__func__); }
- (void)setAction:(SEL)aSelector { Stop(__func__); }
- (NSInteger)tag { Stop(__func__); }
- (void)setTag:(NSInteger)anInt { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)flag { Stop(__func__); }
- (NSInteger)integerValue { Stop(__func__); }
- (void)setIntegerValue:(NSInteger)anInteger { Stop(__func__); }
- (int)intValue { Stop(__func__); }
- (void)setIntValue:(int)anInt { Stop(__func__); }
- (float)floatValue { Stop(__func__); }
- (void)setFloatValue:(float)aFloat { Stop(__func__); }
- (double)doubleValue { Stop(__func__); }
- (void)setDoubleValue:(double)aDouble { Stop(__func__); }
@end

@implementation IMAVControlBar
- (NSArray *)controls { Stop(__func__); }
- (void)addControl:(IMAVControl *)control { Stop(__func__); }
- (void)removeControl:(IMAVControl *)control { Stop(__func__); }
- (void)removeAllControls { Stop(__func__); }
@end

@implementation IMAVManager
+ (IMAVManager *)sharedAVManager { Stop(__func__); }
- (IMAVManagerState)state { Stop(__func__); }
- (NSURL *)URLToShare { Stop(__func__); }
- (void)setVideoDataSource:(id)dataSource { Stop(__func__); }
- (id)videoDataSource { Stop(__func__); }
- (void)setVideoOptimizationOptions:(IMVideoOptimizationOptions)options { Stop(__func__); }
- (IMVideoOptimizationOptions)videoOptimizationOptions { Stop(__func__); }
- (void)setNumberOfAudioChannels:(NSInteger)count { Stop(__func__); }
- (NSInteger)numberOfAudioChannels { Stop(__func__); }
- (NSString *)audioDeviceUID { Stop(__func__); }
- (NSArray *)audioDeviceChannels { Stop(__func__); }
- (IMAVControlBar *)controlBar { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
@end

@implementation IMAVSlider
- (double)minValue { Stop(__func__); }
- (void)setMinValue:(double)aDouble { Stop(__func__); }
- (double)maxValue { Stop(__func__); }
- (void)setMaxValue:(double)aDouble { Stop(__func__); }
+ (IMAVSlider *)timeSlider { Stop(__func__); }
@end

@implementation IMService
+ (NSString *)imageNameForStatus:(IMPersonStatus)status { Stop(__func__); }
+ (NSArray *)allServices { Stop(__func__); }
+ (IMService *)serviceWithName:(NSString *)name { Stop(__func__); }
+ (NSNotificationCenter *)notificationCenter { Stop(__func__); }
+ (IMPersonStatus)myStatus { Stop(__func__); }
+ (NSDate *)myIdleTime { Stop(__func__); }
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)localizedShortName { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (IMServiceStatus)status { Stop(__func__); }
- (NSDictionary *)infoForScreenName:(NSString *)screenName { Stop(__func__); }
- (NSArray *)infoForAllScreenNames { Stop(__func__); }
- (NSArray *)infoForPreferredScreenNames { Stop(__func__); }
- (NSArray *)peopleWithScreenName:(NSString *)screenName { Stop(__func__); }
- (NSArray *)screenNamesForPerson:(ABPerson *)person { Stop(__func__); }
+ (NSURL *)imageURLForStatus:(IMPersonStatus)status { Stop(__func__); }
@end
