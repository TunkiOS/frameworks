#pragma once
#include <os/availability.h>
#import <Virtualization/VZAudioOutputStreamSink.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZHostAudioOutputStreamSink : VZAudioOutputStreamSink
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
