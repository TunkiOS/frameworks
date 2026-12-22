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

/// What has happened.
enum CKSyncEngineEventType : NSInteger {
    /// There is a new state to keep.
    CKSyncEngineEventTypeStateUpdate,
    /// The user has signed in or out.
    CKSyncEngineEventTypeAccountChange,
    /// Zones that have changed were fetched.
    CKSyncEngineEventTypeFetchedDatabaseChanges,
    /// Records that have changed were fetched.
    CKSyncEngineEventTypeFetchedRecordZoneChanges,
    /// Zones were sent.
    CKSyncEngineEventTypeSentDatabaseChanges,
    /// Records were sent.
    CKSyncEngineEventTypeSentRecordZoneChanges,
    /// Fetching is about to start.
    CKSyncEngineEventTypeWillFetchChanges,
    /// Fetching a zone is about to start.
    CKSyncEngineEventTypeWillFetchRecordZoneChanges,
    /// Fetching a zone has ended.
    CKSyncEngineEventTypeDidFetchRecordZoneChanges,
    /// Fetching has ended.
    CKSyncEngineEventTypeDidFetchChanges,
    /// Sending is about to start.
    CKSyncEngineEventTypeWillSendChanges,
    /// Sending has ended.
    CKSyncEngineEventTypeDidSendChanges
};

/// Something that has happened. The subclasses are the kinds.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private))
@interface CKSyncEngineEvent : NSObject
/// What it is.
@property (readonly, assign) CKSyncEngineEventType type;
/// The event as one about a new state.
@property (readonly, nonatomic, strong) CKSyncEngineStateUpdateEvent * _Nonnull stateUpdateEvent;
/// The event as one about the account.
@property (readonly, nonatomic, strong) CKSyncEngineAccountChangeEvent * _Nonnull accountChangeEvent;
/// The event as one before fetching.
@property (readonly, nonatomic, strong) CKSyncEngineWillFetchChangesEvent * _Nonnull willFetchChangesEvent;
/// The event as one about fetched zones.
@property (readonly, nonatomic, strong) CKSyncEngineFetchedDatabaseChangesEvent * _Nonnull fetchedDatabaseChangesEvent;
/// The event as one after fetching.
@property (readonly, nonatomic, strong) CKSyncEngineDidFetchChangesEvent * _Nonnull didFetchChangesEvent;
/// The event as one before fetching a zone.
@property (readonly, nonatomic, strong) CKSyncEngineWillFetchRecordZoneChangesEvent * _Nonnull willFetchRecordZoneChangesEvent;
/// The event as one about fetched records.
@property (readonly, nonatomic, strong) CKSyncEngineFetchedRecordZoneChangesEvent * _Nonnull fetchedRecordZoneChangesEvent;
/// The event as one after fetching a zone.
@property (readonly, nonatomic, strong) CKSyncEngineDidFetchRecordZoneChangesEvent * _Nonnull didFetchRecordZoneChangesEvent;
/// The event as one before sending.
@property (readonly, nonatomic, strong) CKSyncEngineWillSendChangesEvent * _Nonnull willSendChangesEvent;
/// The event as one about sent zones.
@property (readonly, nonatomic, strong) CKSyncEngineSentDatabaseChangesEvent * _Nonnull sentDatabaseChangesEvent;
/// The event as one about sent records.
@property (readonly, nonatomic, strong) CKSyncEngineSentRecordZoneChangesEvent * _Nonnull sentRecordZoneChangesEvent;
/// The event as one after sending.
@property (readonly, nonatomic, strong) CKSyncEngineDidSendChangesEvent * _Nonnull didSendChangesEvent;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

/// There is a new state to keep.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineStateUpdateEvent : CKSyncEngineEvent
/// The state.
@property (readonly, copy, nonatomic) CKSyncEngineStateSerialization * _Nonnull stateSerialization;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineAccountChangeType : NSInteger;
typedef enum CKSyncEngineAccountChangeType CKSyncEngineAccountChangeType API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

/// What happened to the account.
enum CKSyncEngineAccountChangeType : NSInteger {
    /// The user has signed in.
    CKSyncEngineAccountChangeTypeSignIn,
    /// The user has signed out.
    CKSyncEngineAccountChangeTypeSignOut,
    /// Another user has signed in.
    CKSyncEngineAccountChangeTypeSwitchAccounts
};

/// The user has signed in or out.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineAccountChangeEvent : CKSyncEngineEvent
/// Which of these.
@property (readonly, assign, nonatomic) CKSyncEngineAccountChangeType changeType;
/// Who was signed in.
@property (readonly, copy, nonatomic, nullable) CKRecordID *previousUser;
/// Who is signed in now.
@property (readonly, copy, nonatomic, nullable) CKRecordID *currentUser;
@end

/// Zones that have changed were fetched.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedDatabaseChangesEvent : CKSyncEngineEvent
/// The zones that are new or different.
@property (readonly, copy, nonatomic) NSArray<CKRecordZone *> * _Nonnull modifications;
/// The zones that are gone.
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFetchedZoneDeletion *> * _Nonnull deletions;
@end

/// Records that have changed were fetched.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedRecordZoneChangesEvent : CKSyncEngineEvent
/// The records that are new or different.
@property (readonly, copy, nonatomic) NSArray<CKRecord *> * _Nonnull modifications;
/// The records that are gone.
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFetchedRecordDeletion *> * _Nonnull deletions;
@end

/// Zones were sent.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSentDatabaseChangesEvent : CKSyncEngineEvent
/// The zones that were saved.
@property (readonly, copy, nonatomic) NSArray<CKRecordZone *> * _Nonnull savedZones;
/// The zones that couldn't be saved.
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFailedZoneSave *> * _Nonnull failedZoneSaves;
/// The zones that were deleted.
@property (readonly, copy, nonatomic) NSArray<CKRecordZoneID *> * _Nonnull deletedZoneIDs;
/// The errors of zones that couldn't be deleted.
@property (readonly, copy, nonatomic) NSDictionary<CKRecordZoneID *,NSError *> * _Nonnull failedZoneDeletes;
@end

/// Records were sent.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineSentRecordZoneChangesEvent : CKSyncEngineEvent
/// The records that were saved.
@property (readonly, copy, nonatomic) NSArray<CKRecord *> * _Nonnull savedRecords;
/// The records that couldn't be saved.
@property (readonly, copy, nonatomic) NSArray<CKSyncEngineFailedRecordSave *> * _Nonnull failedRecordSaves;
/// The records that were deleted.
@property (readonly, copy, nonatomic) NSArray<CKRecordID *> * _Nonnull deletedRecordIDs;
/// The errors of records that couldn't be deleted.
@property (readonly, copy, nonatomic) NSDictionary<CKRecordID *,NSError *> * _Nonnull failedRecordDeletes;
@end

/// Fetching is about to start.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillFetchChangesEvent : CKSyncEngineEvent
/// Why this is done, and how.
@property (readonly, nonatomic, strong) CKSyncEngineFetchChangesContext * _Nonnull context API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@end

/// Fetching a zone is about to start.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillFetchRecordZoneChangesEvent : CKSyncEngineEvent
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
@end

/// Fetching a zone has ended.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidFetchRecordZoneChangesEvent : CKSyncEngineEvent
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
/// Why it failed, or nil.
@property (readonly, copy, nonatomic, nullable) NSError *error;
@end

/// Fetching has ended.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidFetchChangesEvent : CKSyncEngineEvent
/// Why this is done, and how.
@property (readonly, nonatomic, strong) CKSyncEngineFetchChangesContext * _Nonnull context API_AVAILABLE(ios(17.2), macCatalyst(17.2), macos(14.2), tvos(17.2), watchos(10.2));
@end

/// Sending is about to start.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineWillSendChangesEvent : CKSyncEngineEvent
/// Why this is done, and how.
@property (readonly, nonatomic, strong) CKSyncEngineSendChangesContext * _Nonnull context;
@end

/// Sending has ended.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineDidSendChangesEvent : CKSyncEngineEvent
/// Why this is done, and how.
@property (readonly, nonatomic, strong) CKSyncEngineSendChangesContext * _Nonnull context;
@end

/// A record that is gone.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedRecordDeletion : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The record.
@property (readonly, copy, nonatomic) CKRecordID * _Nonnull recordID;
/// The type it had.
@property (readonly, copy, nonatomic) CKRecordType _Nonnull recordType;
@end

enum __attribute__((enum_extensibility(open))) CKSyncEngineZoneDeletionReason : NSInteger;
typedef enum CKSyncEngineZoneDeletionReason CKSyncEngineZoneDeletionReason API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private));

/// Why a zone is gone.
enum CKSyncEngineZoneDeletionReason : NSInteger {
    /// A program deleted it.
    CKSyncEngineZoneDeletionReasonDeleted,
    /// The user deleted it in the settings.
    CKSyncEngineZoneDeletionReasonPurged,
    /// The user has reset their encrypted data.
    CKSyncEngineZoneDeletionReasonEncryptedDataReset
};

/// A zone that is gone.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFetchedZoneDeletion : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The zone.
@property (readonly, copy, nonatomic) CKRecordZoneID * _Nonnull zoneID;
/// Why.
@property (readonly, assign, nonatomic) CKSyncEngineZoneDeletionReason reason;
@end

/// A record that couldn't be saved.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFailedRecordSave : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The record.
@property (readonly, nonatomic, strong) CKRecord * _Nonnull record;
/// Why.
@property (readonly, nonatomic, strong) NSError * _Nonnull error;
@end

/// A zone that couldn't be saved.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0)) __attribute__((swift_private)) __attribute__((objc_subclassing_restricted))
@interface CKSyncEngineFailedZoneSave : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The zone.
@property (readonly, nonatomic, strong) CKRecordZone * _Nonnull recordZone;
/// Why.
@property (readonly, nonatomic, strong) NSError * _Nonnull error;
@end

#ifdef __cplusplus
}
#endif
