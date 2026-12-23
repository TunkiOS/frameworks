#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ODMappings;

#ifdef __cplusplus
extern "C" {
#endif

/// A module that takes part in reaching a directory, and its options.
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
/// The module's own mappings.
@property (strong) ODMappings *mappings API_AVAILABLE(macos(10.9));
/// The options that the module knows, by name.
@property (readonly, copy) NSArray *supportedOptions API_AVAILABLE(macos(10.9));
/// The name of the module.
@property (copy) NSString *name API_AVAILABLE(macos(10.9));
/// The service that the module runs in.
@property (copy) NSString *xpcServiceName API_AVAILABLE(macos(10.9));
/// What tells the entry from others.
@property (copy) NSString *uuidString API_AVAILABLE(macos(10.9));
/// Makes an entry for a module.
+ (instancetype)moduleEntryWithName:(NSString *)name xpcServiceName:(NSString *)xpcServiceName API_AVAILABLE(macos(10.9));
/// Sets one of the module's options.
- (void)setOption:(NSString *)optionName value:(id)value API_AVAILABLE(macos(10.9));
/// The value of one of the module's options.
- (id)option:(NSString *)optionName API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
