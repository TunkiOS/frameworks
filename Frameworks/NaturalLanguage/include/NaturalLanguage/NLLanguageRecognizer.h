#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface NLLanguageRecognizer : NSObject
+ (nullable NLLanguage)dominantLanguageForString:(nonnull NSString *)string API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nonnull instancetype)init __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)processString:(nonnull NSString *)string API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)reset API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@property (readonly, copy, nonatomic, nullable) NLLanguage dominantLanguage API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
- (nonnull NSDictionary<NLLanguage,NSNumber *> *)languageHypothesesWithMaximum:(NSUInteger)maxHypotheses API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
@property (copy, nonatomic) NSDictionary<NLLanguage,NSNumber *> *languageHints __attribute__((swift_private)) API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (copy, nonatomic) NSArray<NLLanguage> * _Nonnull languageConstraints API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@end

#ifdef __cplusplus
}
#endif
