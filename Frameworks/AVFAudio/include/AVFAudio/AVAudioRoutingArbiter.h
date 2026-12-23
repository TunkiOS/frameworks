#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioRoutingArbitrationCategory : NSInteger;
typedef enum AVAudioRoutingArbitrationCategory AVAudioRoutingArbitrationCategory API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);

/// What a program is going to do with headphones that several devices share.
enum __attribute__((swift_name("AVAudioRoutingArbiter.Category"))) AVAudioRoutingArbitrationCategory : NSInteger {
    /// Play.
    AVAudioRoutingArbitrationCategoryPlayback = 0,
    /// Play and record.
    AVAudioRoutingArbitrationCategoryPlayAndRecord = 1,
    /// Talk with somebody.
    AVAudioRoutingArbitrationCategoryPlayAndRecordVoice = 2
};

/// Decides which device gets the headphones. There are none that several share here.
API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos)
@interface AVAudioRoutingArbiter : NSObject
/// Not for use: there is one already.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: there is one already, or it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The one there is.
@property (readonly, nonatomic, class) AVAudioRoutingArbiter * _Nonnull sharedRoutingArbiter;
/// Asks for the headphones. The answer is always that nothing changed.
- (void)beginArbitrationWithCategory:(AVAudioRoutingArbitrationCategory)category completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler __attribute__((swift_name("begin(category:completionHandler:)")));
/// Says that they are no longer needed.
- (void)leaveArbitration __attribute__((swift_name("leave()")));
@end

#ifdef __cplusplus
}
#endif
