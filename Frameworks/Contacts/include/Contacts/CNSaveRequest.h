#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CNContact;
@class CNMutableContact;
@class CNGroup;
@class CNMutableGroup;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9)) API_UNAVAILABLE(watchos)
@interface CNSaveRequest : NSObject
- (void)addContact:(nonnull CNMutableContact *)contact toContainerWithIdentifier:(nullable NSString *)identifier;
- (void)updateContact:(nonnull CNMutableContact *)contact;
- (void)deleteContact:(nonnull CNMutableContact *)contact;
- (void)addGroup:(nonnull CNMutableGroup *)group toContainerWithIdentifier:(nullable NSString *)identifier;
- (void)updateGroup:(nonnull CNMutableGroup *)group;
- (void)deleteGroup:(nonnull CNMutableGroup *)group;
- (void)addSubgroup:(nonnull CNGroup *)subgroup toGroup:(nonnull CNGroup *)group API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios);
- (void)removeSubgroup:(nonnull CNGroup *)subgroup fromGroup:(nonnull CNGroup *)group API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios);
- (void)addMember:(nonnull CNContact *)contact toGroup:(nonnull CNGroup *)group;
- (void)removeMember:(nonnull CNContact *)contact fromGroup:(nonnull CNGroup *)group;
@property (copy, nonatomic, nullable) NSString *transactionAuthor API_AVAILABLE(ios(15.0), macos(12.0));
@property (assign, nonatomic) BOOL shouldRefetchContacts API_AVAILABLE(ios(15.4), macos(12.3));
@end

#ifdef __cplusplus
}
#endif
