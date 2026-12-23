#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODAttributeMap;

#ifdef __cplusplus
extern "C" {
#endif

/// Where records of a type come from in another directory.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODRecordMap : NSObject {
@protected
    NSString *native;
    NSDictionary *odPredicate;
    NSMutableDictionary *attributes;
}
/// The type in the other directory.
@property (copy) NSString *native API_AVAILABLE(macos(10.9));
/// Which records of the other directory count.
@property (copy) NSDictionary *odPredicate API_AVAILABLE(macos(10.9));
/// The attributes that have a map.
@property (readonly, copy) NSDictionary *attributes API_AVAILABLE(macos(10.9));
/// The attributes that there can be a map for.
@property (readonly, copy) NSArray *standardAttributeTypes API_AVAILABLE(macos(10.9));
/// Makes a map with nothing in it.
+ (instancetype)recordMap;
/// The map of an attribute.
- (ODAttributeMap *)attributeMapForStandardAttribute:(NSString *)standardAttribute API_AVAILABLE(macos(10.9));
/// Sets the map of an attribute, or removes it with nil.
- (void)setAttributeMap:(ODAttributeMap *)attributeMap forStandardAttribute:(NSString *)standardAttribute API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
