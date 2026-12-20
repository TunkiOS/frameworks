#import <Foundation/Foundation.h>

NSString *const LAErrorDomain = @"com.apple.LocalAuthentication";

#import <LocalAuthentication/LAContext.h>

// Five minutes, as the documentation states the longest reuse interval.
const NSTimeInterval LATouchIDAuthenticationMaximumAllowableReuseDuration = 5 * 60;
