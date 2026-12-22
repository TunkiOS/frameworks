#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODAttributeMap;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODRecordMap : NSObject {
@protected
    NSString *native;
    NSDictionary *odPredicate;
    NSMutableDictionary *attributes;
}
@property (copy) NSString *native API_AVAILABLE(macos(10.9));
@property (copy) NSDictionary *odPredicate API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSDictionary *attributes API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSArray *standardAttributeTypes API_AVAILABLE(macos(10.9));
+ (instancetype)recordMap;
- (ODAttributeMap *)attributeMapForStandardAttribute:(NSString *)standardAttribute API_AVAILABLE(macos(10.9));
- (void)setAttributeMap:(ODAttributeMap *)attributeMap forStandardAttribute:(NSString *)standardAttribute API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
