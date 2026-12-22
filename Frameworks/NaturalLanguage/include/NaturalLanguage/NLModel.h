#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>

@class NLModelConfiguration;
@class MLModel;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) NLModelType : NSInteger;
typedef enum NLModelType NLModelType;

enum __attribute__((swift_name("NLModel.ModelType"))) NLModelType : NSInteger {
    NLModelTypeClassifier,
    NLModelTypeSequence
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface NLModel : NSObject
+ (nullable instancetype)modelWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
+ (nullable instancetype)modelWithMLModel:(nonnull MLModel *)mlModel error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@property (readonly, copy) NLModelConfiguration * _Nonnull configuration API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
- (nullable NSString *)predictedLabelForString:(nonnull NSString *)string API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nonnull NSArray<NSString *> *)predictedLabelsForTokens:(nonnull NSArray<NSString *> *)tokens API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
- (nonnull NSDictionary<NSString *,NSNumber *> *)predictedLabelHypothesesForString:(nonnull NSString *)string maximumCount:(NSUInteger)maximumCount API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private));
- (nonnull NSArray<NSDictionary<NSString *,NSNumber *> *> *)predictedLabelHypothesesForTokens:(nonnull NSArray<NSString *> *)tokens maximumCount:(NSUInteger)maximumCount API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((swift_private));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14))
@interface NLModelConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (readonly) NLModelType type API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (readonly, copy, nullable) NLLanguage language API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
@property (readonly) NSUInteger revision API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0));
+ (nonnull NSIndexSet *)supportedRevisionsForType:(NLModelType)type API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
+ (NSUInteger)currentRevisionForType:(NLModelType)type API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0));
@end

#ifdef __cplusplus
}
#endif
