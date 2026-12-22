#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos) __attribute__((swift_name("SFSpeechLanguageModel.Configuration")))
@interface SFSpeechLanguageModelConfiguration : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSURL * _Nonnull languageModel;
@property (readonly, copy, nonatomic, nullable) NSURL *vocabulary;
@property (readonly, copy, nonatomic, nullable) NSNumber *weight API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos);
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel;
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel vocabulary:(NSURL * _Nullable)vocabulary;
- (nonnull instancetype)initWithLanguageModel:(nonnull NSURL *)languageModel vocabulary:(NSURL * _Nullable)vocabulary weight:(NSNumber * _Nullable)weight API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(17), macos(14)) API_UNAVAILABLE(tvos)
@interface SFSpeechLanguageModel : NSObject
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset clientIdentifier:(nonnull NSString *)clientIdentifier configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration completion:(nonnull void (^)(NSError * _Nullable))completion API_DEPRECATED("No longer supported.", macos(14, 26.0), ios(17, 26.0), watchos(10, 26.0), tvos(18, 26.0));
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset clientIdentifier:(nonnull NSString *)clientIdentifier configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration ignoresCache:(BOOL)ignoresCache completion:(nonnull void (^)(NSError * _Nullable))completion API_DEPRECATED("No longer supported.", macos(14, 26.0), ios(17, 26.0), watchos(10, 26.0), tvos(18, 26.0));
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration completion:(nonnull void (^)(NSError * _Nullable))completion;
+ (void)prepareCustomLanguageModelForUrl:(nonnull NSURL *)asset configuration:(nonnull SFSpeechLanguageModelConfiguration *)configuration ignoresCache:(BOOL)ignoresCache completion:(nonnull void (^)(NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
