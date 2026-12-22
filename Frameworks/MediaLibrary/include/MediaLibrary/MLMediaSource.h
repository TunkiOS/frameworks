#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MediaLibrary/MLMediaTypes.h>

@class MLMediaLibrary;
@class MLMediaGroup;
@class MLMediaObject;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.9, 10.15))
@interface MLMediaSource : NSObject
@property (readonly, assign, nullable) MLMediaLibrary *mediaLibrary API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSString * _Nonnull mediaSourceIdentifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, copy) NSDictionary<NSString *,id> * _Nonnull attributes API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@property (readonly, retain, nullable) MLMediaGroup *rootMediaGroup API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
- (nullable MLMediaGroup *)mediaGroupForIdentifier:(nonnull NSString *)mediaGroupIdentifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
- (nonnull NSDictionary<NSString *,MLMediaGroup *> *)mediaGroupsForIdentifiers:(nonnull NSArray<NSString *> *)mediaGroupIdentifiers API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
- (nullable MLMediaObject *)mediaObjectForIdentifier:(nonnull NSString *)mediaObjectIdentifier API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
- (nonnull NSDictionary<NSString *,MLMediaObject *> *)mediaObjectsForIdentifiers:(nonnull NSArray<NSString *> *)mediaObjectIdentifiers API_DEPRECATED("No longer supported.", macos(10.9, 10.15));
@end

#ifdef __cplusplus
}
#endif
