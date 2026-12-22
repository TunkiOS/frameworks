#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRAccessGrant.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRServerAttribute.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRServerCluster : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithClusterID:(nonnull NSNumber *)clusterID revision:(nonnull NSNumber *)revision;
- (void)addAccessGrant:(nonnull MTRAccessGrant *)accessGrant;
- (void)removeAccessGrant:(nonnull MTRAccessGrant *)accessGrant;
- (BOOL)addAttribute:(nonnull MTRServerAttribute *)attribute;
+ (nonnull MTRServerCluster *)newDescriptorCluster;
@property (readonly, copy, atomic) NSNumber * _Nonnull clusterID;
@property (readonly, copy, atomic) NSNumber * _Nonnull clusterRevision;
@property (readonly, copy, atomic) NSArray<MTRAccessGrant *> * _Nonnull accessGrants;
@property (readonly, copy, atomic) NSArray<MTRServerAttribute *> * _Nonnull attributes;
@end

#ifdef __cplusplus
}
#endif
