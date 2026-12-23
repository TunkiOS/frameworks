#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CloudKit/CKDatabase.h>
#import <CloudKit/CKDefines.h>
#import <CloudKit/CKOperation.h>

@class CKRecordID;
@class CKUserIdentity;
@class CKShareParticipant;
@class CKShare;
@class CKShareMetadata;

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for the user as the owner of a zone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKCurrentUserDefaultName API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
/// The older name of the same.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKOwnerDefaultName API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0));

/// Where a program's data is in the cloud.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKContainer : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The container that goes with the program's identifier.
+ (nonnull CKContainer *)defaultContainer;
/// The container with an identifier.
+ (nonnull CKContainer *)containerWithIdentifier:(nonnull NSString *)containerIdentifier;
/// The container's identifier.
@property (readonly, copy, nonatomic, nullable) NSString *containerIdentifier;
/// Starts an operation, on a queue of the container's.
- (void)addOperation:(nonnull CKOperation *)operation;
@end

/// The three databases of a container.
@interface CKContainer(Database)
/// What only the user can see.
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull privateCloudDatabase;
/// What everyone who has the program can see.
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull publicCloudDatabase;
/// What others share with the user.
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull sharedCloudDatabase API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
/// One of the three.
- (nonnull CKDatabase *)databaseWithDatabaseScope:(CKDatabaseScope)databaseScope API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
@end

enum __attribute__((enum_extensibility(open))) CKAccountStatus : NSInteger;
typedef enum CKAccountStatus CKAccountStatus;

/// Whether the user has an account that can be used.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKAccountStatus : NSInteger {
    /// It isn't known.
    CKAccountStatusCouldNotDetermine = 0,
    /// They have.
    CKAccountStatusAvailable = 1,
    /// They have, but may not use it.
    CKAccountStatusRestricted = 2,
    /// They haven't.
    CKAccountStatusNoAccount = 3,
    /// They have, but it can't be used now.
    CKAccountStatusTemporarilyUnavailable API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 4
};
/// The user has signed in or out, or something else about the account is different.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKAccountChangedNotification API_AVAILABLE(macos(10.11), ios(9.0), watchos(3.0));

/// The user's account.
@interface CKContainer(AccountStatus)
/// Finds whether the user has an account that can be used.
- (void)accountStatusWithCompletionHandler:(nonnull void (^)(CKAccountStatus, NSError * _Nullable))completionHandler;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKApplicationPermissions : NSUInteger;
typedef enum CKApplicationPermissions CKApplicationPermissions;

/// What to ask the user for.
enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKApplicationPermissions : NSUInteger {
    /// That others who use the program can find them.
    CKApplicationPermissionUserDiscoverability API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0)) = 1 << 0
};
enum __attribute__((enum_extensibility(open))) CKApplicationPermissionStatus : NSInteger;
typedef enum CKApplicationPermissionStatus CKApplicationPermissionStatus;

/// Whether the user allows it.
enum API_DEPRECATED("No longer supported.", macos(10.10, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0)) CKApplicationPermissionStatus : NSInteger {
    /// They haven't been asked.
    CKApplicationPermissionStatusInitialState = 0,
    /// They couldn't be asked.
    CKApplicationPermissionStatusCouldNotComplete = 1,
    /// They said no.
    CKApplicationPermissionStatusDenied = 2,
    /// They said yes.
    CKApplicationPermissionStatusGranted = 3
};
/// Gets whether the user allows something.
typedef void (^CKApplicationPermissionBlock)(CKApplicationPermissionStatus, NSError * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));

/// What the user allows.
@interface CKContainer(ApplicationPermission)
/// Finds whether the user allows something.
- (void)statusForApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler __attribute__((swift_async_name("applicationPermissionStatus(for:)"))) API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));
/// Asks the user, unless that was done before.
- (void)requestApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));
@end

/// The user and people they know.
@interface CKContainer(UserRecords)
/// Finds the identifier of the user's record.
- (void)fetchUserRecordIDWithCompletionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("userRecordID()")));
/// Finds those of the user's contacts who use the program.
- (void)discoverAllIdentitiesWithCompletionHandler:(nonnull void (^)(NSArray<CKUserIdentity *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos) __attribute__((swift_async(swift_private, 1)));
/// Finds who has an email address.
- (void)discoverUserIdentityWithEmailAddress:(nonnull NSString *)email completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
/// Finds who has a phone number.
- (void)discoverUserIdentityWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
/// Finds who a user's record belongs to.
- (void)discoverUserIdentityWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
@end

/// Shares.
@interface CKContainer(Sharing)
/// Finds someone to share with by their email address.
- (void)fetchShareParticipantWithEmailAddress:(nonnull NSString *)emailAddress completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
/// Finds someone to share with by their phone number.
- (void)fetchShareParticipantWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
/// Finds someone to share with by their record.
- (void)fetchShareParticipantWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
/// Finds what a link shares.
- (void)fetchShareMetadataWithURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(CKShareMetadata * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
/// Joins a share.
- (void)acceptShareMetadata:(nonnull CKShareMetadata *)metadata completionHandler:(nonnull void (^)(CKShare * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
@end

/// Operations that go on after the program ends.
@interface CKContainer(CKLongLivedOperations)
/// Finds the identifiers of those that go on.
- (void)fetchAllLongLivedOperationIDsWithCompletionHandler:(nonnull void (^)(NSArray<CKOperationID> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(9.3), tvos(9.2), watchos(3.0)) __attribute__((swift_async(swift_private, 1)));
/// Finds one of them, to be started again for its results.
- (void)fetchLongLivedOperationWithID:(nonnull CKOperationID)operationID completionHandler:(nonnull void (^)(CKOperation * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(9.3), tvos(9.2), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
