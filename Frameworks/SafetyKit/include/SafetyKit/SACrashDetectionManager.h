#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SafetyKit/SAAuthorizationStatus.h>
#import <SafetyKit/SACrashDetectionEvent.h>

@protocol SACrashDetectionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos)
@interface SACrashDetectionManager : NSObject
@property (readonly, getter=isAvailable, nonatomic, class) BOOL available;
@property (readonly, nonatomic) SAAuthorizationStatus authorizationStatus;
@property (readwrite, nonatomic, weak) id<SACrashDetectionDelegate> _Nullable delegate;
- (void)requestAuthorizationWithCompletionHandler:(nonnull void (^)(SAAuthorizationStatus, NSError * _Nullable))handler;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos)
@protocol SACrashDetectionDelegate <NSObject>
@optional
- (void)crashDetectionManager:(nonnull SACrashDetectionManager *)crashDetectionManager didDetectEvent:(nonnull SACrashDetectionEvent *)event;
@end

#ifdef __cplusplus
}
#endif
