#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKRecord.h>

@class CKRecordZone;
@class CKRecordZoneID;
@class CKSyncEngineAccountChangeEvent;
@class CKSyncEngineDidFetchChangesEvent;
@class CKSyncEngineDidFetchRecordZoneChangesEvent;
@class CKSyncEngineDidSendChangesEvent;
@class CKSyncEngineFetchedDatabaseChangesEvent;
@class CKSyncEngineFetchedRecordDeletion;
@class CKSyncEngineFetchedRecordZoneChangesEvent;
@class CKSyncEngineSentDatabaseChangesEvent;
@class CKSyncEngineSentRecordZoneChangesEvent;
@class CKSyncEngineStateUpdateEvent;
@class CKSyncEngineWillFetchChangesEvent;
@class CKSyncEngineWillFetchRecordZoneChangesEvent;
@class CKSyncEngineWillSendChangesEvent;
@class CKSyncEngineFailedRecordSave;
@class CKSyncEngineFailedZoneSave;
@class CKSyncEngineFetchChangesContext;
@class CKSyncEngineFetchedZoneDeletion;
@class CKSyncEngineSendChangesContext;
@class CKSyncEngineStateSerialization;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CKSyncEngineEventType : NSInteger;
typedef enum CKSyncEngineEventType CKSyncEngineEventType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEngineEventType : NSInteger {
    CKSyncEngineEventTypeStateUpdate,
    CKSyncEngineEventTypeAccountChange,
    CKSyncEngineEventTypeFetchedDatabaseChanges,
    CKSyncEngineEventTypeFetchedRecordZoneChanges,
    CKSyncEngineEventTypeSentDatabaseChanges,
    CKSyncEngineEventTypeSentRecordZoneChanges,
    CKSyncEngineEventTypeWillFetchChanges,
    CKSyncEngineEventTypeWillFetchRecordZoneChanges,
    CKSyncEngineEventTypeDidFetchRecordZoneChanges,
    CKSyncEngineEventTypeDidFetchChanges,
    CKSyncEngineEventTypeWillSendChanges,
    CKSyncEngineEventTypeDidSendChanges
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private))
@interface CKSyncEngineEvent : NSObject
@property (readonly, assign) CKSyncEngineEventType type;
@property (readonly, nonatomic, strong) CKSyncEngineStateUpdateEvent * _Nonnull stateUpdateEvent;
@property (readonly, nonatomic, strong) CKSyncEngineAccountChangeEvent * _Nonnull accountChangeEvent;
@property (readonly, nonatomic, strong) CKSyncEngineWillFetchChangesEvent * _Nonnull willFetchChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineFetchedDatabaseChangesEvent * _Nonnull fetchedDatabaseChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineDidFetchChangesEvent * _Nonnull didFetchChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineWillFetchRecordZoneChangesEvent * _Nonnull willFetchRecordZoneChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineFetchedRecordZoneChangesEvent * _Nonnull fetchedRecordZoneChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineDidFetchRecordZoneChangesEvent * _Nonnull didFetchRecordZoneChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineWillSendChangesEvent * _Nonnull willSendChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineSentDatabaseChangesEvent * _Nonnull sentDatabaseChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineSentRecordZoneChangesEvent * _Nonnull sentRecordZoneChangesEvent;
@property (readonly, nonatomic, strong) CKSyncEngineDidSendChangesEvent * _Nonnull didSendChangesEvent;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineStateUpdateEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) CKSyncEngineStateSerialization * _Nonnull stateSerialization;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineAccountChangeType : NSInteger;
typedef enum CKSyncEngineAccountChangeType CKSyncEngineAccountChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEngineAccountChangeType : NSInteger {
    CKSyncEngineAccountChangeTypeSignIn,
    CKSyncEngineAccountChangeTypeSignOut,
    CKSyncEngineAccountChangeTypeSwitchAccounts
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineAccountChangeEvent : CKSyncEngineEvent
@property (readonly, assign, nonatomic) CKSyncEngineAccountChangeType changeType;
@property (readonly, copy, nonatomic, nullable) CKRecordID *previousUser;
@property (readonly, copy, nonatomic, nullable) CKRecordID *currentUser;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedDatabaseChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) NSArray<CKRecordZone *> * _Nonnull modifications;
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFetchedZoneDeletion *> * _Nonnull deletions;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedRecordZoneChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) NSArray<CKRecord *> * _Nonnull modifications;
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFetchedRecordDeletion *> * _Nonnull deletions;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSentDatabaseChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) NSArray<CKRecordZone *> * _Nonnull savedZones;
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFailedZoneSave *> * _Nonnull failedZoneSaves;
@property (readonly, copy, nonatomic) NSArray<CKRecordZoneID *> * _Nonnull deletedZoneIDs;
@property (readonly, copy, nonatomic) NSDictionary<CKRecordZoneID *,NSError *> * _Nonnull failedZoneDeletes;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSentRecordZoneChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) NSArray<CKRecord *> * _Nonnull savedRecords;
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFailedRecordSave *> * _Nonnull failedRecordSaves;
@property (readonly, copy, nonatomic) NSArray<CKRecordID *> * _Nonnull deletedRecordIDs;
@property (readonly, copy, nonatomic) NSDictionary<CKRecordID *,NSError *> * _Nonnull failedRecordDeletes;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillFetchChangesEvent : CKSyncEngineEvent
@property (readonly, nonatomic, strong) CKSyncEngineFetchChangesContext * _Nonnull context API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillFetchRecordZoneChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidFetchRecordZoneChangesEvent : CKSyncEngineEvent
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@property (readonly, copy, nonatomic, nullable) NSError *error;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidFetchChangesEvent : CKSyncEngineEvent
@property (readonly, nonatomic, strong) CKSyncEngineFetchChangesContext * _Nonnull context API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillSendChangesEvent : CKSyncEngineEvent
@property (readonly, nonatomic, strong) CKSyncEngineSendChangesContext * _Nonnull context;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidSendChangesEvent : CKSyncEngineEvent
@property (readonly, nonatomic, strong) CKSyncEngineSendChangesContext * _Nonnull context;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedRecordDeletion : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
@property (readonly, copy, nonatomic) CKRecordType _Nonnull recordType;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineZoneDeletionReason : NSInteger;
typedef enum CKSyncEngineZoneDeletionReason CKSyncEngineZoneDeletionReason API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

enum CKSyncEngineZoneDeletionReason : NSInteger {
    CKSyncEngineZoneDeletionReasonDeleted,
    CKSyncEngineZoneDeletionReasonPurged,
    CKSyncEngineZoneDeletionReasonEncryptedDataReset
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedZoneDeletion : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@property (readonly, assign, nonatomic) CKSyncEngineZoneDeletionReason reason;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFailedRecordSave : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) CKRecord * _Nonnull record;
@property (readonly, nonatomic, strong) NSError * _Nonnull error;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFailedZoneSave : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) CKRecordZone * _Nonnull recordZone;
@property (readonly, nonatomic, strong) NSError * _Nonnull error;
@end

#ifdef __cplusplus
}
#endif
