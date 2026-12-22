#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>

#define AVAUDIOUNIT_HAVE_AUDIOUNIT 1

#import <AudioToolbox/AudioUnit.h>

@class AUAudioUnit;

#ifdef __cplusplus
extern "C" {
#endif

/// A node that is an effect or an instrument of the system.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnit : AVAudioNode
/// Makes the unit for a description and hands it over, or an error if there is none.
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)audioComponentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(__kindof AVAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0));
/// Loads a file of settings. It fails, as such files aren't read here.
- (BOOL)loadAudioUnitPresetAtURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError;
/// What kind of unit it is.
@property (readonly, nonatomic) AudioComponentDescription audioComponentDescription;
/// The audio unit below. Null, as there is none here.
@property (readonly, nonatomic) AudioUnit audioUnit __attribute__((swift_private));
/// The audio unit below. Nil, as there is none here.
@property (nonnull, readonly, nonatomic) AUAudioUnit *AUAudioUnit __attribute__((swift_private)) API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0));
/// What it is called.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// Who made it.
@property (readonly, nonatomic) NSString * _Nonnull manufacturerName;
/// Its version, with the major number above 16 bits, the minor above 8, and the patch below.
@property (readonly, nonatomic) NSUInteger version;
@end

#ifdef __cplusplus
}
#endif
