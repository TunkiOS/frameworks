#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Which loudspeaker each channel is for.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioChannelLayout : NSObject <NSSecureCoding> {
@private
    AudioChannelLayoutTag _layoutTag;
    AudioChannelLayout *_layout;
    void *_reserved;
}
/// Not for use: a layout needs a tag or a description.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes the layout of a tag; nil if the tag names none by itself.
- (nullable instancetype)initWithLayoutTag:(AudioChannelLayoutTag)layoutTag;
/// Copies a layout.
- (nonnull instancetype)initWithLayout:(nonnull const AudioChannelLayout *)layout __attribute__((objc_designated_initializer));
/// Whether both stand for the same channels.
- (BOOL)isEqual:(nonnull id)object;
/// Makes the layout of a tag; nil if the tag names none by itself.
+ (nonnull instancetype)layoutWithLayoutTag:(AudioChannelLayoutTag)layoutTag;
/// Makes one that copies a layout.
+ (nonnull instancetype)layoutWithLayout:(nonnull const AudioChannelLayout *)layout;
/// The tag of the layout.
@property (readonly, nonatomic) AudioChannelLayoutTag layoutTag;
/// The layout itself, which lives as long as this does.
@property (readonly, nonatomic) const AudioChannelLayout * _Nonnull layout;
/// How many channels it has.
@property (readonly, nonatomic) AVAudioChannelCount channelCount;
@end

#ifdef __cplusplus
}
#endif
