#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AddressBook/ABTypedefs.h>
#import <Foundation/NSEnumerator.h>

@interface ABMultiValue : NSObject <NSCopying, NSMutableCopying, NSFastEnumeration>
- (NSUInteger)count;
- (id)valueAtIndex:(NSUInteger)index;
- (NSString *)labelAtIndex:(NSUInteger)index;
- (NSString *)identifierAtIndex:(NSUInteger)index;
- (NSUInteger)indexForIdentifier:(NSString *)identifier;
- (NSString *)primaryIdentifier;
- (ABPropertyType)propertyType;
- (id)valueForIdentifier:(NSString *)identifier;
- (id)labelForIdentifier:(NSString *)identifier;
@end

@interface ABMutableMultiValue : ABMultiValue
- (NSString *)addValue:(id)value withLabel:(NSString *)label;
- (NSString *)insertValue:(id)value withLabel:(NSString *)label atIndex:(NSUInteger)index;
- (BOOL)removeValueAndLabelAtIndex:(NSUInteger)index;
- (BOOL)replaceValueAtIndex:(NSUInteger)index withValue:(id)value;
- (BOOL)replaceLabelAtIndex:(NSUInteger)index withLabel:(NSString *)label;
- (BOOL)setPrimaryIdentifier:(NSString *)identifier;
@end
