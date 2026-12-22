#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ABAddressBook;

@interface ABRecord : NSObject
- (id)init;
- (id)initWithAddressBook:(ABAddressBook *)addressBook API_AVAILABLE(macos(10.5));
- (id)valueForProperty:(NSString *)property;
- (BOOL)setValue:(id)value forProperty:(NSString *)property error:(NSError * *)error API_AVAILABLE(macos(10.7));
- (BOOL)setValue:(id)value forProperty:(NSString *)property;
- (BOOL)removeValueForProperty:(NSString *)property;
- (BOOL)isReadOnly API_AVAILABLE(macos(10.4));
@end

@interface ABRecord(ABRecord_Convenience)
@property (readonly, copy) NSString *uniqueId;
@property (readonly, copy) NSString *displayName API_AVAILABLE(macos(10.10));
@end
