#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODRecordMap;

#ifdef __cplusplus
extern "C" {
#endif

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
@property (copy) NSString *comment API_AVAILABLE(macos(10.9));
@property (copy) NSString *templateName API_AVAILABLE(macos(10.9));
@property (copy) NSString *identifier API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSArray *recordTypes API_AVAILABLE(macos(10.9));
@property (copy) NSString *function API_AVAILABLE(macos(10.9));
@property (copy) NSArray *functionAttributes API_AVAILABLE(macos(10.9));
+ (instancetype)mappings;
- (ODRecordMap *)recordMapForStandardRecordType:(NSString *)stdType API_AVAILABLE(macos(10.9));
- (void)setRecordMap:(ODRecordMap *)map forStandardRecordType:(NSString *)stdType API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
