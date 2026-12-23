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

/// The computer to ask instead of this one.
extern NSString *const ODSessionProxyAddress API_AVAILABLE(macos(10.6));
/// The port of that computer.
extern NSString *const ODSessionProxyPort API_AVAILABLE(macos(10.6));
/// The name to use there.
extern NSString *const ODSessionProxyUsername API_AVAILABLE(macos(10.6));
/// The password to use there.
extern NSString *const ODSessionProxyPassword API_AVAILABLE(macos(10.6));
@class ODConfiguration;

/// A connection to the directories of this computer or of another.
@interface ODSession : NSObject {
@private
    void *_internal;
}
/// The session with this computer.
+ (ODSession *)defaultSession API_AVAILABLE(macos(10.6));
/// Opens a session. The options say which computer to ask.
+ (instancetype)sessionWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// Opens a session. The options say which computer to ask.
- (instancetype)initWithOptions:(NSDictionary *)inOptions error:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The names of all nodes.
- (NSArray *)nodeNamesAndReturnError:(NSError * *)outError API_AVAILABLE(macos(10.6));
/// The templates to start a configuration from.
@property (readonly, copy) NSArray *configurationTemplateNames API_AVAILABLE(macos(10.9));
/// The templates to start mappings from.
@property (readonly, copy) NSArray *mappingTemplateNames API_AVAILABLE(macos(10.9));
/// The right to change configurations, for which the user may be asked.
- (SFAuthorization *)configurationAuthorizationAllowingUserInteraction:(BOOL)allowInteraction error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// How a node is reached.
- (ODConfiguration *)configurationForNodename:(NSString *)nodename API_AVAILABLE(macos(10.9));
/// Adds a node.
- (BOOL)addConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// Removes a node.
- (BOOL)deleteConfiguration:(ODConfiguration *)configuration authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
/// Removes the node with a name.
- (BOOL)deleteConfigurationWithNodename:(NSString *)nodename authorization:(SFAuthorization *)authorization error:(NSError * *)error API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
