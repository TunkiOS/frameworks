#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSObject.h>
#import <ClassKit/CLSContext.h>
#import <ClassKit/CLSActivityItem.h>

@class CLSActivityItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSActivity : CLSObject
@property (assign, nonatomic) double progress;
@property (readonly, assign, nonatomic) NSTimeInterval duration;
@property (nonatomic, strong, nullable) __kindof CLSActivityItem *primaryActivityItem;
- (void)addProgressRangeFromStart:(double)start toEnd:(double)end;
- (void)addAdditionalActivityItem:(nonnull CLSActivityItem *)activityItem;
@property (readonly, nonatomic, strong) NSArray<__kindof CLSActivityItem *> * _Nonnull additionalActivityItems;
@end

API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface CLSActivity(Activation)
@property (readonly, getter=isStarted, assign, nonatomic) BOOL started;
- (void)start;
- (void)stop;
- (void)removeAllActivityItems API_AVAILABLE(ios(14.5), macos(11.3), macCatalyst(14.5)) API_UNAVAILABLE(watchos, tvos);
@end

API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface CLSContext(Activity)
@property (readonly, nonatomic, strong, nullable) CLSActivity *currentActivity;
- (nonnull CLSActivity *)createNewActivity;
@end

#ifdef __cplusplus
}
#endif
