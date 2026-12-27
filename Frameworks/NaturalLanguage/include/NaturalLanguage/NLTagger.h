#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>
#import <NaturalLanguage/NLGazetteer.h>
#import <NaturalLanguage/NLTagScheme.h>
#import <NaturalLanguage/NLTokenizer.h>

@class NLModel;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NLTaggerOptions : NSUInteger;
typedef enum NLTaggerOptions NLTaggerOptions;

enum __attribute__((swift_name("NLTagger.Options"))) NLTaggerOptions : NSUInteger {
    NLTaggerOmitWords = 1 << 0,
    NLTaggerOmitPunctuation = 1 << 1,
    NLTaggerOmitWhitespace = 1 << 2,
    NLTaggerOmitOther = 1 << 3,
    NLTaggerJoinNames = 1 << 4,
    NLTaggerJoinContractions = 1 << 5
};
@class NLTagger;
enum __attribute__((enum_extensibility(open))) NLTaggerAssetsResult : NSInteger;
typedef enum NLTaggerAssetsResult NLTaggerAssetsResult;

enum __attribute__((swift_name("NLTagger.AssetsResult"))) NLTaggerAssetsResult : NSInteger {
    NLTaggerAssetsResultAvailable,
    NLTaggerAssetsResultNotAvailable,
    NLTaggerAssetsResultError
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface NLTagger : NSObject
- (nonnull instancetype)initWithTagSchemes:(nonnull NSArray<NLTagScheme> *)tagSchemes __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@property (readonly, copy, nonatomic) NSArray<NLTagScheme> * _Nonnull tagSchemes API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (retain, nonatomic, nullable) NSString *string API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
+ (nonnull NSArray<NLTagScheme> *)availableTagSchemesForUnit:(NLTokenUnit)unit language:(nonnull NLLanguage)language API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (NSRange)tokenRangeAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (NSRange)tokenRangeForRange:(NSRange)range unit:(NLTokenUnit)unit API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NLLanguage dominantLanguage API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
- (void)enumerateTagsInRange:(NSRange)range unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme options:(NLTaggerOptions)options usingBlock:(nonnull void (NS_NOESCAPE ^)(NLTag _Nullable __strong, NSRange, BOOL * _Nonnull))block API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (nullable NLTag)tagAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme tokenRange:(nullable NSRangePointer)tokenRange API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (nonnull NSArray<NLTag> *)tagsInRange:(NSRange)range unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme options:(NLTaggerOptions)options tokenRanges:(NSArray<NSValue *> * _Nullable * _Nullable)tokenRanges API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (nonnull NSDictionary<NLTag,NSNumber *> *)tagHypothesesAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme maximumCount:(NSUInteger)maximumCount tokenRange:(nullable NSRangePointer)tokenRange API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private));
- (void)setLanguage:(nonnull NLLanguage)language range:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (void)setOrthography:(nonnull NSOrthography *)orthography range:(NSRange)range API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) __attribute__((swift_private));
- (void)setModels:(nonnull NSArray<NLModel *> *)models forTagScheme:(nonnull NLTagScheme)tagScheme API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nonnull NSArray<NLModel *> *)modelsForTagScheme:(nonnull NLTagScheme)tagScheme API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (void)setGazetteers:(nonnull NSArray<NLGazetteer *> *)gazetteers forTagScheme:(nonnull NLTagScheme)tagScheme API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("setGazetteers(_:for:)")));
- (nonnull NSArray<NLGazetteer *> *)gazetteersForTagScheme:(nonnull NLTagScheme)tagScheme API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("gazetteers(for:)")));
+ (void)requestAssetsForLanguage:(nonnull NLLanguage)language tagScheme:(nonnull NLTagScheme)tagScheme completionHandler:(nonnull void (^)(NLTaggerAssetsResult, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) __attribute__((swift_name("requestAssets(for:tagScheme:completionHandler:)")));
@end

#ifdef __cplusplus
}
#endif
