#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRCoreNotifications.h>

@interface DRNotificationCenter : NSObject {
@private
    void *_ref;
}
+ (DRNotificationCenter *)currentRunLoopCenter;
- (void)addObserver:(id)observer selector:(SEL)aSelector name:(NSString *)notificationName object:(id)anObject;
- (void)removeObserver:(id)observer name:(NSString *)aName object:(id)anObject;
@end
