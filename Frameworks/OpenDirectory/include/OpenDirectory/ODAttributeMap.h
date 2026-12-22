#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODAttributeMap : NSObject {
@protected
    NSString *customQueryFunction;
    NSString *customTranslationFunction;
    NSArray *customAttributes;
    NSString *value;
}
@property (copy) NSString *customQueryFunction API_AVAILABLE(macos(10.9));
@property (copy) NSString *customTranslationFunction API_AVAILABLE(macos(10.9));
@property (copy) NSArray *customAttributes API_AVAILABLE(macos(10.9));
@property (copy) NSString *value API_AVAILABLE(macos(10.9));
+ (instancetype)attributeMapWithValue:(NSString *)value;
+ (instancetype)attributeMapWithStaticValue:(NSString *)staticValue;
- (void)setStaticValue:(NSString *)staticValue API_AVAILABLE(macos(10.9));
- (void)setVariableSubstitution:(NSString *)variableSubstitution API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
