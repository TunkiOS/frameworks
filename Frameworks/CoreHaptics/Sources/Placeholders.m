// Placeholder bodies for what CoreHaptics declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreHaptics/CoreHaptics.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreHaptics: %s is not implemented\n", name);
    abort();
}


@implementation CHHapticDynamicParameter
- (CHHapticDynamicParameterID)parameterID { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
- (NSTimeInterval)relativeTime { Stop(__func__); }
- (void)setRelativeTime:(NSTimeInterval)value { Stop(__func__); }
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticDynamicParameterID)parameterID value:(float)value relativeTime:(NSTimeInterval)time { Stop(__func__); }
@end

@implementation CHHapticEngine
+ (nonnull id<CHHapticDeviceCapability>)capabilitiesForHardware { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (CHHapticEngineStoppedHandler)stoppedHandler { Stop(__func__); }
- (void)setStoppedHandler:(CHHapticEngineStoppedHandler)value { Stop(__func__); }
- (CHHapticEngineResetHandler)resetHandler { Stop(__func__); }
- (void)setResetHandler:(CHHapticEngineResetHandler)value { Stop(__func__); }
- (BOOL)playsHapticsOnly { Stop(__func__); }
- (void)setPlaysHapticsOnly:(BOOL)value { Stop(__func__); }
- (BOOL)playsAudioOnly { Stop(__func__); }
- (void)setPlaysAudioOnly:(BOOL)value { Stop(__func__); }
- (BOOL)isMutedForAudio { Stop(__func__); }
- (void)setIsMutedForAudio:(BOOL)value { Stop(__func__); }
- (BOOL)isMutedForHaptics { Stop(__func__); }
- (void)setIsMutedForHaptics:(BOOL)value { Stop(__func__); }
- (BOOL)isAutoShutdownEnabled { Stop(__func__); }
- (void)setAutoShutdownEnabled:(BOOL)value { Stop(__func__); }
- (nullable instancetype)initAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithAudioSession:(nullable AVAudioSession *)audioSession error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)startWithCompletionHandler:(CHHapticCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)stopWithCompletionHandler:(CHHapticCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)notifyWhenPlayersFinished:(nonnull CHHapticEngineFinishedHandler)finishedHandler { Stop(__func__); }
- (nullable id<CHHapticPatternPlayer>)createPlayerWithPattern:(nonnull CHHapticPattern *)pattern error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable id<CHHapticAdvancedPatternPlayer>)createAdvancedPlayerWithPattern:(nonnull CHHapticPattern *)pattern error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (CHHapticAudioResourceID)registerAudioResource:(nonnull NSURL *)resourceURL options:(nonnull NSDictionary *)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)unregisterAudioResource:(CHHapticAudioResourceID)resourceID error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)playPatternFromURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)playPatternFromData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end

@implementation CHHapticEvent
- (CHHapticEventType)type { Stop(__func__); }
- (NSArray<CHHapticEventParameter *> *)eventParameters { Stop(__func__); }
- (NSTimeInterval)relativeTime { Stop(__func__); }
- (void)setRelativeTime:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (void)setDuration:(NSTimeInterval)value { Stop(__func__); }
- (nonnull instancetype)initWithEventType:(nonnull CHHapticEventType)type parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time { Stop(__func__); }
- (nonnull instancetype)initWithEventType:(nonnull CHHapticEventType)type parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time duration:(NSTimeInterval)duration { Stop(__func__); }
- (nonnull instancetype)initWithAudioResourceID:(CHHapticAudioResourceID)resID parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time { Stop(__func__); }
- (nonnull instancetype)initWithAudioResourceID:(CHHapticAudioResourceID)resID parameters:(nonnull NSArray<CHHapticEventParameter *> *)eventParams relativeTime:(NSTimeInterval)time duration:(NSTimeInterval)duration { Stop(__func__); }
@end

@implementation CHHapticEventParameter
- (CHHapticEventParameterID)parameterID { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticEventParameterID)parameterID value:(float)value { Stop(__func__); }
@end

@implementation CHHapticParameterCurve
- (CHHapticDynamicParameterID)parameterID { Stop(__func__); }
- (NSTimeInterval)relativeTime { Stop(__func__); }
- (void)setRelativeTime:(NSTimeInterval)value { Stop(__func__); }
- (NSArray<CHHapticParameterCurveControlPoint *> *)controlPoints { Stop(__func__); }
- (nonnull instancetype)initWithParameterID:(nonnull CHHapticDynamicParameterID)parameterID controlPoints:(nonnull NSArray<CHHapticParameterCurveControlPoint *> *)controlPoints relativeTime:(NSTimeInterval)relativeTime { Stop(__func__); }
@end

@implementation CHHapticParameterCurveControlPoint
- (NSTimeInterval)relativeTime { Stop(__func__); }
- (void)setRelativeTime:(NSTimeInterval)value { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
- (nonnull instancetype)initWithRelativeTime:(NSTimeInterval)time value:(float)value { Stop(__func__); }
@end

@implementation CHHapticPattern
- (NSTimeInterval)duration { Stop(__func__); }
- (nullable instancetype)initWithEvents:(nonnull NSArray<CHHapticEvent *> *)events parameters:(nonnull NSArray<CHHapticDynamicParameter *> *)parameters error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithEvents:(nonnull NSArray<CHHapticEvent *> *)events parameterCurves:(nonnull NSArray<CHHapticParameterCurve *> *)parameterCurves error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<CHHapticPatternKey,id> *)patternDict error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)ahapURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSDictionary<CHHapticPatternKey,id> *)exportDictionaryAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end
