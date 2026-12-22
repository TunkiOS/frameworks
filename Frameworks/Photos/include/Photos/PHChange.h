#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHFetchResult.h>

@class PHObject;
@class PHObjectChangeDetails<ObjectType : PHObject *>;
@class PHFetchResultChangeDetails<ObjectType : PHObject *>;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHChange : NSObject
- (nullable PHObjectChangeDetails *)changeDetailsForObject:(nonnull PHObject *)object API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (nullable PHFetchResultChangeDetails *)changeDetailsForFetchResult:(nonnull PHFetchResult *)object API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHObjectChangeDetails<ObjectType : PHObject *> : NSObject
@property (readonly, atomic, strong) ObjectType _Nonnull objectBeforeChanges;
@property (readonly, atomic, strong, nullable) ObjectType objectAfterChanges;
@property (readonly, atomic) BOOL assetContentChanged;
@property (readonly, atomic) BOOL objectWasDeleted;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHFetchResultChangeDetails<ObjectType : PHObject *> : NSObject
@property (readonly, atomic, strong) PHFetchResult<ObjectType> * _Nonnull fetchResultBeforeChanges;
@property (readonly, atomic, strong) PHFetchResult<ObjectType> * _Nonnull fetchResultAfterChanges;
@property (readonly, assign, atomic) BOOL hasIncrementalChanges;
@property (readonly, atomic, strong, nullable) NSIndexSet *removedIndexes;
@property (readonly, atomic, strong) NSArray<ObjectType> * _Nonnull removedObjects;
@property (readonly, atomic, strong, nullable) NSIndexSet *insertedIndexes;
@property (readonly, atomic, strong) NSArray<ObjectType> * _Nonnull insertedObjects;
@property (readonly, atomic, strong, nullable) NSIndexSet *changedIndexes;
@property (readonly, atomic, strong) NSArray<ObjectType> * _Nonnull changedObjects;
- (void)enumerateMovesWithBlock:(nonnull void (^)(NSUInteger, NSUInteger))handler __attribute__((swift_async(none))) API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@property (readonly, assign, atomic) BOOL hasMoves;
+ (nonnull instancetype)changeDetailsFromFetchResult:(nonnull PHFetchResult<ObjectType> *)fromResult toFetchResult:(nonnull PHFetchResult<ObjectType> *)toResult changedObjects:(nonnull NSArray<ObjectType> *)changedObjects API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
