#pragma once
#include <os/availability.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSObjCRuntime.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos)
@protocol AUCustomViewPersistentData
@property (assign, nonatomic, nullable) NSDictionary<NSString *,id> *customViewPersistentData;
@end

#ifdef __cplusplus
}
#endif
