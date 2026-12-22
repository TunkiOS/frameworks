#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSObject.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSActivityItem : CLSObject
@property (copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
