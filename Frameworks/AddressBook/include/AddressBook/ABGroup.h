#pragma once
#include <os/availability.h>
#import <AddressBook/ABRecord.h>
#import <AddressBook/ABTypedefs.h>

@class ABPerson;
@class ABSearchElement;

@interface ABGroup : ABRecord
- (NSArray *)members;
- (BOOL)addMember:(ABPerson *)person;
- (BOOL)removeMember:(ABPerson *)person;
- (NSArray *)subgroups;
- (BOOL)addSubgroup:(ABGroup *)group;
- (BOOL)removeSubgroup:(ABGroup *)group;
- (NSArray *)parentGroups;
- (BOOL)setDistributionIdentifier:(NSString *)identifier forProperty:(NSString *)property person:(ABPerson *)person;
- (NSString *)distributionIdentifierForProperty:(NSString *)property person:(ABPerson *)person;
@end

@interface ABGroup(ABGroup_Properties)
+ (NSInteger)addPropertiesAndTypes:(NSDictionary *)properties;
+ (NSInteger)removeProperties:(NSArray *)properties;
+ (NSArray *)properties;
+ (ABPropertyType)typeOfProperty:(NSString *)property;
@end

@interface ABGroup(ABGroup_Searching)
+ (ABSearchElement *)searchElementForProperty:(NSString *)property label:(NSString *)label key:(NSString *)key value:(id)value comparison:(ABSearchComparison)comparison;
@end
