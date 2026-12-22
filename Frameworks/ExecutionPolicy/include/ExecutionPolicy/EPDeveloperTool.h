#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EPDeveloperToolStatus : NSInteger;
typedef enum EPDeveloperToolStatus EPDeveloperToolStatus;

enum API_AVAILABLE(macos(10.15)) EPDeveloperToolStatus : NSInteger {
    EPDeveloperToolStatusNotDetermined = 0,
    EPDeveloperToolStatusRestricted,
    EPDeveloperToolStatusDenied,
    EPDeveloperToolStatusAuthorized
};

API_AVAILABLE(macos(10.15), macCatalyst(13.0))
@interface EPDeveloperTool : NSObject
- (nonnull instancetype)init;
@property (readonly) EPDeveloperToolStatus authorizationStatus;
- (void)requestDeveloperToolAccessWithCompletionHandler:(nonnull void (^)(BOOL))handler;
@end

#ifdef __cplusplus
}
#endif
