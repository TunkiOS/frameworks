#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHFetchResult<__covariant ObjectType> : NSObject <NSCopying, NSFastEnumeration>
@property (readonly) NSUInteger count;
- (nonnull ObjectType)objectAtIndex:(NSUInteger)index API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (nonnull ObjectType)objectAtIndexedSubscript:(NSUInteger)idx API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (BOOL)containsObject:(nonnull ObjectType)anObject API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (NSUInteger)indexOfObject:(nonnull ObjectType)anObject API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (NSUInteger)indexOfObject:(nonnull ObjectType)anObject inRange:(NSRange)range API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@property (readonly, nonatomic, nullable) ObjectType firstObject;
@property (readonly, nonatomic, nullable) ObjectType lastObject;
- (nonnull NSArray<ObjectType> *)objectsAtIndexes:(nonnull NSIndexSet *)indexes API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)enumerateObjectsUsingBlock:(nonnull void (^)(ObjectType _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)enumerateObjectsWithOptions:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(ObjectType _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (void)enumerateObjectsAtIndexes:(nonnull NSIndexSet *)s options:(NSEnumerationOptions)opts usingBlock:(nonnull void (^)(ObjectType _Nonnull __strong, NSUInteger, BOOL * _Nonnull))block API_AVAILABLE(macos(10.13), ios(8), tvos(10));
- (NSUInteger)countOfAssetsWithMediaType:(PHAssetMediaType)mediaType API_AVAILABLE(macos(10.13), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
