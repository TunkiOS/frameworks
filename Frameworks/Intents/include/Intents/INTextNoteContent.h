#pragma once
#include <os/availability.h>
#import <Intents/INNoteContent.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INTextNoteContent : INNoteContent <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithText:(nonnull NSString *)text;
@property (readonly, copy, atomic, nullable) NSString *text;
@end

#ifdef __cplusplus
}
#endif
