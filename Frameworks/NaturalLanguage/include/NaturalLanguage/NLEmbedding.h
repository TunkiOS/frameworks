#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NLDistanceType : NSInteger;
typedef enum NLDistanceType NLDistanceType;

enum NLDistanceType : NSInteger {
    NLDistanceTypeCosine
};
typedef double NLDistance;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15))
@interface NLEmbedding : NSObject
+ (nullable NLEmbedding *)wordEmbeddingForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("wordEmbedding(for:)")));
+ (nullable NLEmbedding *)wordEmbeddingForLanguage:(nonnull NLLanguage)language revision:(NSUInteger)revision API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("wordEmbedding(for:revision:)")));
+ (nullable NLEmbedding *)sentenceEmbeddingForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_name("sentenceEmbedding(for:)")));
+ (nullable NLEmbedding *)sentenceEmbeddingForLanguage:(nonnull NLLanguage)language revision:(NSUInteger)revision API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_name("sentenceEmbedding(for:revision:)")));
+ (nullable instancetype)embeddingWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (BOOL)containsString:(nonnull NSString *)string API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (NLDistance)distanceBetweenString:(nonnull NSString *)firstString andString:(nonnull NSString *)secondString distanceType:(NLDistanceType)distanceType API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (void)enumerateNeighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (NS_NOESCAPE ^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (void)enumerateNeighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (NS_NOESCAPE ^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (nullable NSArray<NSString *> *)neighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (nullable NSArray<NSString *> *)neighborsForString:(nonnull NSString *)string maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (nullable NSArray<NSNumber *> *)vectorForString:(nonnull NSString *)string API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (BOOL)getVector:(nonnull float *)vector forString:(nonnull NSString *)string API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (void)enumerateNeighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (NS_NOESCAPE ^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (void)enumerateNeighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType usingBlock:(nonnull void (NS_NOESCAPE ^)(NSString * _Nonnull __strong, NLDistance, BOOL * _Nonnull))block API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (nonnull NSArray<NSString *> *)neighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount distanceType:(NLDistanceType)distanceType API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
- (nonnull NSArray<NSString *> *)neighborsForVector:(nonnull NSArray<NSNumber *> *)vector maximumCount:(NSUInteger)maxCount maximumDistance:(NLDistance)maxDistance distanceType:(NLDistanceType)distanceType API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
@property (readonly) NSUInteger dimension API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly) NSUInteger vocabularySize API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, copy, nullable) NLLanguage language API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly) NSUInteger revision API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
+ (nonnull NSIndexSet *)supportedRevisionsForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("supportedRevisions(for:)")));
+ (NSUInteger)currentRevisionForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("currentRevision(for:)")));
+ (nonnull NSIndexSet *)supportedSentenceEmbeddingRevisionsForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_name("supportedSentenceEmbeddingRevisions(for:)")));
+ (NSUInteger)currentSentenceEmbeddingRevisionForLanguage:(nonnull NLLanguage)language API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_name("currentSentenceEmbeddingRevision(for:)")));
+ (BOOL)writeEmbeddingForDictionary:(nonnull NSDictionary<NSString *,NSArray<NSNumber *> *> *)dictionary language:(nullable NLLanguage)language revision:(NSUInteger)revision toURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
