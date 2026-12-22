#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRAccessGrant.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceTypeRevision.h>
#import <Matter/MTRServerCluster.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRServerEndpoint : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithEndpointID:(nonnull NSNumber *)endpointID deviceTypes:(nonnull NSArray<MTRDeviceTypeRevision *> *)deviceTypes;
- (void)addAccessGrant:(nonnull MTRAccessGrant *)accessGrant;
- (void)removeAccessGrant:(nonnull MTRAccessGrant *)accessGrant;
- (BOOL)addServerCluster:(nonnull MTRServerCluster *)serverCluster;
@property (readonly, copy, atomic) NSNumber * _Nonnull endpointID;
@property (readonly, copy, atomic) NSArray<MTRDeviceTypeRevision *> * _Nonnull deviceTypes;
@property (readonly, copy, atomic) NSArray<MTRAccessGrant *> * _Nonnull accessGrants;
@property (readonly, copy, atomic) NSArray<MTRServerCluster *> * _Nonnull serverClusters;
@end

#ifdef __cplusplus
}
#endif
