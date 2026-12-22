#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKLocationSortDescriptor : NSSortDescriptor <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithKey:(nonnull NSString *)key relativeLocation:(nonnull CLLocation *)relativeLocation __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) CLLocation * _Nonnull relativeLocation;
@end

#ifdef __cplusplus
}
#endif
