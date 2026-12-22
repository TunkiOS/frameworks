#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AddressBook/ABTypedefs.h>
#import <AddressBook/ABGlobals.h>

@class ABRecord;

@interface ABSearchElement : NSObject
+ (ABSearchElement *)searchElementForConjunction:(ABSearchConjunction)conjuction children:(NSArray *)children;
- (BOOL)matchesRecord:(ABRecord *)record;
@end
