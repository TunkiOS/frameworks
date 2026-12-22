#pragma once
#include <os/availability.h>
#import <AddressBook/ABTypedefs.h>
#import <AddressBook/ABGlobals.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    ABAddRecordsError = 1001,
    ABRemoveRecordsError = 1002,
    ABPropertyValueValidationError = 1012,
    ABPropertyUnsupportedBySourceError = 1013,
    ABPropertyReadOnlyError = 1014
};
extern NSString *ABAddressBookErrorDomain API_AVAILABLE(macos(10.7));
extern NSString *ABMultiValueIdentifiersErrorKey API_AVAILABLE(macos(10.7));
@class ABRecord;
@class ABPerson;
@class ABGroup;
@class ABSearchElement;

@interface ABAddressBook : NSObject
+ (ABAddressBook *)sharedAddressBook;
+ (ABAddressBook *)addressBook API_AVAILABLE(macos(10.5));
- (NSArray *)recordsMatchingSearchElement:(ABSearchElement *)search;
- (BOOL)save;
- (BOOL)saveAndReturnError:(NSError * *)error API_AVAILABLE(macos(10.5));
- (BOOL)hasUnsavedChanges;
- (ABPerson *)me;
- (void)setMe:(ABPerson *)moi;
- (ABRecord *)recordForUniqueId:(NSString *)uniqueId;
- (BOOL)addRecord:(ABRecord *)record error:(NSError * *)error API_AVAILABLE(macos(10.7));
- (BOOL)addRecord:(ABRecord *)record;
- (BOOL)removeRecord:(ABRecord *)record error:(NSError * *)error API_AVAILABLE(macos(10.7));
- (BOOL)removeRecord:(ABRecord *)record;
- (NSArray *)people;
- (NSArray *)groups;
- (NSString *)recordClassFromUniqueId:(NSString *)uniqueId API_AVAILABLE(macos(10.3));
- (NSAttributedString *)formattedAddressFromDictionary:(NSDictionary *)address API_AVAILABLE(macos(10.3));
- (NSString *)defaultCountryCode API_AVAILABLE(macos(10.3));
- (NSInteger)defaultNameOrdering API_AVAILABLE(macos(10.3));
@end

#ifdef __cplusplus
}
#endif
