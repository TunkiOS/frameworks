#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

@class AVAudioNode;

#ifdef __cplusplus
extern "C" {
#endif

/// A bus of a node.
API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AVAudioConnectionPoint : NSObject {
@private
    AVAudioNode *_node;
    AVAudioNodeBus _bus;
    void *_reserved;
}
/// Makes the point for a node's bus.
- (nonnull instancetype)initWithNode:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus __attribute__((objc_designated_initializer));
/// Not for use: it needs a node.
- (nonnull instancetype)init __attribute__((unavailable));
/// The node, which isn't kept alive. Nil once it is gone.
@property (readonly, nonatomic, weak) AVAudioNode * _Nullable node;
/// The number of the bus.
@property (readonly, nonatomic) AVAudioNodeBus bus;
@end

#ifdef __cplusplus
}
#endif
