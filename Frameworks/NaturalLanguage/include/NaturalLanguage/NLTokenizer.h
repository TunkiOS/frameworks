#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NLTokenUnit : NSInteger;
typedef enum NLTokenUnit NLTokenUnit;

enum NLTokenUnit : NSInteger {
    NLTokenUnitWord,
    NLTokenUnitSentence,
    NLTokenUnitParagraph,
    NLTokenUnitDocument
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NLTokenizerAttributes : NSUInteger;
typedef enum NLTokenizerAttributes NLTokenizerAttributes;

enum __attribute__((swift_name("NLTokenizer.Attributes"))) NLTokenizerAttributes : NSUInteger {
    NLTokenizerAttributeNumeric = 1 << 0,
    NLTokenizerAttributeSymbolic = 1 << 1,
    NLTokenizerAttributeEmoji = 1 << 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface NLTokenizer : NSObject
- (nonnull instancetype)initWithUnit:(NLTokenUnit)unit __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@property (readonly, nonatomic) NLTokenUnit unit API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (retain, nonatomic, nullable) NSString *string API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
- (void)setLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (NSRange)tokenRangeAtIndex:(NSUInteger)characterIndex API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (NSRange)tokenRangeForRange:(NSRange)range API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private));
- (nonnull NSArray<NSValue *> *)tokensForRange:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (void)enumerateTokensInRange:(NSRange)range usingBlock:(nonnull void (NS_NOESCAPE ^)(NSRange, NLTokenizerAttributes, BOOL * _Nonnull))block API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
