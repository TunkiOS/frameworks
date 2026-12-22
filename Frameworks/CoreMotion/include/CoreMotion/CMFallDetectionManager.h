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

/// Tells a program when the user falls.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(macos, ios, tvos)
@interface CMFallDetectionManager : NSObject
/// Whether this device can notice falls.
@property (readonly, getter=isAvailable, nonatomic, class) BOOL available;
/// Whether the user lets the program have this data.
@property (readonly, nonatomic) CMAuthorizationStatus authorizationStatus;
/// Is told of falls.
@property (nonatomic, weak, nullable) id<CMFallDetectionDelegate> delegate;
/// Asks the user, unless that was done before.
- (void)requestAuthorizationWithHandler:(nonnull void (^)(CMAuthorizationStatus))handler;
@end

/// Is told of falls.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(7.2)) API_UNAVAILABLE(ios, macos, tvos)
@protocol CMFallDetectionDelegate <NSObject>
@optional
/// The user fell. The handler must be called at the end.
- (void)fallDetectionManager:(nonnull CMFallDetectionManager *)fallDetectionManager didDetectEvent:(nonnull CMFallDetectionEvent *)event completionHandler:(void (^ _Nonnull)(void))handler;
/// The user changed what the program may know.
- (void)fallDetectionManagerDidChangeAuthorization:(nonnull CMFallDetectionManager *)fallDetectionManager;
@end

#ifdef __cplusplus
}
#endif
