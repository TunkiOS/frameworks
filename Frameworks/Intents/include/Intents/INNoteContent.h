#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What is in a note. The subclasses are the kinds.
API_DEPRECATED("No longer supported.", ios(11.0, 27.0), watchos(4.0, 27.0)) API_UNAVAILABLE(macos, tvos)
@interface INNoteContent : NSObject <NSSecureCoding, NSCopying>
@end

#ifdef __cplusplus
}
#endif
