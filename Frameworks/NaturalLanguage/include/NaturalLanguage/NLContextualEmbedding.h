#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLEmbedding.h>
#import <NaturalLanguage/NLLanguage.h>
#import <NaturalLanguage/NLScript.h>
#import <NaturalLanguage/NLTokenizer.h>

@class NLContextualEmbeddingResult;
@class NLContextualEmbedding;
typedef NSString *NLContextualEmbeddingKey __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

extern const NLContextualEmbeddingKey _Nonnull NLContextualEmbeddingKeyLanguages;
extern const NLContextualEmbeddingKey _Nonnull NLContextualEmbeddingKeyScripts;
extern const NLContextualEmbeddingKey _Nonnull NLContextualEmbeddingKeyRevision;
enum __attribute__((enum_extensibility(open))) NLContextualEmbeddingAssetsResult : NSInteger;
typedef enum NLContextualEmbeddingAssetsResult NLContextualEmbeddingAssetsResult;

enum __attribute__((swift_name("NLContextualEmbedding.AssetsResult"))) NLContextualEmbeddingAssetsResult : NSInteger {
    NLContextualEmbeddingAssetsResultAvailable,
    NLContextualEmbeddingAssetsResultNotAvailable,
    NLContextualEmbeddingAssetsResultError
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface NLContextualEmbedding : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nullable instancetype)contextualEmbeddingWithModelIdentifier:(nonnull NSString *)modelIdentifier;
+ (nonnull NSArray<NLContextualEmbedding *> *)contextualEmbeddingsForValues:(nonnull NSDictionary<NLContextualEmbeddingKey,id> *)valuesDictionary;
+ (nullable NLContextualEmbedding *)contextualEmbeddingWithLanguage:(nonnull NLLanguage)language;
+ (nullable NLContextualEmbedding *)contextualEmbeddingWithScript:(nonnull NLScript)script;
@property (readonly, copy) NSString * _Nonnull modelIdentifier;
@property (readonly, copy) NSArray<NLLanguage> * _Nonnull languages;
@property (readonly, copy) NSArray<NLScript> * _Nonnull scripts;
@property (readonly) NSUInteger revision;
@property (readonly) NSUInteger dimension;
@property (readonly) NSUInteger maximumSequenceLength;
- (BOOL)loadWithError:(NSError * _Nullable * _Nullable)error;
- (void)unload;
- (nullable NLContextualEmbeddingResult *)embeddingResultForString:(nonnull NSString *)string language:(nullable NLLanguage)language error:(NSError * _Nullable * _Nullable)error;
@property (readonly) BOOL hasAvailableAssets;
- (void)requestEmbeddingAssetsWithCompletionHandler:(nonnull void (^)(NLContextualEmbeddingAssetsResult, NSError * _Nullable))completionHandler;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface NLContextualEmbeddingResult : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSString * _Nonnull string;
@property (readonly, copy) NLLanguage _Nonnull language;
@property (readonly) NSUInteger sequenceLength;
- (void)enumerateTokenVectorsInRange:(NSRange)range usingBlock:(nonnull void (NS_NOESCAPE ^)(NSArray<NSNumber *> * _Nonnull __strong, NSRange, BOOL * _Nonnull))block __attribute__((swift_private));
- (nullable NSArray<NSNumber *> *)tokenVectorAtIndex:(NSUInteger)characterIndex tokenRange:(nullable NSRangePointer)tokenRange __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
