#pragma once
#include <os/availability.h>
#import <Contacts/CNContainer.h>

@interface CNContainer(Predicates)
+ (nonnull NSPredicate *)predicateForContainersWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers;
+ (nonnull NSPredicate *)predicateForContainerOfContactWithIdentifier:(nonnull NSString *)contactIdentifier;
+ (nonnull NSPredicate *)predicateForContainerOfGroupWithIdentifier:(nonnull NSString *)groupIdentifier;
@end
