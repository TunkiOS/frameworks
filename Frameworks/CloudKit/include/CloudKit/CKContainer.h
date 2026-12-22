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

__attribute__((visibility("default"))) extern NSString *const _Nonnull CKCurrentUserDefaultName API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKOwnerDefaultName API_DEPRECATED("No longer supported.", macos(10.10, 10.12), ios(8.0, 10.0), tvos(9.0, 10.0), watchos(3.0, 3.0));

API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0))
@interface CKContainer : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull CKContainer *)defaultContainer;
+ (nonnull CKContainer *)containerWithIdentifier:(nonnull NSString *)containerIdentifier;
@property (readonly, copy, nonatomic, nullable) NSString *containerIdentifier;
- (void)addOperation:(nonnull CKOperation *)operation;
@end

@interface CKContainer(Database)
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull privateCloudDatabase;
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull publicCloudDatabase;
@property (readonly, nonatomic, strong) CKDatabase * _Nonnull sharedCloudDatabase API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
- (nonnull CKDatabase *)databaseWithDatabaseScope:(CKDatabaseScope)databaseScope API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0));
@end

enum __attribute__((enum_extensibility(open))) CKAccountStatus : NSInteger;
typedef enum CKAccountStatus CKAccountStatus;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKAccountStatus : NSInteger {
    CKAccountStatusCouldNotDetermine = 0,
    CKAccountStatusAvailable = 1,
    CKAccountStatusRestricted = 2,
    CKAccountStatusNoAccount = 3,
    CKAccountStatusTemporarilyUnavailable API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0)) = 4
};
__attribute__((visibility("default"))) extern NSString *const _Nonnull CKAccountChangedNotification API_AVAILABLE(macos(10.11), ios(9.0), watchos(3.0));

@interface CKContainer(AccountStatus)
- (void)accountStatusWithCompletionHandler:(nonnull void (^)(CKAccountStatus, NSError * _Nullable))completionHandler;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CKApplicationPermissions : NSUInteger;
typedef enum CKApplicationPermissions CKApplicationPermissions;

enum API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) CKApplicationPermissions : NSUInteger {
    CKApplicationPermissionUserDiscoverability API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0)) = 1 << 0
};
enum __attribute__((enum_extensibility(open))) CKApplicationPermissionStatus : NSInteger;
typedef enum CKApplicationPermissionStatus CKApplicationPermissionStatus;

enum API_DEPRECATED("No longer supported.", macos(10.10, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0)) CKApplicationPermissionStatus : NSInteger {
    CKApplicationPermissionStatusInitialState = 0,
    CKApplicationPermissionStatusCouldNotComplete = 1,
    CKApplicationPermissionStatusDenied = 2,
    CKApplicationPermissionStatusGranted = 3
};
typedef void (^CKApplicationPermissionBlock)(CKApplicationPermissionStatus, NSError * _Nullable) API_DEPRECATED("No longer supported.", macos(10.10, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));

@interface CKContainer(ApplicationPermission)
- (void)statusForApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler __attribute__((swift_async_name("applicationPermissionStatus(for:)"))) API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));
- (void)requestApplicationPermission:(CKApplicationPermissions)applicationPermission completionHandler:(nonnull CKApplicationPermissionBlock)completionHandler API_DEPRECATED("No longer supported.", macos(10.0, 14.0), ios(8.0, 17.0), tvos(9.0, 17.0), watchos(3.0, 10.0));
@end

@interface CKContainer(UserRecords)
- (void)fetchUserRecordIDWithCompletionHandler:(nonnull void (^)(CKRecordID * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_async_name("userRecordID()")));
- (void)discoverAllIdentitiesWithCompletionHandler:(nonnull void (^)(NSArray<CKUserIdentity *> * _Nullable __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), watchos(3.0, 10.0)) API_UNAVAILABLE(tvos) __attribute__((swift_async(swift_private, 1)));
- (void)discoverUserIdentityWithEmailAddress:(nonnull NSString *)email completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
- (void)discoverUserIdentityWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
- (void)discoverUserIdentityWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKUserIdentity * _Nullable_result __strong, NSError * _Nullable))completionHandler API_DEPRECATED("No longer supported.", macos(10.12, 14.0), ios(10.0, 17.0), tvos(10.0, 17.0), watchos(3.0, 10.0)) __attribute__((swift_async(swift_private, 2)));
@end

@interface CKContainer(Sharing)
- (void)fetchShareParticipantWithEmailAddress:(nonnull NSString *)emailAddress completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
- (void)fetchShareParticipantWithPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
- (void)fetchShareParticipantWithUserRecordID:(nonnull CKRecordID *)userRecordID completionHandler:(nonnull void (^)(CKShareParticipant * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
- (void)fetchShareMetadataWithURL:(nonnull NSURL *)url completionHandler:(nonnull void (^)(CKShareMetadata * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
- (void)acceptShareMetadata:(nonnull CKShareMetadata *)metadata completionHandler:(nonnull void (^)(CKShare * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
@end

@interface CKContainer(CKLongLivedOperations)
- (void)fetchAllLongLivedOperationIDsWithCompletionHandler:(nonnull void (^)(NSArray<CKOperationID> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(9.3), tvos(9.2), watchos(3.0)) __attribute__((swift_async(swift_private, 1)));
- (void)fetchLongLivedOperationWithID:(nonnull CKOperationID)operationID completionHandler:(nonnull void (^)(CKOperation * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.12), ios(9.3), tvos(9.2), watchos(3.0)) __attribute__((swift_async(swift_private, 2)));
@end

#ifdef __cplusplus
}
#endif
