#pragma once
#include <os/availability.h>
#import <Intents/INNoteContent.h>

@class INImage;

#ifdef __cplusplus
extern "C" {
#endif

/// An image in a note.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INImageNoteContent : INNoteContent <NSSecureCoding, NSCopying>
/// Makes one with its image.
- (nonnull instancetype)initWithImage:(nonnull INImage *)image;
/// The image.
@property (readonly, copy, atomic, nullable) INImage *image;
@end

#ifdef __cplusplus
}
#endif
