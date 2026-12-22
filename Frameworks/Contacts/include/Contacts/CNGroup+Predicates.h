#pragma once
#include <os/availability.h>
#import <Contacts/CNGroup.h>

@interface CNGroup(Predicates)
+ (nonnull NSPredicate *)predicateForGroupsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers;
+ (nonnull NSPredicate *)predicateForSubgroupsInGroupWithIdentifier:(nonnull NSString *)parentGroupIdentifier API_AVAILABLE(macos(10.11));
+ (nonnull NSPredicate *)predicateForGroupsInContainerWithIdentifier:(nonnull NSString *)containerIdentifier;
@end
