#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMCSSRule;
@class DOMCSSValue;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSStyleDeclaration : DOMObject
@property (copy) NSString *cssText;
@property (readonly) unsigned int length;
@property (readonly, strong) DOMCSSRule *parentRule;
- (NSString *)getPropertyValue:(NSString *)propertyName;
- (DOMCSSValue *)getPropertyCSSValue:(NSString *)propertyName;
- (NSString *)removeProperty:(NSString *)propertyName;
- (NSString *)getPropertyPriority:(NSString *)propertyName;
- (void)setProperty:(NSString *)propertyName value:(NSString *)value priority:(NSString *)priority API_AVAILABLE(macos(10.5));
- (NSString *)item:(unsigned int)index;
- (NSString *)getPropertyShorthand:(NSString *)propertyName API_DEPRECATED("No longer supported.", macos(10.5, 10.5));
- (BOOL)isPropertyImplicit:(NSString *)propertyName API_AVAILABLE(macos(10.5));
@end

@interface DOMCSSStyleDeclaration(DOMCSSStyleDeclarationDeprecated)
- (void)setProperty:(NSString *)propertyName :(NSString *)value :(NSString *)priority API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
