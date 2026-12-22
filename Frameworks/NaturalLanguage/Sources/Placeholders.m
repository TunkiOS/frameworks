// Placeholder bodies for what NaturalLanguage declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <NaturalLanguage/NaturalLanguage.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "NaturalLanguage: %s is not implemented\n", name);
    abort();
}


@implementation NLContextualEmbedding
+ (nullable instancetype)contextualEmbeddingWithModelIdentifier:(nonnull NSString *)modelIdentifier { Stop(__func__); }
+ (nonnull NSArray<NLContextualEmbedding *> *)contextualEmbeddingsForValues:(nonnull NSDictionary<NLContextualEmbeddingKey,id> *)valuesDictionary { Stop(__func__); }
+ (nullable NLContextualEmbedding *)contextualEmbeddingWithLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (nullable NLContextualEmbedding *)contextualEmbeddingWithScript:(nonnull NLScript)script { Stop(__func__); }
- (NSString *)modelIdentifier { Stop(__func__); }
- (NSArray<NLLanguage> *)languages { Stop(__func__); }
- (NSArray<NLScript> *)scripts { Stop(__func__); }
- (NSUInteger)revision { Stop(__func__); }
- (NSUInteger)dimension { Stop(__func__); }
- (NSUInteger)maximumSequenceLength { Stop(__func__); }
- (BOOL)loadWithError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)unload { Stop(__func__); }
- (nullable NLContextualEmbeddingResult *)embeddingResultForString:(nonnull NSString *)string language:(nullable NLLanguage)language error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)hasAvailableAssets { Stop(__func__); }
- (void)requestEmbeddingAssetsWithCompletionHandler:(nonnull void (^)(NLContextualEmbeddingAssetsResult, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NLContextualEmbeddingResult
- (NSString *)string { Stop(__func__); }
- (NLLanguage)language { Stop(__func__); }
- (NSUInteger)sequenceLength { Stop(__func__); }
- (void)enumerateTokenVectorsInRange:(NSRange)range usingBlock:(nonnull void (^)(NSArray<NSNumber *> * _Nonnull __strong, NSRange, BOOL * _Nonnull))block { Stop(__func__); }
- (nullable NSArray<NSNumber *> *)tokenVectorAtIndex:(NSUInteger)characterIndex tokenRange:(nullable NSRangePointer)tokenRange { Stop(__func__); }
@end

@implementation NLEmbedding
+ (nullable NLEmbedding *)wordEmbeddingForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (nullable NLEmbedding *)wordEmbeddingForLanguage:(nonnull NLLanguage)language revision:(NSUInteger)revision { Stop(__func__); }
+ (nullable NLEmbedding *)sentenceEmbeddingForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (nullable NLEmbedding *)sentenceEmbeddingForLanguage:(nonnull NLLanguage)language revision:(NSUInteger)revision { Stop(__func__); }
+ (nullable instancetype)embeddingWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)containsString:(nonnull NSString *)string { Stop(__func__); }
- (NLDistance)distanceBetweenString:(nonnull NSString *)firstString andString:(nonnull NSString *)secondString distanceType:(NLDistanceType)distanceType { Stop(__func__); }
- (void)enumerateNeighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateNeighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block { Stop(__func__); }
- (nullable NSArray<NSString *> *)neighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType { Stop(__func__); }
- (nullable NSArray<NSString *> *)neighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType { Stop(__func__); }
- (nullable NSArray<NSNumber *> *)vectorForString:(nonnull NSString *)string { Stop(__func__); }
- (BOOL)getVector:(nonnull float *)vector forString:(nonnull NSString *)string { Stop(__func__); }
- (void)enumerateNeighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block { Stop(__func__); }
- (void)enumerateNeighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block { Stop(__func__); }
- (nonnull NSArray<NSString *> *)neighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType { Stop(__func__); }
- (nonnull NSArray<NSString *> *)neighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType { Stop(__func__); }
- (NSUInteger)dimension { Stop(__func__); }
- (NSUInteger)vocabularySize { Stop(__func__); }
- (NLLanguage)language { Stop(__func__); }
- (NSUInteger)revision { Stop(__func__); }
+ (nonnull NSIndexSet *)supportedRevisionsForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (NSUInteger)currentRevisionForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (nonnull NSIndexSet *)supportedSentenceEmbeddingRevisionsForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (NSUInteger)currentSentenceEmbeddingRevisionForLanguage:(nonnull NLLanguage)language { Stop(__func__); }
+ (BOOL)writeEmbeddingForDictionary:(nonnull NSDictionary<NSString *,NSArray<NSNumber *> *> *)dictionary language:(nullable NLLanguage)language revision:(NSUInteger)revision toURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation NLGazetteer
+ (nullable instancetype)gazetteerWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,NSArray<NSString *> *> *)dictionary language:(nullable NLLanguage)language error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable NSString *)labelForString:(nonnull NSString *)string { Stop(__func__); }
- (NLLanguage)language { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
+ (BOOL)writeGazetteerForDictionary:(nonnull NSDictionary<NSString *,NSArray<NSString *> *> *)dictionary language:(nullable NLLanguage)language toURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation NLLanguageRecognizer
+ (nullable NLLanguage)dominantLanguageForString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (void)processString:(nonnull NSString *)string { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (NLLanguage)dominantLanguage { Stop(__func__); }
- (nonnull NSDictionary<NLLanguage,NSNumber *> *)languageHypothesesWithMaximum:(NSUInteger)maxHypotheses { Stop(__func__); }
- (NSDictionary<NLLanguage,NSNumber *> *)languageHints { Stop(__func__); }
- (void)setLanguageHints:(NSDictionary<NLLanguage,NSNumber *> *)value { Stop(__func__); }
- (NSArray<NLLanguage> *)languageConstraints { Stop(__func__); }
- (void)setLanguageConstraints:(NSArray<NLLanguage> *)value { Stop(__func__); }
@end

@implementation NLModel
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)modelWithMLModel:(nonnull MLModel *)mlModel error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NLModelConfiguration *)configuration { Stop(__func__); }
- (nullable NSString *)predictedLabelForString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull NSArray<NSString *> *)predictedLabelsForTokens:(nonnull NSArray<NSString *> *)tokens { Stop(__func__); }
- (nonnull NSDictionary<NSString *,NSNumber *> *)predictedLabelHypothesesForString:(nonnull NSString *)string maximumCount:(NSUInteger)maximumCount { Stop(__func__); }
- (nonnull NSArray<NSDictionary<NSString *,NSNumber *> *> *)predictedLabelHypothesesForTokens:(nonnull NSArray<NSString *> *)tokens maximumCount:(NSUInteger)maximumCount { Stop(__func__); }
@end

@implementation NLModelConfiguration
- (NLModelType)type { Stop(__func__); }
- (NLLanguage)language { Stop(__func__); }
- (NSUInteger)revision { Stop(__func__); }
+ (nonnull NSIndexSet *)supportedRevisionsForType:(NLModelType)type { Stop(__func__); }
+ (NSUInteger)currentRevisionForType:(NLModelType)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation NLTagger
- (nonnull instancetype)initWithTagSchemes:(nonnull NSArray<NLTagScheme> *)tagSchemes { Stop(__func__); }
- (NSArray<NLTagScheme> *)tagSchemes { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (void)setString:(NSString *)value { Stop(__func__); }
+ (nonnull NSArray<NLTagScheme> *)availableTagSchemesForUnit:(NLTokenUnit)unit language:(nonnull NLLanguage)language { Stop(__func__); }
- (NSRange)tokenRangeAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit { Stop(__func__); }
- (NSRange)tokenRangeForRange:(NSRange)range unit:(NLTokenUnit)unit { Stop(__func__); }
- (NLLanguage)dominantLanguage { Stop(__func__); }
- (void)enumerateTagsInRange:(NSRange)range unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme options:(NLTaggerOptions)options usingBlock:(nonnull void (^)(NLTag _Nullable __strong, NSRange, BOOL * _Nonnull))block { Stop(__func__); }
- (nullable NLTag)tagAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme tokenRange:(nullable NSRangePointer)tokenRange { Stop(__func__); }
- (nonnull NSArray<NLTag> *)tagsInRange:(NSRange)range unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme options:(NLTaggerOptions)options tokenRanges:(NSArray<NSValue *> * _Nullable * _Nullable)tokenRanges { Stop(__func__); }
- (nonnull NSDictionary<NLTag,NSNumber *> *)tagHypothesesAtIndex:(NSUInteger)characterIndex unit:(NLTokenUnit)unit scheme:(nonnull NLTagScheme)scheme maximumCount:(NSUInteger)maximumCount tokenRange:(nullable NSRangePointer)tokenRange { Stop(__func__); }
- (void)setLanguage:(nonnull NLLanguage)language range:(NSRange)range { Stop(__func__); }
- (void)setOrthography:(nonnull NSOrthography *)orthography range:(NSRange)range { Stop(__func__); }
- (void)setModels:(nonnull NSArray<NLModel *> *)models forTagScheme:(nonnull NLTagScheme)tagScheme { Stop(__func__); }
- (nonnull NSArray<NLModel *> *)modelsForTagScheme:(nonnull NLTagScheme)tagScheme { Stop(__func__); }
- (void)setGazetteers:(nonnull NSArray<NLGazetteer *> *)gazetteers forTagScheme:(nonnull NLTagScheme)tagScheme { Stop(__func__); }
- (nonnull NSArray<NLGazetteer *> *)gazetteersForTagScheme:(nonnull NLTagScheme)tagScheme { Stop(__func__); }
+ (void)requestAssetsForLanguage:(nonnull NLLanguage)language tagScheme:(nonnull NLTagScheme)tagScheme completionHandler:(nonnull void (^)(NLTaggerAssetsResult, NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NLTokenizer
- (nonnull instancetype)initWithUnit:(NLTokenUnit)unit { Stop(__func__); }
- (NLTokenUnit)unit { Stop(__func__); }
- (NSString *)string { Stop(__func__); }
- (void)setString:(NSString *)value { Stop(__func__); }
- (void)setLanguage:(nonnull NLLanguage)language { Stop(__func__); }
- (NSRange)tokenRangeAtIndex:(NSUInteger)characterIndex { Stop(__func__); }
- (NSRange)tokenRangeForRange:(NSRange)range { Stop(__func__); }
- (nonnull NSArray<NSValue *> *)tokensForRange:(NSRange)range { Stop(__func__); }
- (void)enumerateTokensInRange:(NSRange)range usingBlock:(nonnull void (^)(NSRange, NLTokenizerAttributes, BOOL * _Nonnull))block { Stop(__func__); }
@end
