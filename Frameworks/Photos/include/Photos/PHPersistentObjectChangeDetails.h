#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

@class PHObject;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13), ios(16), tvos(16))
@interface PHPersistentObjectChangeDetails : NSObject
@property (readonly, nonatomic) PHObjectType objectType;
@property (readonly, nonatomic, strong) NSSet<NSString *> * _Nonnull insertedLocalIdentifiers;
@property (readonly, nonatomic, strong) NSSet<NSString *> * _Nonnull updatedLocalIdentifiers;
@property (readonly, nonatomic, strong) NSSet<NSString *> * _Nonnull deletedLocalIdentifiers;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
