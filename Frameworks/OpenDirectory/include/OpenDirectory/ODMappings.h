#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODRecordMap;

#ifdef __cplusplus
extern "C" {
#endif

/// Where records of each type come from in another directory.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODMappings : NSObject {
@protected
    NSString *comment;
    NSString *templateName;
    NSString *identifier;
    NSString *function;
    NSArray *functionAttributes;
    NSMutableDictionary *recordTypes;
}
/// A note for people.
@property (copy) NSString *comment API_AVAILABLE(macos(10.9));
/// The template that the mappings started from.
@property (copy) NSString *templateName API_AVAILABLE(macos(10.9));
/// What tells the mappings from others.
@property (copy) NSString *identifier API_AVAILABLE(macos(10.9));
/// The types that have a map.
@property (readonly, copy) NSArray *recordTypes API_AVAILABLE(macos(10.9));
/// The function of a module that changes records.
@property (copy) NSString *function API_AVAILABLE(macos(10.9));
/// The attributes that this function needs.
@property (copy) NSArray *functionAttributes API_AVAILABLE(macos(10.9));
/// Makes mappings with nothing in them.
+ (instancetype)mappings;
/// The map of a type.
- (ODRecordMap *)recordMapForStandardRecordType:(NSString *)stdType API_AVAILABLE(macos(10.9));
/// Sets the map of a type, or removes it with nil.
- (void)setRecordMap:(ODRecordMap *)map forStandardRecordType:(NSString *)stdType API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
