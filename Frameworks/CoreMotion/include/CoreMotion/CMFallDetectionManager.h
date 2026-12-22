#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <CoreMotion/CMFallDetectionEvent.h>

@protocol CMFallDetectionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos)
@interface CMFallDetectionManager : NSObject
@property (readonly, getter=isAvailable, nonatomic, class) BOOL available;
@property (readonly, nonatomic) CMAuthorizationStatus authorizationStatus;
@property (nonatomic, weak, nullable) id<CMFallDetectionDelegate> delegate;
- (void)requestAuthorizationWithHandler:(nonnull void (^)(CMAuthorizationStatus))handler;
@end

__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(ios, macos, tvos)
@protocol CMFallDetectionDelegate <NSObject>
@optional
- (void)fallDetectionManager:(nonnull CMFallDetectionManager *)fallDetectionManager didDetectEvent:(nonnull CMFallDetectionEvent *)event completionHandler:(void (^ _Nonnull)(void))handler;
- (void)fallDetectionManagerDidChangeAuthorization:(nonnull CMFallDetectionManager *)fallDetectionManager;
@end

#ifdef __cplusplus
}
#endif
