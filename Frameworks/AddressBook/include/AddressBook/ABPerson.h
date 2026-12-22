#pragma once
#include <os/availability.h>
#import <AddressBook/ABRecord.h>
#import <AddressBook/ABTypedefs.h>

@class ABSearchElement;

@interface ABPerson : ABRecord
- (NSArray *)parentGroups;
- (NSArray *)linkedPeople API_AVAILABLE(macos(10.8));
@end

@interface ABPerson(ABPerson_Properties)
+ (NSInteger)addPropertiesAndTypes:(NSDictionary *)properties;
+ (NSInteger)removeProperties:(NSArray *)properties;
+ (NSArray *)properties;
+ (ABPropertyType)typeOfProperty:(NSString *)property;
@end

@interface ABPerson(ABPerson_Searching)
+ (ABSearchElement *)searchElementForProperty:(NSString *)property label:(NSString *)label key:(NSString *)key value:(id)value comparison:(ABSearchComparison)comparison;
@end

@interface ABPerson(ABPerson_vCard)
- (id)initWithVCardRepresentation:(NSData *)vCardData;
- (NSData *)vCardRepresentation;
@end
