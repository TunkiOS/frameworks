#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>
#import <CallKit/CXCallAction.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXTranslationEngine : NSInteger;
typedef enum CXTranslationEngine CXTranslationEngine;

/// What translates a call.
enum CXTranslationEngine : NSInteger {
    /// The system.
    CXTranslationEngineDefault,
    /// The program.
    CXTranslationEngineCustom
};

/// To translate a call or not.
__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macCatalyst, macos, tvos, watchos, visionos)
@interface CXSetTranslatingCallAction : CXCallAction <NSSecureCoding>
/// Whether to translate it.
@property (readonly, nonatomic) BOOL isTranslating;
/// The language that is spoken here.
@property (readonly, nonatomic, strong) NSString * _Nonnull localLanguage;
/// The language that the other side speaks.
@property (readonly, nonatomic, strong) NSString * _Nonnull remoteLanguage;
/// Makes an action that translates a call or not.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)uuid isTranslating:(BOOL)isTranslating localLanguage:(nonnull NSString *)localLanguage remoteLanguage:(nonnull NSString *)remoteLanguage __attribute__((objc_designated_initializer));
/// Reads one from an archive.
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)aDecoder __attribute__((objc_designated_initializer));
/// Not for programs: use the method that says what to do.
- (nonnull instancetype)initWithCallUUID:(nonnull NSUUID *)callUUID __attribute__((unavailable));
/// Says that it was carried out, and what translates.
- (void)fulfillUsingTranslationEngine:(CXTranslationEngine)translationEngine;
@end

#ifdef __cplusplus
}
#endif
