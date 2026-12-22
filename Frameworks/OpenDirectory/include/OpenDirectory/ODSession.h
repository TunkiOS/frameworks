#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>
#import <objc/NSObject.h>

@class SFAuthorization;
@class NSDictionary<__covariant KeyType, __covariant ObjectType>;
@class NSError;
@class NSArray<__covariant ObjectType>;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const ODSessionProxyAddress API_AVAILABLE(macos(10.6));
extern NSString *const ODSessionProxyPort API_AVAILABLE(macos(10.6));
extern NSString *const ODSessionProxyUsername API_AVAILABLE(macos(10.6));
extern NSString *const ODSessionProxyPassword API_AVAILABLE(macos(10.6));
@class ODConfiguration;

@interface ODSession : NSObject {
@private
    void *_internal;
}
+ (ODSession *)defaultSession API_AVAILABLE(macos(10.6));
+ (instancetype)sessionWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (instancetype)initWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError API_AVAILABLE(macos(10.6));
- (NSArray *)nodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
@property (readonly, copy) NSArray *configurationTemplateNames API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSArray *mappingTemplateNames API_AVAILABLE(macos(10.9));
- (SFAuthorization *)configurationAuthorizationAllowingUserInteraction:(BOOL)allowInteraction error:(NSError * *)error API_AVAILABLE(macos(10.9));
- (ODConfiguration *)configurationForNodename:(NSString *)nodename API_AVAILABLE(macos(10.9));
- (BOOL)addConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
- (BOOL)deleteConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
- (BOOL)deleteConfigurationWithNodename:(NSString *)nodename authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
