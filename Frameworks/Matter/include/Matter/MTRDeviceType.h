#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2))
@interface MTRDeviceType : NSObject
+ (nullable MTRDeviceType *)deviceTypeForID:(nonnull NSNumber *)deviceTypeID;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull id;
@property (readonly, retain, nonatomic) NSString * _Nonnull name;
@property (readonly, assign, nonatomic) BOOL isUtility;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4))
@interface MTRDeviceType() <NSCopying>
@end

#ifdef __cplusplus
}
#endif
