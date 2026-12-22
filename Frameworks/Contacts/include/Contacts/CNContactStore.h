#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/ContactsDefines.h>
#import <Contacts/CNContact.h>

@class CNContact;
@class CNGroup;
@class CNContainer;
@class CNChangeHistoryEvent;
@class CNContactFetchRequest;
@class CNChangeHistoryFetchRequest;
@class CNFetchResult<ValueType>;
@class CNSaveRequest;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CNEntityType : NSInteger;
typedef enum CNEntityType CNEntityType;

enum API_AVAILABLE(macos(10.11)) CNEntityType : NSInteger {
    CNEntityTypeContacts
};
enum __attribute__((enum_extensibility(open))) CNAuthorizationStatus : NSInteger;
typedef enum CNAuthorizationStatus CNAuthorizationStatus;

enum API_AVAILABLE(macos(10.11)) CNAuthorizationStatus : NSInteger {
    CNAuthorizationStatusNotDetermined = 0,
    CNAuthorizationStatusRestricted,
    CNAuthorizationStatusDenied,
    CNAuthorizationStatusAuthorized,
    CNAuthorizationStatusLimited API_UNAVAILABLE(macos)
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface CNContactStore : NSObject
+ (CNAuthorizationStatus)authorizationStatusForEntityType:(CNEntityType)entityType;
- (void)requestAccessForEntityType:(CNEntityType)entityType completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler;
- (nullable NSArray<CNContact *> *)unifiedContactsMatchingPredicate:(nonnull NSPredicate *)predicate keysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error;
- (nullable CNContact *)unifiedContactWithIdentifier:(nonnull NSString *)identifier keysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error;
- (nullable CNContact *)unifiedMeContactWithKeysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keys error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(watchos);
- (nullable CNFetchResult<NSEnumerator<CNContact *> *> *)enumeratorForContactFetchRequest:(nonnull CNContactFetchRequest *)request error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nullable CNFetchResult<NSEnumerator<CNChangeHistoryEvent *> *> *)enumeratorForChangeHistoryFetchRequest:(nonnull CNChangeHistoryFetchRequest *)request error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (BOOL)enumerateContactsWithFetchRequest:(nonnull CNContactFetchRequest *)fetchRequest error:(NSError * _Nullable * _Nullable)error usingBlock:(nonnull void (^)(CNContact * _Nonnull __strong, BOOL * _Nonnull))block;
- (nullable NSArray<CNGroup *> *)groupsMatchingPredicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error;
- (nullable NSArray<CNContainer *> *)containersMatchingPredicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error;
- (BOOL)executeSaveRequest:(nonnull CNSaveRequest *)saveRequest error:(NSError * _Nullable * _Nullable)error API_UNAVAILABLE(watchos);
@property (readonly, copy, nonatomic, nullable) NSData *currentHistoryToken API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.0));
- (nullable NSString *)defaultContainerIdentifier;
@end

__attribute__((visibility("default"))) extern NSString *const CNContactStoreDidChangeNotification API_AVAILABLE(macos(10.11));

#ifdef __cplusplus
}
#endif
