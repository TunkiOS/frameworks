#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol ISyncConflictPropertyType
- (NSString *)name API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)type API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSString *)subtype API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (NSArray *)enumValues API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isRelationship API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isToMany API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
- (BOOL)isRequired API_DEPRECATED("No longer supported.", macos(10.4, 10.7));
@end
