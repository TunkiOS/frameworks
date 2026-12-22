#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INNoteContentType : NSInteger;
typedef enum INNoteContentType INNoteContentType;

/// What can be in a note.
enum API_DEPRECATED("No longer supported.", ios(11.0, 12.0), watchos(4.0, 5.0)) API_UNAVAILABLE(macos, tvos) INNoteContentType : NSInteger {
    /// It isn't known.
    INNoteContentTypeUnknown = 0,
    /// Text.
    INNoteContentTypeText,
    /// Image.
    INNoteContentTypeImage
};

#ifdef __cplusplus
}
#endif
