#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXTranslationEngine : NSInteger;
typedef enum CXTranslationEngine CXTranslationEngine;

enum CXTranslationEngine : NSInteger {
    CXTranslationEngineDefault,
    CXTranslationEngineCustom
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface CXSetTranslatingCallAction : CXCallAction <NSSecureCoding>
@property (readonly, nonatomic) BOOL isTranslating;
@property (readonly, nonatomic, strong) NSString * _Nonnull localLanguage;
@property (readonly, nonatomic, strong) NSString * _Nonnull remoteLanguage;
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)uuid isTranslating:(BOOL)isTranslating localLanguage:(nonnull NSString *)localLanguage remoteLanguage:(nonnull NSString *)remoteLanguage __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
- (void)fulfillUsingTranslationEngine:(CXTranslationEngine)translationEngine;
@end

#ifdef __cplusplus
}
#endif
