#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INFocusStatus.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INFocusStatusAuthorizationStatus : NSInteger;
typedef enum INFocusStatusAuthorizationStatus INFocusStatusAuthorizationStatus;

enum API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos) INFocusStatusAuthorizationStatus : NSInteger {
    INFocusStatusAuthorizationStatusNotDetermined = 0,
    INFocusStatusAuthorizationStatusRestricted,
    INFocusStatusAuthorizationStatusDenied,
    INFocusStatusAuthorizationStatusAuthorized
};

API_AVAILABLE(ios(15.0), macos(12.0), watchos(8.0)) API_UNAVAILABLE(tvos)
@interface INFocusStatusCenter : NSObject
@property (readonly, nonatomic, strong, class) INFocusStatusCenter * _Nonnull defaultCenter;
@property (readonly, nonatomic) INFocusStatus * _Nonnull focusStatus;
@property (readonly, nonatomic) INFocusStatusAuthorizationStatus authorizationStatus;
- (void)requestAuthorizationWithCompletionHandler:(void (^ _Nullable)(INFocusStatusAuthorizationStatus))completionHandler;
@end

#ifdef __cplusplus
}
#endif
