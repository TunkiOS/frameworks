#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SyncServices/ISyncCommon.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface ISyncRecordSnapshot : NSObject
- (NSDictionary *)recordsWithIdentifiers:(NSArray *)recordIds API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)targetIdentifiersForRelationshipName:(NSString *)relationshipName withSourceIdentifier:(NSString *)sourceId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)sourceIdentifiersForRelationshipName:(NSString *)relationshipName withTargetIdentifier:(NSString *)sourceId API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSDictionary *)recordsWithMatchingAttributes:(NSDictionary *)attributes API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

@class ISyncRecordReference;

@interface ISyncRecordSnapshot(ISyncRecordReference)
- (ISyncRecordReference *)recordReferenceForRecordWithIdentifier:(NSString *)identifier API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)recordIdentifierForReference:(ISyncRecordReference *)reference isModified:(BOOL *)pModified API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end

#ifdef __cplusplus
}
#endif
