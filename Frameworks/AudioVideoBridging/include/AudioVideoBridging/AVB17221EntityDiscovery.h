#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class AVB17221Entity;
@class AVBInterface;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos)
@interface AVB17221EntityDiscovery : NSObject
@property (copy) NSString * _Nonnull interfaceName;
@property (readonly, weak, nullable) AVBInterface *interface;
@property (weak, nullable) id<AVB17221EntityDiscoveryDelegate> discoveryDelegate;
- (nonnull instancetype)initWithInterfaceName:(nonnull NSString *)anInterfaceName;
- (void)primeIterators;
- (BOOL)discoverEntities;
- (BOOL)discoverEntity:(uint64_t)entityID;
- (BOOL)addLocalEntity:(nonnull AVB17221Entity *)anEntity error:(NSError * _Nullable * _Nullable)error;
- (BOOL)removeLocalEntity:(uint64_t)guid error:(NSError * _Nullable * _Nullable)error;
- (BOOL)changeEntityWithEntityID:(uint64_t)entityID toNewGPTPGrandmasterID:(uint64_t)gPTPGrandmasterID error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos);
@end

#ifdef __cplusplus
}
#endif
