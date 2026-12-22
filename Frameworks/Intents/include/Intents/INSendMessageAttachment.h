#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INFile;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.0), macos(12.0)) API_UNAVAILABLE(tvos)
@interface INSendMessageAttachment : NSObject
+ (nonnull INSendMessageAttachment *)attachmentWithAudioMessageFile:(nonnull INFile *)audioMessageFile;
@property (readonly, copy, atomic, nullable) INFile *audioMessageFile;
@end

#ifdef __cplusplus
}
#endif
