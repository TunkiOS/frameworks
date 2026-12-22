#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

@class AVAudioNode;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioConnectionPoint : NSObject {
@private
    AVAudioNode *_node;
    AVAudioNodeBus _bus;
    void *_reserved;
}
- (nonnull instancetype)initWithNode:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, weak) AVAudioNode * _Nullable node;
@property (readonly, nonatomic) AVAudioNodeBus bus;
@end

#ifdef __cplusplus
}
#endif
