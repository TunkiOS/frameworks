#pragma once
#include <os/availability.h>
#import <Contacts/CNContact.h>
#import <Contacts/CNFetchRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0))
@interface CNContactFetchRequest : CNFetchRequest <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithKeysToFetch:(nonnull NSArray<id<CNKeyDescriptor>> *)keysToFetch __attribute__((objc_designated_initializer));
@property (copy, atomic, nullable) NSPredicate *predicate;
@property (copy, atomic) NSArray<id<CNKeyDescriptor>> * _Nonnull keysToFetch;
@property (atomic) BOOL mutableObjects API_AVAILABLE(macos(10.12));
@property (atomic) BOOL unifyResults;
@property (atomic) CNContactSortOrder sortOrder;
@end

#ifdef __cplusplus
}
#endif
