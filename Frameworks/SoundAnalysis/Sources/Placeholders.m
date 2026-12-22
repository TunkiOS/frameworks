// Placeholder bodies for what SoundAnalysis declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SoundAnalysis/SoundAnalysis.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"CoreML\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SoundAnalysis: %s is not implemented\n", name);
    abort();
}


@implementation SNAudioFileAnalyzer
- (nullable instancetype)initWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)addRequest:(nonnull id<SNRequest>)request withObserver:(nonnull id<SNResultsObserving>)observer error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeRequest:(nonnull id<SNRequest>)request { Stop(__func__); }
- (void)removeAllRequests { Stop(__func__); }
- (void)analyze { Stop(__func__); }
- (void)analyzeWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
- (void)cancelAnalysis { Stop(__func__); }
@end

@implementation SNAudioStreamAnalyzer
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format { Stop(__func__); }
- (BOOL)addRequest:(nonnull id<SNRequest>)request withObserver:(nonnull id<SNResultsObserving>)observer error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeRequest:(nonnull id<SNRequest>)request { Stop(__func__); }
- (void)removeAllRequests { Stop(__func__); }
- (void)analyzeAudioBuffer:(nonnull AVAudioBuffer *)audioBuffer atAudioFramePosition:(AVAudioFramePosition)audioFramePosition { Stop(__func__); }
- (void)completeAnalysis { Stop(__func__); }
@end

@implementation SNClassification
- (NSString *)identifier { Stop(__func__); }
- (double)confidence { Stop(__func__); }
@end

@implementation SNClassificationResult
- (NSArray<SNClassification *> *)classifications { Stop(__func__); }
- (CMTimeRange)timeRange { Stop(__func__); }
- (nullable SNClassification *)classificationForIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
@end

@implementation SNClassifySoundRequest
- (double)overlapFactor { Stop(__func__); }
- (void)setOverlapFactor:(double)value { Stop(__func__); }
- (CMTime)windowDuration { Stop(__func__); }
- (void)setWindowDuration:(CMTime)value { Stop(__func__); }
- (SNTimeDurationConstraint *)windowDurationConstraint { Stop(__func__); }
- (NSArray<NSString *> *)knownClassifications { Stop(__func__); }
- (nullable instancetype)initWithMLModel:(nonnull MLModel *)mlModel error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithClassifierIdentifier:(nonnull SNClassifierIdentifier)classifierIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation SNTimeDurationConstraint
- (SNTimeDurationConstraintType)type { Stop(__func__); }
- (NSArray<NSValue *> *)enumeratedDurations { Stop(__func__); }
- (CMTimeRange)durationRange { Stop(__func__); }
- (nonnull instancetype)initWithEnumeratedDurations:(nonnull NSArray<NSValue *> *)enumeratedDurations { Stop(__func__); }
- (nonnull instancetype)initWithDurationRange:(CMTimeRange)durationRange { Stop(__func__); }
@end
