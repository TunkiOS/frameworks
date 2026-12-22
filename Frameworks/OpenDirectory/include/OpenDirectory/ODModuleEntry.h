#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODMappings;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODModuleEntry : NSObject {
@protected
    ODMappings *mappings;
    NSArray *supportedOptions;
    NSString *name;
    NSString *xpcServiceName;
    NSMutableDictionary *options;
    NSString *uuidString;
}
@property (strong) ODMappings *mappings API_AVAILABLE(macos(10.9));
@property (readonly, copy) NSArray *supportedOptions API_AVAILABLE(macos(10.9));
@property (copy) NSString *name API_AVAILABLE(macos(10.9));
@property (copy) NSString *xpcServiceName API_AVAILABLE(macos(10.9));
@property (copy) NSString *uuidString API_AVAILABLE(macos(10.9));
+ (instancetype)moduleEntryWithName:(NSString *)name xpcServiceName:(NSString *)xpcServiceName API_AVAILABLE(macos(10.9));
- (void)setOption:(NSString *)optionName value:(id)value API_AVAILABLE(macos(10.9));
- (id)option:(NSString *)optionName API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
