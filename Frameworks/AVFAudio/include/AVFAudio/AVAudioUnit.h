#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>

#define AVAUDIOUNIT_HAVE_AUDIOUNIT 1

#import <AudioToolbox/AudioUnit.h>

@class AUAudioUnit;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnit : AVAudioNode
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)audioComponentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(__kindof AVAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
- (BOOL)loadAudioUnitPresetAtURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nonatomic) AudioComponentDescription audioComponentDescription;
@property (readonly, nonatomic) AudioUnit audioUnit __attribute__((swift_private));
@property (readonly, nonatomic) AUAudioUnit *AUAudioUnit __attribute__((swift_private)) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0));
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSString * _Nonnull manufacturerName;
@property (readonly, nonatomic) NSUInteger version;
@end

#ifdef __cplusplus
}
#endif
