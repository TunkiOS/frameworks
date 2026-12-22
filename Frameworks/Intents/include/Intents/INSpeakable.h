#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can be said.
API_AVAILABLE(ios(10.0), macos(11.0), tvos(14.0), watchos(3.2))
@protocol INSpeakable <NSObject>
/// The spoken phrase.
@property (readonly, atomic, strong, nonnull) NSString *spokenPhrase;
/// The pronunciation hint.
@property (readonly, atomic, strong, nullable) NSString *pronunciationHint;
/// The vocabulary identifier.
@property (readonly, atomic, strong, nullable) NSString *vocabularyIdentifier;
/// The alternative speakable matches.
@property (readonly, atomic, strong, nullable) NSArray<id<INSpeakable>> *alternativeSpeakableMatches;
@optional
/// What tells it from others.
@property (readonly, atomic, strong, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end

#ifdef __cplusplus
}
#endif
