#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioRoutingArbitrationCategory : NSInteger;
typedef enum AVAudioRoutingArbitrationCategory AVAudioRoutingArbitrationCategory API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos);

enum __attribute__((swift_name("AVAudioRoutingArbiter.Category"))) AVAudioRoutingArbitrationCategory : NSInteger {
    AVAudioRoutingArbitrationCategoryPlayback = 0,
    AVAudioRoutingArbitrationCategoryPlayAndRecord = 1,
    AVAudioRoutingArbitrationCategoryPlayAndRecordVoice = 2
};

API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos)
@interface AVAudioRoutingArbiter : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, class) AVAudioRoutingArbiter * _Nonnull sharedRoutingArbiter;
- (void)beginArbitrationWithCategory:(AVAudioRoutingArbitrationCategory)category completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler __attribute__((swift_name("begin(category:completionHandler:)")));
- (void)leaveArbitration __attribute__((swift_name("leave()")));
@end

#ifdef __cplusplus
}
#endif
