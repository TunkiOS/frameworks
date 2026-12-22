// Placeholder bodies for what AVFAudio declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AVFAudio/AVFAudio.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AudioToolbox\"");
__asm__(".linker_option \"-framework\", \"CoreMIDI\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AVFAudio: %s is not implemented\n", name);
    abort();
}


@implementation AVAUPresetEvent
- (nonnull instancetype)initWithScope:(UInt32)scope element:(UInt32)element dictionary:(nonnull NSDictionary *)presetDictionary { Stop(__func__); }
- (UInt32)scope { Stop(__func__); }
- (void)setScope:(UInt32)value { Stop(__func__); }
- (UInt32)element { Stop(__func__); }
- (void)setElement:(UInt32)value { Stop(__func__); }
- (NSDictionary *)presetDictionary { Stop(__func__); }
@end

@implementation AVAudioApplication
+ (AVAudioApplication *)sharedInstance { Stop(__func__); }
- (BOOL)setInputMuted:(BOOL)muted error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)isInputMuted { Stop(__func__); }
- (BOOL)setInputMuteStateChangeHandler:(BOOL (^ _Nullable)(BOOL))inputMuteHandler error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVAudioApplicationRecordPermission)recordPermission { Stop(__func__); }
+ (void)requestRecordPermissionWithCompletionHandler:(nonnull void (^)(BOOL))response { Stop(__func__); }
@end

@implementation AVAudioBuffer
- (AVAudioFormat *)format { Stop(__func__); }
- (const AudioBufferList *)audioBufferList { Stop(__func__); }
- (AudioBufferList *)mutableAudioBufferList { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVAudioChannelLayout
- (nullable instancetype)initWithLayoutTag:(AudioChannelLayoutTag)layoutTag { Stop(__func__); }
- (nonnull instancetype)initWithLayout:(nonnull const AudioChannelLayout *)layout { Stop(__func__); }
- (BOOL)isEqual:(nonnull id)object { Stop(__func__); }
+ (nonnull instancetype)layoutWithLayoutTag:(AudioChannelLayoutTag)layoutTag { Stop(__func__); }
+ (nonnull instancetype)layoutWithLayout:(nonnull const AudioChannelLayout *)layout { Stop(__func__); }
- (AudioChannelLayoutTag)layoutTag { Stop(__func__); }
- (const AudioChannelLayout *)layout { Stop(__func__); }
- (AVAudioChannelCount)channelCount { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVAudioCompressedBuffer
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity maximumPacketSize:(NSInteger)maximumPacketSize { Stop(__func__); }
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format packetCapacity:(AVAudioPacketCount)packetCapacity { Stop(__func__); }
- (AVAudioPacketCount)packetCapacity { Stop(__func__); }
- (AVAudioPacketCount)packetCount { Stop(__func__); }
- (void)setPacketCount:(AVAudioPacketCount)value { Stop(__func__); }
- (NSInteger)maximumPacketSize { Stop(__func__); }
- (void *)data { Stop(__func__); }
- (uint32_t)byteCapacity { Stop(__func__); }
- (uint32_t)byteLength { Stop(__func__); }
- (void)setByteLength:(uint32_t)value { Stop(__func__); }
- (AudioStreamPacketDescription *)packetDescriptions { Stop(__func__); }
- (AudioStreamPacketDependencyDescription *)packetDependencies { Stop(__func__); }
@end

@implementation AVAudioConnectionPoint
- (nonnull instancetype)initWithNode:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (AVAudioNode *)node { Stop(__func__); }
- (AVAudioNodeBus)bus { Stop(__func__); }
@end

@implementation AVAudioConverter
- (nullable instancetype)initFromFormat:(nonnull AVAudioFormat *)fromFormat toFormat:(nonnull AVAudioFormat *)toFormat { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (AVAudioFormat *)inputFormat { Stop(__func__); }
- (AVAudioFormat *)outputFormat { Stop(__func__); }
- (NSArray<NSNumber *> *)channelMap { Stop(__func__); }
- (void)setChannelMap:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSData *)magicCookie { Stop(__func__); }
- (void)setMagicCookie:(NSData *)value { Stop(__func__); }
- (BOOL)downmix { Stop(__func__); }
- (void)setDownmix:(BOOL)value { Stop(__func__); }
- (BOOL)dither { Stop(__func__); }
- (void)setDither:(BOOL)value { Stop(__func__); }
- (NSInteger)sampleRateConverterQuality { Stop(__func__); }
- (void)setSampleRateConverterQuality:(NSInteger)value { Stop(__func__); }
- (NSString *)sampleRateConverterAlgorithm { Stop(__func__); }
- (void)setSampleRateConverterAlgorithm:(NSString *)value { Stop(__func__); }
- (AVAudioConverterPrimeMethod)primeMethod { Stop(__func__); }
- (void)setPrimeMethod:(AVAudioConverterPrimeMethod)value { Stop(__func__); }
- (AVAudioConverterPrimeInfo)primeInfo { Stop(__func__); }
- (void)setPrimeInfo:(AVAudioConverterPrimeInfo)value { Stop(__func__); }
- (NSInteger)audioSyncPacketFrequency { Stop(__func__); }
- (void)setAudioSyncPacketFrequency:(NSInteger)value { Stop(__func__); }
- (AVAudioContentSource)contentSource { Stop(__func__); }
- (void)setContentSource:(AVAudioContentSource)value { Stop(__func__); }
- (AVAudioDynamicRangeControlConfiguration)dynamicRangeControlConfiguration { Stop(__func__); }
- (void)setDynamicRangeControlConfiguration:(AVAudioDynamicRangeControlConfiguration)value { Stop(__func__); }
- (BOOL)convertToBuffer:(nonnull AVAudioPCMBuffer *)outputBuffer fromBuffer:(nonnull const AVAudioPCMBuffer *)inputBuffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVAudioConverterOutputStatus)convertToBuffer:(nonnull AVAudioBuffer *)outputBuffer error:(NSError * _Nullable * _Nullable)outError withInputFromBlock:(nonnull AVAudioConverterInputBlock)inputBlock { Stop(__func__); }
- (NSInteger)bitRate { Stop(__func__); }
- (void)setBitRate:(NSInteger)value { Stop(__func__); }
- (NSString *)bitRateStrategy { Stop(__func__); }
- (void)setBitRateStrategy:(NSString *)value { Stop(__func__); }
- (NSInteger)maximumOutputPacketSize { Stop(__func__); }
- (NSArray<NSNumber *> *)availableEncodeBitRates { Stop(__func__); }
- (NSArray<NSNumber *> *)applicableEncodeBitRates { Stop(__func__); }
- (NSArray<NSNumber *> *)availableEncodeSampleRates { Stop(__func__); }
- (NSArray<NSNumber *> *)applicableEncodeSampleRates { Stop(__func__); }
- (NSArray<NSNumber *> *)availableEncodeChannelLayoutTags { Stop(__func__); }
@end

@implementation AVAudioEngine
- (nonnull instancetype)init { Stop(__func__); }
- (void)attachNode:(nonnull AVAudioNode *)node { Stop(__func__); }
- (void)detachNode:(nonnull AVAudioNode *)node { Stop(__func__); }
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format { Stop(__func__); }
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format { Stop(__func__); }
- (BOOL)connect:(nonnull AVAudioNode *)node1 to:(nonnull AVAudioNode *)node2 format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format { Stop(__func__); }
- (BOOL)connect:(nonnull AVAudioNode *)sourceNode toConnectionPoints:(nonnull NSArray<AVAudioConnectionPoint *> *)destNodes fromBus:(AVAudioNodeBus)sourceBus format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (void)disconnectNodeInput:(nonnull AVAudioNode *)node { Stop(__func__); }
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (void)disconnectNodeOutput:(nonnull AVAudioNode *)node { Stop(__func__); }
- (void)prepare { Stop(__func__); }
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (AVAudioConnectionPoint * _Nullable)inputConnectionPointForNode:(nonnull AVAudioNode *)node inputBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (nonnull NSArray<AVAudioConnectionPoint *> *)outputConnectionPointsForNode:(nonnull AVAudioNode *)node outputBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (MusicSequence)musicSequence { Stop(__func__); }
- (void)setMusicSequence:(MusicSequence)value { Stop(__func__); }
- (AVAudioOutputNode *)outputNode { Stop(__func__); }
- (AVAudioInputNode *)inputNode { Stop(__func__); }
- (AVAudioMixerNode *)mainMixerNode { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (BOOL)isAutoShutdownEnabled { Stop(__func__); }
- (void)setAutoShutdownEnabled:(BOOL)value { Stop(__func__); }
- (NSSet<AVAudioNode *> *)attachedNodes { Stop(__func__); }
- (BOOL)enableManualRenderingMode:(AVAudioEngineManualRenderingMode)mode format:(nonnull AVAudioFormat *)pcmFormat maximumFrameCount:(AVAudioFrameCount)maximumFrameCount error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)disableManualRenderingMode { Stop(__func__); }
- (AVAudioEngineManualRenderingStatus)renderOffline:(AVAudioFrameCount)numberOfFrames toBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVAudioEngineManualRenderingBlock)manualRenderingBlock { Stop(__func__); }
- (BOOL)isInManualRenderingMode { Stop(__func__); }
- (AVAudioEngineManualRenderingMode)manualRenderingMode { Stop(__func__); }
- (AVAudioFormat *)manualRenderingFormat { Stop(__func__); }
- (AVAudioFrameCount)manualRenderingMaximumFrameCount { Stop(__func__); }
- (AVAudioFramePosition)manualRenderingSampleTime { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode to:(nonnull AVAudioNode *)destinationNode format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format block:(AUMIDIOutputEventBlock _Nullable)tapBlock { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListBlock:(AUMIDIEventListBlock _Nullable)tapBlock { Stop(__func__); }
- (void)connectMIDI:(nonnull AVAudioNode *)sourceNode toNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes format:(AVAudioFormat * _Nullable)format eventListProvider:(AVMIDIEventListBlock _Nullable)tapBlock { Stop(__func__); }
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode from:(nonnull AVAudioNode *)destinationNode { Stop(__func__); }
- (void)disconnectMIDI:(nonnull AVAudioNode *)sourceNode fromNodes:(nonnull NSArray<AVAudioNode *> *)destinationNodes { Stop(__func__); }
- (void)disconnectMIDIInput:(nonnull AVAudioNode *)node { Stop(__func__); }
- (void)disconnectMIDIOutput:(nonnull AVAudioNode *)node { Stop(__func__); }
@end

@implementation AVAudioEnvironmentDistanceAttenuationParameters
- (AVAudioEnvironmentDistanceAttenuationModel)distanceAttenuationModel { Stop(__func__); }
- (void)setDistanceAttenuationModel:(AVAudioEnvironmentDistanceAttenuationModel)value { Stop(__func__); }
- (float)referenceDistance { Stop(__func__); }
- (void)setReferenceDistance:(float)value { Stop(__func__); }
- (float)maximumDistance { Stop(__func__); }
- (void)setMaximumDistance:(float)value { Stop(__func__); }
- (float)rolloffFactor { Stop(__func__); }
- (void)setRolloffFactor:(float)value { Stop(__func__); }
@end

@implementation AVAudioEnvironmentNode
- (nonnull instancetype)init { Stop(__func__); }
- (AVAudioEnvironmentOutputType)outputType { Stop(__func__); }
- (void)setOutputType:(AVAudioEnvironmentOutputType)value { Stop(__func__); }
- (float)outputVolume { Stop(__func__); }
- (void)setOutputVolume:(float)value { Stop(__func__); }
- (AVAudioNodeBus)nextAvailableInputBus { Stop(__func__); }
- (AVAudio3DPoint)listenerPosition { Stop(__func__); }
- (void)setListenerPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (AVAudio3DVectorOrientation)listenerVectorOrientation { Stop(__func__); }
- (void)setListenerVectorOrientation:(AVAudio3DVectorOrientation)value { Stop(__func__); }
- (AVAudio3DAngularOrientation)listenerAngularOrientation { Stop(__func__); }
- (void)setListenerAngularOrientation:(AVAudio3DAngularOrientation)value { Stop(__func__); }
- (AVAudioEnvironmentDistanceAttenuationParameters *)distanceAttenuationParameters { Stop(__func__); }
- (AVAudioEnvironmentReverbParameters *)reverbParameters { Stop(__func__); }
- (NSArray<NSNumber *> *)applicableRenderingAlgorithms { Stop(__func__); }
- (BOOL)isListenerHeadTrackingEnabled { Stop(__func__); }
- (void)setListenerHeadTrackingEnabled:(BOOL)value { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioEnvironmentReverbParameters
- (BOOL)enable { Stop(__func__); }
- (void)setEnable:(BOOL)value { Stop(__func__); }
- (float)level { Stop(__func__); }
- (void)setLevel:(float)value { Stop(__func__); }
- (AVAudioUnitEQFilterParameters *)filterParameters { Stop(__func__); }
- (void)loadFactoryReverbPreset:(AVAudioUnitReverbPreset)preset { Stop(__func__); }
@end

@implementation AVAudioFile
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initForReading:(nonnull NSURL *)fileURL commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initForWriting:(nonnull NSURL *)fileURL settings:(nonnull NSDictionary<NSString *,id> *)settings commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)close { Stop(__func__); }
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)readIntoBuffer:(nonnull AVAudioPCMBuffer *)buffer frameCount:(AVAudioFrameCount)frames error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)writeFromBuffer:(nonnull const AVAudioPCMBuffer *)buffer error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)isOpen { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (AVAudioFormat *)fileFormat { Stop(__func__); }
- (AVAudioFormat *)processingFormat { Stop(__func__); }
- (AVAudioFramePosition)length { Stop(__func__); }
- (AVAudioFramePosition)framePosition { Stop(__func__); }
- (void)setFramePosition:(AVAudioFramePosition)value { Stop(__func__); }
@end

@implementation AVAudioFormat
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd { Stop(__func__); }
- (nullable instancetype)initWithStreamDescription:(nonnull const AudioStreamBasicDescription *)asbd channelLayout:(AVAudioChannelLayout * _Nullable)layout { Stop(__func__); }
- (nullable instancetype)initStandardFormatWithSampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels { Stop(__func__); }
- (nonnull instancetype)initStandardFormatWithSampleRate:(double)sampleRate channelLayout:(nonnull AVAudioChannelLayout *)layout { Stop(__func__); }
- (nullable instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels interleaved:(BOOL)interleaved { Stop(__func__); }
- (nonnull instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate interleaved:(BOOL)interleaved channelLayout:(nonnull AVAudioChannelLayout *)layout { Stop(__func__); }
- (nullable instancetype)initWithSettings:(nonnull NSDictionary<NSString *,id> *)settings { Stop(__func__); }
- (nonnull instancetype)initWithCMAudioFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription { Stop(__func__); }
- (nullable instancetype)initWithFormatDescription:(nonnull CMAudioFormatDescriptionRef)formatDescription { Stop(__func__); }
- (BOOL)isEqual:(nonnull id)object { Stop(__func__); }
- (BOOL)isStandard { Stop(__func__); }
- (AVAudioCommonFormat)commonFormat { Stop(__func__); }
- (AVAudioChannelCount)channelCount { Stop(__func__); }
- (double)sampleRate { Stop(__func__); }
- (BOOL)isInterleaved { Stop(__func__); }
- (const AudioStreamBasicDescription *)streamDescription { Stop(__func__); }
- (AVAudioChannelLayout *)channelLayout { Stop(__func__); }
- (NSData *)magicCookie { Stop(__func__); }
- (void)setMagicCookie:(NSData *)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)settings { Stop(__func__); }
- (CMAudioFormatDescriptionRef)formatDescription { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVAudioIONode
- (NSTimeInterval)presentationLatency { Stop(__func__); }
- (AudioUnit)audioUnit { Stop(__func__); }
- (BOOL)isVoiceProcessingEnabled { Stop(__func__); }
- (BOOL)setVoiceProcessingEnabled:(BOOL)enabled error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
@end

@implementation AVAudioInputNode
- (BOOL)setManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlock)block { Stop(__func__); }
- (BOOL)setRealtimeSafeManualRenderingInputPCMFormat:(nonnull AVAudioFormat *)format inputBlock:(nonnull AVAudioIONodeInputBlockRealtimeSafe)block { Stop(__func__); }
- (BOOL)isVoiceProcessingBypassed { Stop(__func__); }
- (void)setVoiceProcessingBypassed:(BOOL)value { Stop(__func__); }
- (BOOL)isVoiceProcessingAGCEnabled { Stop(__func__); }
- (void)setVoiceProcessingAGCEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isVoiceProcessingInputMuted { Stop(__func__); }
- (void)setVoiceProcessingInputMuted:(BOOL)value { Stop(__func__); }
- (BOOL)setMutedSpeechActivityEventListener:(nullable void (^)(AVAudioVoiceProcessingSpeechActivityEvent))listenerBlock { Stop(__func__); }
- (AVAudioVoiceProcessingOtherAudioDuckingConfiguration)voiceProcessingOtherAudioDuckingConfiguration { Stop(__func__); }
- (void)setVoiceProcessingOtherAudioDuckingConfiguration:(AVAudioVoiceProcessingOtherAudioDuckingConfiguration)value { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioMixerNode
- (nonnull instancetype)init { Stop(__func__); }
- (float)outputVolume { Stop(__func__); }
- (void)setOutputVolume:(float)value { Stop(__func__); }
- (AVAudioNodeBus)nextAvailableInputBus { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioMixingDestination
- (AVAudioConnectionPoint *)connectionPoint { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioNode
- (void)reset { Stop(__func__); }
- (nonnull AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (nonnull AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (nullable NSString *)nameForInputBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (nullable NSString *)nameForOutputBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (void)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format block:(nonnull AVAudioNodeTapBlock)tapBlock { Stop(__func__); }
- (BOOL)installTapOnBus:(AVAudioNodeBus)bus bufferSize:(AVAudioFrameCount)bufferSize format:(AVAudioFormat * _Nullable)format error:(NSError * _Nullable * _Nullable)outError block:(nonnull AVAudioNodeTapBlock)tapBlock { Stop(__func__); }
- (void)removeTapOnBus:(AVAudioNodeBus)bus { Stop(__func__); }
- (AVAudioEngine *)engine { Stop(__func__); }
- (NSUInteger)numberOfInputs { Stop(__func__); }
- (NSUInteger)numberOfOutputs { Stop(__func__); }
- (AVAudioTime *)lastRenderTime { Stop(__func__); }
- (AUAudioUnit *)AUAudioUnit { Stop(__func__); }
- (NSTimeInterval)latency { Stop(__func__); }
- (NSTimeInterval)outputPresentationLatency { Stop(__func__); }
@end

@implementation AVAudioOutputNode
@end

@implementation AVAudioPCMBuffer
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format frameCapacity:(AVAudioFrameCount)frameCapacity { Stop(__func__); }
- (nullable instancetype)initWithPCMFormat:(nonnull AVAudioFormat *)format bufferListNoCopy:(nonnull const AudioBufferList *)bufferList deallocator:(nullable void (^)(const AudioBufferList * _Nonnull))deallocator { Stop(__func__); }
- (AVAudioFrameCount)frameCapacity { Stop(__func__); }
- (AVAudioFrameCount)frameLength { Stop(__func__); }
- (void)setFrameLength:(AVAudioFrameCount)value { Stop(__func__); }
- (NSUInteger)stride { Stop(__func__); }
- (float *const _Nonnull *)floatChannelData { Stop(__func__); }
- (int16_t *const _Nonnull *)int16ChannelData { Stop(__func__); }
- (int32_t *const _Nonnull *)int32ChannelData { Stop(__func__); }
@end

@implementation AVAudioPlayer
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data fileTypeHint:(NSString * _Nullable)utiString error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)prepareToPlay { Stop(__func__); }
- (BOOL)play { Stop(__func__); }
- (BOOL)playAtTime:(NSTimeInterval)time { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (NSUInteger)numberOfChannels { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (NSString *)currentDevice { Stop(__func__); }
- (void)setCurrentDevice:(NSString *)value { Stop(__func__); }
- (id<AVAudioPlayerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVAudioPlayerDelegate>)value { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (void)setVolume:(float)volume fadeDuration:(NSTimeInterval)duration { Stop(__func__); }
- (BOOL)enableRate { Stop(__func__); }
- (void)setEnableRate:(BOOL)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (void)setCurrentTime:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)deviceCurrentTime { Stop(__func__); }
- (NSInteger)numberOfLoops { Stop(__func__); }
- (void)setNumberOfLoops:(NSInteger)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)settings { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
- (BOOL)isMeteringEnabled { Stop(__func__); }
- (void)setMeteringEnabled:(BOOL)value { Stop(__func__); }
- (void)updateMeters { Stop(__func__); }
- (float)peakPowerForChannel:(NSUInteger)channelNumber { Stop(__func__); }
- (float)averagePowerForChannel:(NSUInteger)channelNumber { Stop(__func__); }
@end

@implementation AVAudioPlayerNode
- (nonnull instancetype)init { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(AVAudioTime * _Nullable)when options:(AVAudioPlayerNodeBufferOptions)options completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleFile:(nonnull AVAudioFile *)file atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionHandler:(AVAudioNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)scheduleSegment:(nonnull AVAudioFile *)file startingFrame:(AVAudioFramePosition)startFrame frameCount:(AVAudioFrameCount)numberFrames atTime:(AVAudioTime * _Nullable)when completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)prepareWithFrameCount:(AVAudioFrameCount)frameCount { Stop(__func__); }
- (void)play { Stop(__func__); }
- (BOOL)playAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)playAtTime:(AVAudioTime * _Nullable)when { Stop(__func__); }
- (BOOL)playAtTime:(AVAudioTime * _Nullable)when error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (AVAudioTime * _Nullable)nodeTimeForPlayerTime:(nonnull AVAudioTime *)playerTime { Stop(__func__); }
- (AVAudioTime * _Nullable)playerTimeForNodeTime:(nonnull AVAudioTime *)nodeTime { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioRecorder
- (nullable instancetype)initWithURL:(nonnull NSURL *)url settings:(nonnull NSDictionary<NSString *,id> *)settings error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithURL:(nonnull NSURL *)url format:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)prepareToRecord { Stop(__func__); }
- (BOOL)record { Stop(__func__); }
- (BOOL)recordAtTime:(NSTimeInterval)time { Stop(__func__); }
- (BOOL)recordForDuration:(NSTimeInterval)duration { Stop(__func__); }
- (BOOL)recordAtTime:(NSTimeInterval)time forDuration:(NSTimeInterval)duration { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (BOOL)deleteRecording { Stop(__func__); }
- (BOOL)isRecording { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (NSDictionary<NSString *,id> *)settings { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
- (id<AVAudioRecorderDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVAudioRecorderDelegate>)value { Stop(__func__); }
- (NSTimeInterval)currentTime { Stop(__func__); }
- (NSTimeInterval)deviceCurrentTime { Stop(__func__); }
- (BOOL)isMeteringEnabled { Stop(__func__); }
- (void)setMeteringEnabled:(BOOL)value { Stop(__func__); }
- (void)updateMeters { Stop(__func__); }
- (float)peakPowerForChannel:(NSUInteger)channelNumber { Stop(__func__); }
- (float)averagePowerForChannel:(NSUInteger)channelNumber { Stop(__func__); }
@end

@implementation AVAudioRoutingArbiter
+ (AVAudioRoutingArbiter *)sharedRoutingArbiter { Stop(__func__); }
- (void)beginArbitrationWithCategory:(AVAudioRoutingArbitrationCategory)category completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler { Stop(__func__); }
- (void)leaveArbitration { Stop(__func__); }
@end

@implementation AVAudioSequencer
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithAudioEngine:(nonnull AVAudioEngine *)engine { Stop(__func__); }
- (BOOL)loadFromURL:(nonnull NSURL *)fileURL options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)loadFromData:(nonnull NSData *)data options:(AVMusicSequenceLoadOptions)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)fileURL SMPTEResolution:(NSInteger)resolution replaceExisting:(BOOL)replace error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull NSData *)dataWithSMPTEResolution:(NSInteger)SMPTEResolution error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSTimeInterval)secondsForBeats:(AVMusicTimeStamp)beats { Stop(__func__); }
- (AVMusicTimeStamp)beatsForSeconds:(NSTimeInterval)seconds { Stop(__func__); }
- (void)reverseEvents { Stop(__func__); }
- (nonnull AVMusicTrack *)createAndAppendTrack { Stop(__func__); }
- (BOOL)removeTrack:(nonnull AVMusicTrack *)track { Stop(__func__); }
- (void)setUserCallback:(AVAudioSequencerUserCallback _Nullable)userCallback { Stop(__func__); }
- (NSArray<AVMusicTrack *> *)tracks { Stop(__func__); }
- (AVMusicTrack *)tempoTrack { Stop(__func__); }
- (NSDictionary<NSString *,id> *)userInfo { Stop(__func__); }
- (NSTimeInterval)currentPositionInSeconds { Stop(__func__); }
- (void)setCurrentPositionInSeconds:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)currentPositionInBeats { Stop(__func__); }
- (void)setCurrentPositionInBeats:(NSTimeInterval)value { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (UInt64)hostTimeForBeats:(AVMusicTimeStamp)inBeats error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AVMusicTimeStamp)beatsForHostTime:(UInt64)inHostTime error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)prepareToPlay { Stop(__func__); }
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)stop { Stop(__func__); }
@end

@implementation AVAudioSessionCapability
- (BOOL)isSupported { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
@end

@implementation AVAudioSinkNode
- (nonnull instancetype)initWithReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlock)block { Stop(__func__); }
- (nonnull instancetype)initWithRealtimeSafeReceiverBlock:(nonnull AVAudioSinkNodeReceiverBlockRealtimeSafe)block { Stop(__func__); }
@end

@implementation AVAudioSourceNode
- (nonnull instancetype)initWithRenderBlock:(nonnull AVAudioSourceNodeRenderBlock)block { Stop(__func__); }
- (nonnull instancetype)initWithRealtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block { Stop(__func__); }
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format renderBlock:(nonnull AVAudioSourceNodeRenderBlock)block { Stop(__func__); }
- (nonnull instancetype)initWithFormat:(nonnull AVAudioFormat *)format realtimeSafeRenderBlock:(nonnull AVAudioSourceNodeRenderBlockRealtimeSafe)block { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioTime
- (nonnull instancetype)initWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate { Stop(__func__); }
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime { Stop(__func__); }
- (nonnull instancetype)initWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { Stop(__func__); }
- (nonnull instancetype)initWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { Stop(__func__); }
+ (nonnull instancetype)timeWithAudioTimeStamp:(nonnull const AudioTimeStamp *)ts sampleRate:(double)sampleRate { Stop(__func__); }
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime { Stop(__func__); }
+ (nonnull instancetype)timeWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { Stop(__func__); }
+ (nonnull instancetype)timeWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { Stop(__func__); }
+ (uint64_t)hostTimeForSeconds:(NSTimeInterval)seconds { Stop(__func__); }
+ (NSTimeInterval)secondsForHostTime:(uint64_t)hostTime { Stop(__func__); }
- (nullable AVAudioTime *)extrapolateTimeFromAnchor:(nonnull AVAudioTime *)anchorTime { Stop(__func__); }
- (BOOL)isHostTimeValid { Stop(__func__); }
- (uint64_t)hostTime { Stop(__func__); }
- (BOOL)isSampleTimeValid { Stop(__func__); }
- (AVAudioFramePosition)sampleTime { Stop(__func__); }
- (double)sampleRate { Stop(__func__); }
- (AudioTimeStamp)audioTimeStamp { Stop(__func__); }
@end

@implementation AVAudioUnit
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)audioComponentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(__kindof AVAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)loadAudioUnitPresetAtURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AudioComponentDescription)audioComponentDescription { Stop(__func__); }
- (AudioUnit)audioUnit { Stop(__func__); }
- (AUAudioUnit *)AUAudioUnit { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)manufacturerName { Stop(__func__); }
- (NSUInteger)version { Stop(__func__); }
@end

@implementation AVAudioUnitComponent
- (NSString *)name { Stop(__func__); }
- (NSString *)typeName { Stop(__func__); }
- (NSString *)localizedTypeName { Stop(__func__); }
- (NSString *)manufacturerName { Stop(__func__); }
- (NSUInteger)version { Stop(__func__); }
- (NSString *)versionString { Stop(__func__); }
- (NSURL *)componentURL { Stop(__func__); }
- (NSArray<NSNumber *> *)availableArchitectures { Stop(__func__); }
- (BOOL)isSandboxSafe { Stop(__func__); }
- (BOOL)hasMIDIInput { Stop(__func__); }
- (BOOL)hasMIDIOutput { Stop(__func__); }
- (AudioComponent)audioComponent { Stop(__func__); }
- (NSArray<NSString *> *)userTagNames { Stop(__func__); }
- (void)setUserTagNames:(NSArray<NSString *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)allTagNames { Stop(__func__); }
- (AudioComponentDescription)audioComponentDescription { Stop(__func__); }
- (NSURL *)iconURL { Stop(__func__); }
- (NSImage *)icon { Stop(__func__); }
- (BOOL)passesAUVal { Stop(__func__); }
- (BOOL)hasCustomView { Stop(__func__); }
- (NSDictionary<NSString *,id> *)configurationDictionary { Stop(__func__); }
- (BOOL)supportsNumberInputChannels:(NSInteger)numInputChannels outputChannels:(NSInteger)numOutputChannels { Stop(__func__); }
@end

@implementation AVAudioUnitComponentManager
- (NSArray<NSString *> *)tagNames { Stop(__func__); }
- (NSArray<NSString *> *)standardLocalizedTagNames { Stop(__func__); }
+ (nonnull instancetype)sharedAudioUnitComponentManager { Stop(__func__); }
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingPredicate:(nonnull NSPredicate *)predicate { Stop(__func__); }
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsPassingTest:(nonnull BOOL (^)(AVAudioUnitComponent * _Nonnull __strong, BOOL * _Nonnull))testHandler { Stop(__func__); }
- (nonnull NSArray<AVAudioUnitComponent *> *)componentsMatchingDescription:(AudioComponentDescription)desc { Stop(__func__); }
@end

@implementation AVAudioUnitDelay
- (NSTimeInterval)delayTime { Stop(__func__); }
- (void)setDelayTime:(NSTimeInterval)value { Stop(__func__); }
- (float)feedback { Stop(__func__); }
- (void)setFeedback:(float)value { Stop(__func__); }
- (float)lowPassCutoff { Stop(__func__); }
- (void)setLowPassCutoff:(float)value { Stop(__func__); }
- (float)wetDryMix { Stop(__func__); }
- (void)setWetDryMix:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitDistortion
- (void)loadFactoryPreset:(AVAudioUnitDistortionPreset)preset { Stop(__func__); }
- (float)preGain { Stop(__func__); }
- (void)setPreGain:(float)value { Stop(__func__); }
- (float)wetDryMix { Stop(__func__); }
- (void)setWetDryMix:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitEQ
- (nonnull instancetype)initWithNumberOfBands:(NSUInteger)numberOfBands { Stop(__func__); }
- (NSArray<AVAudioUnitEQFilterParameters *> *)bands { Stop(__func__); }
- (float)globalGain { Stop(__func__); }
- (void)setGlobalGain:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitEQFilterParameters
- (AVAudioUnitEQFilterType)filterType { Stop(__func__); }
- (void)setFilterType:(AVAudioUnitEQFilterType)value { Stop(__func__); }
- (float)frequency { Stop(__func__); }
- (void)setFrequency:(float)value { Stop(__func__); }
- (float)bandwidth { Stop(__func__); }
- (void)setBandwidth:(float)value { Stop(__func__); }
- (float)gain { Stop(__func__); }
- (void)setGain:(float)value { Stop(__func__); }
- (BOOL)bypass { Stop(__func__); }
- (void)setBypass:(BOOL)value { Stop(__func__); }
@end

@implementation AVAudioUnitEffect
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)audioComponentDescription { Stop(__func__); }
- (BOOL)bypass { Stop(__func__); }
- (void)setBypass:(BOOL)value { Stop(__func__); }
@end

@implementation AVAudioUnitGenerator
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)audioComponentDescription { Stop(__func__); }
- (BOOL)bypass { Stop(__func__); }
- (void)setBypass:(BOOL)value { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitMIDIInstrument
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description { Stop(__func__); }
- (void)startNote:(uint8_t)note withVelocity:(uint8_t)velocity onChannel:(uint8_t)channel { Stop(__func__); }
- (void)stopNote:(uint8_t)note onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendController:(uint8_t)controller withValue:(uint8_t)value onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendPitchBend:(uint16_t)pitchbend onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendPressure:(uint8_t)pressure onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendPressureForKey:(uint8_t)key withValue:(uint8_t)value onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendProgramChange:(uint8_t)program onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendProgramChange:(uint8_t)program bankMSB:(uint8_t)bankMSB bankLSB:(uint8_t)bankLSB onChannel:(uint8_t)channel { Stop(__func__); }
- (void)sendMIDIEvent:(uint8_t)midiStatus data1:(uint8_t)data1 data2:(uint8_t)data2 { Stop(__func__); }
- (void)sendMIDIEvent:(uint8_t)midiStatus data1:(uint8_t)data1 { Stop(__func__); }
- (void)sendMIDISysExEvent:(nonnull NSData *)midiData { Stop(__func__); }
- (void)sendMIDIEventList:(nonnull const struct MIDIEventList *)eventList { Stop(__func__); }
- (float)pan { Stop(__func__); }
- (void)setPan:(float)value { Stop(__func__); }
- (AVAudio3DMixingRenderingAlgorithm)renderingAlgorithm { Stop(__func__); }
- (void)setRenderingAlgorithm:(AVAudio3DMixingRenderingAlgorithm)value { Stop(__func__); }
- (AVAudio3DMixingSourceMode)sourceMode { Stop(__func__); }
- (void)setSourceMode:(AVAudio3DMixingSourceMode)value { Stop(__func__); }
- (AVAudio3DMixingPointSourceInHeadMode)pointSourceInHeadMode { Stop(__func__); }
- (void)setPointSourceInHeadMode:(AVAudio3DMixingPointSourceInHeadMode)value { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)reverbBlend { Stop(__func__); }
- (void)setReverbBlend:(float)value { Stop(__func__); }
- (float)obstruction { Stop(__func__); }
- (void)setObstruction:(float)value { Stop(__func__); }
- (float)occlusion { Stop(__func__); }
- (void)setOcclusion:(float)value { Stop(__func__); }
- (AVAudio3DPoint)position { Stop(__func__); }
- (void)setPosition:(AVAudio3DPoint)value { Stop(__func__); }
- (nullable AVAudioMixingDestination *)destinationForMixer:(nonnull AVAudioNode *)mixer bus:(AVAudioNodeBus)bus { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitReverb
- (void)loadFactoryPreset:(AVAudioUnitReverbPreset)preset { Stop(__func__); }
- (float)wetDryMix { Stop(__func__); }
- (void)setWetDryMix:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitSampler
- (BOOL)loadSoundBankInstrumentAtURL:(nonnull NSURL *)bankURL program:(uint8_t)program bankMSB:(uint8_t)bankMSB bankLSB:(uint8_t)bankLSB error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)loadInstrumentAtURL:(nonnull NSURL *)instrumentURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)loadAudioFilesAtURLs:(nonnull NSArray<NSURL *> *)audioFiles error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (float)stereoPan { Stop(__func__); }
- (void)setStereoPan:(float)value { Stop(__func__); }
- (float)overallGain { Stop(__func__); }
- (void)setOverallGain:(float)value { Stop(__func__); }
- (float)masterGain { Stop(__func__); }
- (void)setMasterGain:(float)value { Stop(__func__); }
- (float)globalTuning { Stop(__func__); }
- (void)setGlobalTuning:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitTimeEffect
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)audioComponentDescription { Stop(__func__); }
- (BOOL)bypass { Stop(__func__); }
- (void)setBypass:(BOOL)value { Stop(__func__); }
@end

@implementation AVAudioUnitTimePitch
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)pitch { Stop(__func__); }
- (void)setPitch:(float)value { Stop(__func__); }
- (float)overlap { Stop(__func__); }
- (void)setOverlap:(float)value { Stop(__func__); }
@end

@implementation AVAudioUnitVarispeed
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
@end

@implementation AVExtendedNoteOnEvent
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration { Stop(__func__); }
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity instrumentID:(UInt32)instrumentID groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration { Stop(__func__); }
- (float)midiNote { Stop(__func__); }
- (void)setMidiNote:(float)value { Stop(__func__); }
- (float)velocity { Stop(__func__); }
- (void)setVelocity:(float)value { Stop(__func__); }
- (UInt32)instrumentID { Stop(__func__); }
- (void)setInstrumentID:(UInt32)value { Stop(__func__); }
- (UInt32)groupID { Stop(__func__); }
- (void)setGroupID:(UInt32)value { Stop(__func__); }
- (AVMusicTimeStamp)duration { Stop(__func__); }
- (void)setDuration:(AVMusicTimeStamp)value { Stop(__func__); }
@end

@implementation AVExtendedTempoEvent
- (nonnull instancetype)initWithTempo:(double)tempo { Stop(__func__); }
- (double)tempo { Stop(__func__); }
- (void)setTempo:(double)value { Stop(__func__); }
@end

@implementation AVMIDIChannelEvent
- (UInt32)channel { Stop(__func__); }
- (void)setChannel:(UInt32)value { Stop(__func__); }
@end

@implementation AVMIDIChannelPressureEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel pressure:(UInt32)pressure { Stop(__func__); }
- (UInt32)pressure { Stop(__func__); }
- (void)setPressure:(UInt32)value { Stop(__func__); }
@end

@implementation AVMIDIControlChangeEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel messageType:(AVMIDIControlChangeMessageType)messageType value:(UInt32)value { Stop(__func__); }
- (AVMIDIControlChangeMessageType)messageType { Stop(__func__); }
- (UInt32)value { Stop(__func__); }
@end

@implementation AVMIDIMetaEvent
- (nonnull instancetype)initWithType:(AVMIDIMetaEventType)type data:(nonnull NSData *)data { Stop(__func__); }
- (AVMIDIMetaEventType)type { Stop(__func__); }
@end

@implementation AVMIDINoteEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)keyNum velocity:(UInt32)velocity duration:(AVMusicTimeStamp)duration { Stop(__func__); }
- (UInt32)channel { Stop(__func__); }
- (void)setChannel:(UInt32)value { Stop(__func__); }
- (UInt32)key { Stop(__func__); }
- (void)setKey:(UInt32)value { Stop(__func__); }
- (UInt32)velocity { Stop(__func__); }
- (void)setVelocity:(UInt32)value { Stop(__func__); }
- (AVMusicTimeStamp)duration { Stop(__func__); }
- (void)setDuration:(AVMusicTimeStamp)value { Stop(__func__); }
@end

@implementation AVMIDIPitchBendEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel value:(UInt32)value { Stop(__func__); }
- (UInt32)value { Stop(__func__); }
- (void)setValue:(UInt32)value { Stop(__func__); }
@end

@implementation AVMIDIPlayer
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)inURL soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithData:(nonnull NSData *)data soundBankURL:(NSURL * _Nullable)bankURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)prepareToPlay { Stop(__func__); }
- (void)play:(AVMIDIPlayerCompletionHandler _Nullable)completionHandler { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (BOOL)isPlaying { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (NSTimeInterval)currentPosition { Stop(__func__); }
- (void)setCurrentPosition:(NSTimeInterval)value { Stop(__func__); }
@end

@implementation AVMIDIPolyPressureEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)key pressure:(UInt32)pressure { Stop(__func__); }
- (UInt32)key { Stop(__func__); }
- (void)setKey:(UInt32)value { Stop(__func__); }
- (UInt32)pressure { Stop(__func__); }
- (void)setPressure:(UInt32)value { Stop(__func__); }
@end

@implementation AVMIDIProgramChangeEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel programNumber:(UInt32)programNumber { Stop(__func__); }
- (UInt32)programNumber { Stop(__func__); }
- (void)setProgramNumber:(UInt32)value { Stop(__func__); }
@end

@implementation AVMIDISysexEvent
- (nonnull instancetype)initWithData:(nonnull NSData *)data { Stop(__func__); }
- (UInt32)sizeInBytes { Stop(__func__); }
@end

@implementation AVMusicEvent
@end

@implementation AVMusicTrack
- (AVAudioUnit *)destinationAudioUnit { Stop(__func__); }
- (void)setDestinationAudioUnit:(AVAudioUnit *)value { Stop(__func__); }
- (MIDIEndpointRef)destinationMIDIEndpoint { Stop(__func__); }
- (void)setDestinationMIDIEndpoint:(MIDIEndpointRef)value { Stop(__func__); }
- (AVBeatRange)loopRange { Stop(__func__); }
- (void)setLoopRange:(AVBeatRange)value { Stop(__func__); }
- (BOOL)isLoopingEnabled { Stop(__func__); }
- (void)setLoopingEnabled:(BOOL)value { Stop(__func__); }
- (NSInteger)numberOfLoops { Stop(__func__); }
- (void)setNumberOfLoops:(NSInteger)value { Stop(__func__); }
- (AVMusicTimeStamp)offsetTime { Stop(__func__); }
- (void)setOffsetTime:(AVMusicTimeStamp)value { Stop(__func__); }
- (BOOL)isMuted { Stop(__func__); }
- (void)setMuted:(BOOL)value { Stop(__func__); }
- (BOOL)isSoloed { Stop(__func__); }
- (void)setSoloed:(BOOL)value { Stop(__func__); }
- (AVMusicTimeStamp)lengthInBeats { Stop(__func__); }
- (void)setLengthInBeats:(AVMusicTimeStamp)value { Stop(__func__); }
- (NSTimeInterval)lengthInSeconds { Stop(__func__); }
- (void)setLengthInSeconds:(NSTimeInterval)value { Stop(__func__); }
- (NSUInteger)timeResolution { Stop(__func__); }
- (BOOL)usesAutomatedParameters { Stop(__func__); }
- (void)setUsesAutomatedParameters:(BOOL)value { Stop(__func__); }
- (void)addEvent:(nonnull AVMusicEvent *)event atBeat:(AVMusicTimeStamp)beat { Stop(__func__); }
- (void)moveEventsInRange:(AVBeatRange)range byAmount:(AVMusicTimeStamp)beatAmount { Stop(__func__); }
- (void)clearEventsInRange:(AVBeatRange)range { Stop(__func__); }
- (void)cutEventsInRange:(AVBeatRange)range { Stop(__func__); }
- (void)copyEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack insertAtBeat:(AVMusicTimeStamp)insertStartBeat { Stop(__func__); }
- (void)copyAndMergeEventsInRange:(AVBeatRange)range fromTrack:(nonnull AVMusicTrack *)sourceTrack mergeAtBeat:(AVMusicTimeStamp)mergeStartBeat { Stop(__func__); }
- (void)enumerateEventsInRange:(AVBeatRange)range usingBlock:(nonnull AVMusicEventEnumerationBlock)block { Stop(__func__); }
@end

@implementation AVMusicUserEvent
- (nonnull instancetype)initWithData:(nonnull NSData *)data { Stop(__func__); }
- (UInt32)sizeInBytes { Stop(__func__); }
@end

@implementation AVParameterEvent
- (nonnull instancetype)initWithParameterID:(UInt32)parameterID scope:(UInt32)scope element:(UInt32)element value:(float)value { Stop(__func__); }
- (UInt32)parameterID { Stop(__func__); }
- (void)setParameterID:(UInt32)value { Stop(__func__); }
- (UInt32)scope { Stop(__func__); }
- (void)setScope:(UInt32)value { Stop(__func__); }
- (UInt32)element { Stop(__func__); }
- (void)setElement:(UInt32)value { Stop(__func__); }
- (float)value { Stop(__func__); }
- (void)setValue:(float)value { Stop(__func__); }
@end

@implementation AVSpeechSynthesisMarker
- (AVSpeechSynthesisMarkerMark)mark { Stop(__func__); }
- (void)setMark:(AVSpeechSynthesisMarkerMark)value { Stop(__func__); }
- (NSUInteger)byteSampleOffset { Stop(__func__); }
- (void)setByteSampleOffset:(NSUInteger)value { Stop(__func__); }
- (NSRange)textRange { Stop(__func__); }
- (void)setTextRange:(NSRange)value { Stop(__func__); }
- (NSString *)bookmarkName { Stop(__func__); }
- (void)setBookmarkName:(NSString *)value { Stop(__func__); }
- (NSString *)phoneme { Stop(__func__); }
- (void)setPhoneme:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithMarkerType:(AVSpeechSynthesisMarkerMark)type forTextRange:(NSRange)range atByteSampleOffset:(NSUInteger)byteSampleOffset { Stop(__func__); }
- (nonnull instancetype)initWithWordRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset { Stop(__func__); }
- (nonnull instancetype)initWithSentenceRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset { Stop(__func__); }
- (nonnull instancetype)initWithParagraphRange:(NSRange)range atByteSampleOffset:(NSInteger)byteSampleOffset { Stop(__func__); }
- (nonnull instancetype)initWithPhonemeString:(nonnull NSString *)phoneme atByteSampleOffset:(NSInteger)byteSampleOffset { Stop(__func__); }
- (nonnull instancetype)initWithBookmarkName:(nonnull NSString *)mark atByteSampleOffset:(NSInteger)byteSampleOffset { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVSpeechSynthesisProviderAudioUnit
- (NSArray<AVSpeechSynthesisProviderVoice *> *)speechVoices { Stop(__func__); }
- (void)setSpeechVoices:(NSArray<AVSpeechSynthesisProviderVoice *> *)value { Stop(__func__); }
- (AVSpeechSynthesisProviderOutputBlock)speechSynthesisOutputMetadataBlock { Stop(__func__); }
- (void)setSpeechSynthesisOutputMetadataBlock:(AVSpeechSynthesisProviderOutputBlock)value { Stop(__func__); }
- (void)synthesizeSpeechRequest:(nonnull AVSpeechSynthesisProviderRequest *)speechRequest { Stop(__func__); }
- (void)cancelSpeechRequest { Stop(__func__); }
@end

@implementation AVSpeechSynthesisProviderRequest
- (NSString *)ssmlRepresentation { Stop(__func__); }
- (AVSpeechSynthesisProviderVoice *)voice { Stop(__func__); }
- (nonnull instancetype)initWithSSMLRepresentation:(nonnull NSString *)text voice:(nonnull AVSpeechSynthesisProviderVoice *)voice { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVSpeechSynthesisProviderVoice
- (NSString *)name { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSArray<NSString *> *)primaryLanguages { Stop(__func__); }
- (NSArray<NSString *> *)supportedLanguages { Stop(__func__); }
- (int64_t)voiceSize { Stop(__func__); }
- (void)setVoiceSize:(int64_t)value { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (void)setVersion:(NSString *)value { Stop(__func__); }
- (AVSpeechSynthesisVoiceGender)gender { Stop(__func__); }
- (void)setGender:(AVSpeechSynthesisVoiceGender)value { Stop(__func__); }
- (NSInteger)age { Stop(__func__); }
- (void)setAge:(NSInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithName:(nonnull NSString *)name identifier:(nonnull NSString *)identifier primaryLanguages:(nonnull NSArray<NSString *> *)primaryLanguages supportedLanguages:(nonnull NSArray<NSString *> *)supportedLanguages { Stop(__func__); }
+ (void)updateSpeechVoices { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AVSpeechSynthesisVoice
+ (nonnull NSArray<AVSpeechSynthesisVoice *> *)speechVoices { Stop(__func__); }
+ (nonnull NSString *)currentLanguageCode { Stop(__func__); }
+ (nullable AVSpeechSynthesisVoice *)voiceWithLanguage:(nullable NSString *)languageCode { Stop(__func__); }
+ (nullable AVSpeechSynthesisVoice *)voiceWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (NSString *)language { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (AVSpeechSynthesisVoiceQuality)quality { Stop(__func__); }
- (AVSpeechSynthesisVoiceGender)gender { Stop(__func__); }
- (NSDictionary<NSString *,id> *)audioFileSettings { Stop(__func__); }
- (AVSpeechSynthesisVoiceTraits)voiceTraits { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AVSpeechSynthesizer
- (id<AVSpeechSynthesizerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AVSpeechSynthesizerDelegate>)value { Stop(__func__); }
- (BOOL)isSpeaking { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)speakUtterance:(nonnull AVSpeechUtterance *)utterance { Stop(__func__); }
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback { Stop(__func__); }
- (void)writeUtterance:(nonnull AVSpeechUtterance *)utterance toBufferCallback:(nonnull AVSpeechSynthesizerBufferCallback)bufferCallback toMarkerCallback:(nonnull AVSpeechSynthesizerMarkerCallback)markerCallback { Stop(__func__); }
- (BOOL)stopSpeakingAtBoundary:(AVSpeechBoundary)boundary { Stop(__func__); }
- (BOOL)pauseSpeakingAtBoundary:(AVSpeechBoundary)boundary { Stop(__func__); }
- (BOOL)continueSpeaking { Stop(__func__); }
+ (void)requestPersonalVoiceAuthorizationWithCompletionHandler:(nonnull void (^)(AVSpeechSynthesisPersonalVoiceAuthorizationStatus))handler { Stop(__func__); }
+ (AVSpeechSynthesisPersonalVoiceAuthorizationStatus)personalVoiceAuthorizationStatus { Stop(__func__); }
@end

@implementation AVSpeechUtterance
+ (nonnull instancetype)speechUtteranceWithString:(nonnull NSString *)string { Stop(__func__); }
+ (nonnull instancetype)speechUtteranceWithAttributedString:(nonnull NSAttributedString *)string { Stop(__func__); }
+ (nullable instancetype)speechUtteranceWithSSMLRepresentation:(nonnull NSString *)string { Stop(__func__); }
- (nonnull instancetype)initWithString:(nonnull NSString *)string { Stop(__func__); }
- (nonnull instancetype)initWithAttributedString:(nonnull NSAttributedString *)string { Stop(__func__); }
- (nullable instancetype)initWithSSMLRepresentation:(nonnull NSString *)string { Stop(__func__); }
- (AVSpeechSynthesisVoice *)voice { Stop(__func__); }
- (void)setVoice:(AVSpeechSynthesisVoice *)value { Stop(__func__); }
- (NSString *)speechString { Stop(__func__); }
- (NSAttributedString *)attributedSpeechString { Stop(__func__); }
- (float)rate { Stop(__func__); }
- (void)setRate:(float)value { Stop(__func__); }
- (float)pitchMultiplier { Stop(__func__); }
- (void)setPitchMultiplier:(float)value { Stop(__func__); }
- (float)volume { Stop(__func__); }
- (void)setVolume:(float)value { Stop(__func__); }
- (BOOL)prefersAssistiveTechnologySettings { Stop(__func__); }
- (void)setPrefersAssistiveTechnologySettings:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)preUtteranceDelay { Stop(__func__); }
- (void)setPreUtteranceDelay:(NSTimeInterval)value { Stop(__func__); }
- (NSTimeInterval)postUtteranceDelay { Stop(__func__); }
- (void)setPostUtteranceDelay:(NSTimeInterval)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
