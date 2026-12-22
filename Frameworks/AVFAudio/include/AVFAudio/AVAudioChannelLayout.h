#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioChannelLayout : NSObject <NSSecureCoding> {
@private
    AudioChannelLayoutTag _layoutTag;
    AudioChannelLayout *_layout;
    void *_reserved;
}
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithLayoutTag:(AudioChannelLayoutTag)layoutTag;
- (nonnull instancetype)initWithLayout:(nonnull const AudioChannelLayout *)layout __attribute__((objc_designated_initializer));
- (BOOL)isEqual:(nonnull id)object;
+ (nonnull instancetype)layoutWithLayoutTag:(AudioChannelLayoutTag)layoutTag;
+ (nonnull instancetype)layoutWithLayout:(nonnull const AudioChannelLayout *)layout;
@property (readonly, nonatomic) AudioChannelLayoutTag layoutTag;
@property (readonly, nonatomic) const AudioChannelLayout * _Nonnull layout;
@property (readonly, nonatomic) AVAudioChannelCount channelCount;
@end

#ifdef __cplusplus
}
#endif
