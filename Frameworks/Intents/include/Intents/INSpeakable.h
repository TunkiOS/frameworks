#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0), macos(11.0), tvos(14.0), watchos(3.2))
@protocol INSpeakable <NSObject>
@property (readonly, atomic, strong, nonnull) NSString *spokenPhrase;
@property (readonly, atomic, strong, nullable) NSString *pronunciationHint;
@property (readonly, atomic, strong, nullable) NSString *vocabularyIdentifier;
@property (readonly, atomic, strong, nullable) NSArray<id<INSpeakable>> *alternativeSpeakableMatches;
@optional
@property (readonly, atomic, strong, nullable) NSString *identifier API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0));
@end

#ifdef __cplusplus
}
#endif
