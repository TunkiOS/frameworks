#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INSpeakable.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A name and how it is said.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2))
@interface INSpeakableString : NSObject <INSpeakable, NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithVocabularyIdentifier:(nonnull NSString *)vocabularyIdentifier spokenPhrase:(nonnull NSString *)spokenPhrase pronunciationHint:(nullable NSString *)pronunciationHint __attribute__((objc_designated_initializer));
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier spokenPhrase:(nonnull NSString *)spokenPhrase pronunciationHint:(nullable NSString *)pronunciationHint API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos, tvos);
/// Makes one with its spoken phrase.
- (nonnull instancetype)initWithSpokenPhrase:(nonnull NSString *)spokenPhrase API_AVAILABLE(ios(10.2));
@end

#ifdef __cplusplus
}
#endif
