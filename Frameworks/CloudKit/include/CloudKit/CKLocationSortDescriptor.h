#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDefines.h>

@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

/// Puts records in order by how far they are from a place.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKLocationSortDescriptor : NSSortDescriptor <NSSecureCoding>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes an order by a field and a place.
- (nonnull instancetype)initWithKey:(nonnull NSString *)key relativeLocation:(nonnull CLLocation *)relativeLocation __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nonnull instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// The place.
@property (readonly, copy, nonatomic) CLLocation * _Nonnull relativeLocation;
@end

#ifdef __cplusplus
}
#endif
