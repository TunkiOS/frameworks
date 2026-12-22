#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Foundation/NSUserActivity.h>

@interface NSUserActivity(CLSDeepLinks)
@property (readonly, assign, nonatomic) BOOL isClassKitDeepLink API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, strong, nullable) NSArray<NSString *> *contextIdentifierPath API_AVAILABLE(ios(11.3), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@end
