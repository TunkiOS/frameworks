#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

@class PHPersistentChangeToken;
@class PHPersistentObjectChangeDetails;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13), ios(16), tvos(16))
@interface PHPersistentChange : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) PHPersistentChangeToken * _Nonnull changeToken;
- (nullable PHPersistentObjectChangeDetails *)changeDetailsForObjectType:(PHObjectType)objectType error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
