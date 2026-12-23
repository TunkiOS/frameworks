#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CAMediaTimingFunction;

#ifdef __cplusplus
extern "C" {
#endif

/// Changes to a scene that are made together, and animated if they take time.
__attribute__((visibility("default")))
@interface SCNTransaction : NSObject
/// Starts one within the current one.
+ (void)begin;
/// Ends the one started last.
+ (void)commit;
/// Makes the changes so far count now.
+ (void)flush;
/// Keeps other threads from changing scenes.
+ (void)lock;
/// Lets other threads change scenes again.
+ (void)unlock;
/// How long its changes take.
@property (nonatomic, class) CFTimeInterval animationDuration;
/// How its changes speed up and slow down.
@property (copy, nonatomic, class, nullable) CAMediaTimingFunction *animationTimingFunction API_UNAVAILABLE(watchos);
/// Whether its changes count at once, however long it is.
@property (nonatomic, class) BOOL disableActions;
/// Run once its changes are done.
@property (copy, nonatomic, class, nullable) void (^completionBlock)(void);
/// A value of the program's own that goes with it.
+ (nullable id)valueForKey:(nonnull NSString *)key;
/// Sets a value that goes with it.
+ (void)setValue:(nullable id)value forKey:(nonnull NSString *)key;
@end

#ifdef __cplusplus
}
#endif
