#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRBaseClusters.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRAccessGrant : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable MTRAccessGrant *)accessGrantForNodeID:(nonnull NSNumber *)nodeID privilege:(MTRAccessControlEntryPrivilege)privilege;
+ (nullable MTRAccessGrant *)accessGrantForCASEAuthenticatedTag:(nonnull NSNumber *)caseAuthenticatedTag privilege:(MTRAccessControlEntryPrivilege)privilege;
+ (nullable MTRAccessGrant *)accessGrantForGroupID:(nonnull NSNumber *)groupID privilege:(MTRAccessControlEntryPrivilege)privilege;
+ (nonnull MTRAccessGrant *)accessGrantForAllNodesWithPrivilege:(MTRAccessControlEntryPrivilege)privilege;
@property (readonly, copy, nonatomic, nullable) NSNumber *subjectID;
@property (readonly, assign, nonatomic) MTRAccessControlEntryPrivilege grantedPrivilege;
@property (readonly, assign, nonatomic) MTRAccessControlEntryAuthMode authenticationMode;
@end

#ifdef __cplusplus
}
#endif
