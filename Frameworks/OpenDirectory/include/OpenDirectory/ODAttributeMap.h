#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Where an attribute of a record comes from in another directory.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9))
@interface ODAttributeMap : NSObject {
@protected
    NSString *customQueryFunction;
    NSString *customTranslationFunction;
    NSArray *customAttributes;
    NSString *value;
}
/// The function of a module that makes the query for this attribute.
@property (copy) NSString *customQueryFunction API_AVAILABLE(macos(10.9));
/// The function of a module that changes the values.
@property (copy) NSString *customTranslationFunction API_AVAILABLE(macos(10.9));
/// The other directory's attributes that such a function needs.
@property (copy) NSArray *customAttributes API_AVAILABLE(macos(10.9));
/// The attribute of the other directory, or the text that stands for the values.
@property (copy) NSString *value API_AVAILABLE(macos(10.9));
/// Makes a map to an attribute of the other directory.
+ (instancetype)attributeMapWithValue:(NSString *)value;
/// Makes a map to a value that is always the same.
+ (instancetype)attributeMapWithStaticValue:(NSString *)staticValue;
/// Makes the value always the same.
- (void)setStaticValue:(NSString *)staticValue API_AVAILABLE(macos(10.9));
/// Makes the value from text with variables in it.
- (void)setVariableSubstitution:(NSString *)variableSubstitution API_AVAILABLE(macos(10.9));
@end

#ifdef __cplusplus
}
#endif
