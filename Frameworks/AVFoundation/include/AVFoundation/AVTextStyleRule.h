#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVTextStyleRuleInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVTextStyleRule : NSObject <NSCopying> {
@private
    AVTextStyleRuleInternal *_textStyleRule;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull id)propertyListForTextStyleRules:(nonnull NSArray<AVTextStyleRule *> *)textStyleRules;
+ (nullable NSArray<AVTextStyleRule *> *)textStyleRulesFromPropertyList:(nonnull id)plist;
+ (nullable AVTextStyleRule *)textStyleRuleWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes;
+ (nullable AVTextStyleRule *)textStyleRuleWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes textSelector:(nullable NSString *)textSelector;
- (nullable instancetype)initWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes;
- (nullable instancetype)initWithTextMarkupAttributes:(nonnull NSDictionary<NSString *,id> *)textMarkupAttributes textSelector:(nullable NSString *)textSelector __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSDictionary<NSString *,id> * _Nonnull textMarkupAttributes;
@property (readonly, nonatomic, nullable) NSString *textSelector;
@end

#ifdef __cplusplus
}
#endif
