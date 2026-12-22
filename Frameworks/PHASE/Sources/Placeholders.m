// Placeholder bodies for what PHASE declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PHASE/PHASE.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PHASE: %s is not implemented\n", name);
    abort();
}


@implementation PHASEAmbientMixerDefinition
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout orientation:(simd_quatf)orientation identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout orientation:(simd_quatf)orientation { Stop(__func__); }
- (simd_quatf)orientation { Stop(__func__); }
- (AVAudioChannelLayout *)inputChannelLayout { Stop(__func__); }
@end

@implementation PHASEAsset
- (NSString *)identifier { Stop(__func__); }
@end

@implementation PHASEAssetRegistry
- (nullable PHASEGlobalMetaParameterAsset *)registerGlobalMetaParameter:(nonnull PHASEMetaParameterDefinition *)metaParameterDefinition error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable PHASESoundEventNodeAsset *)registerSoundEventAssetWithRootNode:(nonnull PHASESoundEventNodeDefinition *)rootNode identifier:(nullable NSString *)identifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable PHASESoundAsset *)registerSoundAssetAtURL:(nonnull NSURL *)url identifier:(nullable NSString *)identifier assetType:(PHASEAssetType)assetType channelLayout:(nullable AVAudioChannelLayout *)channelLayout normalizationMode:(PHASENormalizationMode)normalizationMode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable PHASESoundAsset *)registerSoundAssetWithData:(nonnull NSData *)data identifier:(nullable NSString *)identifier format:(nonnull AVAudioFormat *)format normalizationMode:(PHASENormalizationMode)normalizationMode error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)unregisterAssetWithIdentifier:(nonnull NSString *)identifier completion:(void (^ _Nullable)(bool))handler { Stop(__func__); }
- (nullable PHASEAsset *)assetForIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (NSDictionary<NSString *,PHASEMetaParameter *> *)globalMetaParameters { Stop(__func__); }
@end

@implementation PHASEBlendNodeDefinition
- (nonnull instancetype)initWithBlendMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)blendMetaParameterDefinition identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithBlendMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)blendMetaParameterDefinition { Stop(__func__); }
- (nonnull instancetype)initDistanceBlendWithSpatialMixerDefinition:(nonnull PHASESpatialMixerDefinition *)spatialMixerDefinition identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initDistanceBlendWithSpatialMixerDefinition:(nonnull PHASESpatialMixerDefinition *)spatialMixerDefinition { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)blendParameterDefinition { Stop(__func__); }
- (PHASESpatialMixerDefinition *)spatialMixerDefinitionForDistance { Stop(__func__); }
- (void)addRangeForInputValuesBelow:(double)value fullGainAtValue:(double)fullGainAtValue fadeCurveType:(PHASECurveType)fadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree { Stop(__func__); }
- (void)addRangeForInputValuesBetween:(double)lowValue highValue:(double)highValue fullGainAtLowValue:(double)fullGainAtLowValue fullGainAtHighValue:(double)fullGainAtHighValue lowFadeCurveType:(PHASECurveType)lowFadeCurveType highFadeCurveType:(PHASECurveType)highFadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree { Stop(__func__); }
- (void)addRangeForInputValuesAbove:(double)value fullGainAtValue:(double)fullGainAtValue fadeCurveType:(PHASECurveType)fadeCurveType subtree:(nonnull PHASESoundEventNodeDefinition *)subtree { Stop(__func__); }
- (void)addRangeWithEnvelope:(nonnull PHASEEnvelope *)envelope subtree:(nonnull PHASESoundEventNodeDefinition *)subtree { Stop(__func__); }
@end

@implementation PHASECardioidDirectivityModelParameters
- (nonnull instancetype)initWithSubbandParameters:(nonnull NSArray<PHASECardioidDirectivityModelSubbandParameters *> *)subbandParameters { Stop(__func__); }
- (NSArray<PHASECardioidDirectivityModelSubbandParameters *> *)subbandParameters { Stop(__func__); }
@end

@implementation PHASECardioidDirectivityModelSubbandParameters
- (nonnull instancetype)init { Stop(__func__); }
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
- (double)pattern { Stop(__func__); }
- (void)setPattern:(double)value { Stop(__func__); }
- (double)sharpness { Stop(__func__); }
- (void)setSharpness:(double)value { Stop(__func__); }
@end

@implementation PHASEChannelMixerDefinition
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithChannelLayout:(nonnull AVAudioChannelLayout *)layout { Stop(__func__); }
- (AVAudioChannelLayout *)inputChannelLayout { Stop(__func__); }
@end

@implementation PHASEConeDirectivityModelParameters
- (nonnull instancetype)initWithSubbandParameters:(nonnull NSArray<PHASEConeDirectivityModelSubbandParameters *> *)subbandParameters { Stop(__func__); }
- (NSArray<PHASEConeDirectivityModelSubbandParameters *> *)subbandParameters { Stop(__func__); }
@end

@implementation PHASEConeDirectivityModelSubbandParameters
- (nonnull instancetype)init { Stop(__func__); }
- (void)setInnerAngle:(double)innerAngle outerAngle:(double)outerAngle { Stop(__func__); }
- (double)frequency { Stop(__func__); }
- (void)setFrequency:(double)value { Stop(__func__); }
- (double)innerAngle { Stop(__func__); }
- (double)outerAngle { Stop(__func__); }
- (double)outerGain { Stop(__func__); }
- (void)setOuterGain:(double)value { Stop(__func__); }
@end

@implementation PHASEContainerNodeDefinition
- (nonnull instancetype)init { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree { Stop(__func__); }
@end

@implementation PHASEDefinition
- (NSString *)identifier { Stop(__func__); }
@end

@implementation PHASEDirectivityModelParameters
@end

@implementation PHASEDistanceModelFadeOutParameters
- (nonnull instancetype)initWithCullDistance:(double)cullDistance { Stop(__func__); }
- (double)cullDistance { Stop(__func__); }
@end

@implementation PHASEDistanceModelParameters
- (PHASEDistanceModelFadeOutParameters *)fadeOutParameters { Stop(__func__); }
- (void)setFadeOutParameters:(PHASEDistanceModelFadeOutParameters *)value { Stop(__func__); }
@end

@implementation PHASEDucker
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine sourceGroups:(nonnull NSSet<PHASEGroup *> *)sourceGroups targetGroups:(nonnull NSSet<PHASEGroup *> *)targetGroups gain:(double)gain attackTime:(double)attackTime releaseTime:(double)releaseTime attackCurve:(PHASECurveType)attackCurve releaseCurve:(PHASECurveType)releaseCurve { Stop(__func__); }
- (void)activate { Stop(__func__); }
- (void)deactivate { Stop(__func__); }
- (NSSet<PHASEGroup *> *)sourceGroups { Stop(__func__); }
- (NSSet<PHASEGroup *> *)targetGroups { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (double)attackTime { Stop(__func__); }
- (double)releaseTime { Stop(__func__); }
- (PHASECurveType)attackCurve { Stop(__func__); }
- (PHASECurveType)releaseCurve { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end

@implementation PHASEEngine
- (nonnull instancetype)initWithUpdateMode:(PHASEUpdateMode)updateMode { Stop(__func__); }
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)update { Stop(__func__); }
- (PHASESpatializationMode)outputSpatializationMode { Stop(__func__); }
- (void)setOutputSpatializationMode:(PHASESpatializationMode)value { Stop(__func__); }
- (PHASERenderingState)renderingState { Stop(__func__); }
- (PHASEObject *)rootObject { Stop(__func__); }
- (PHASEMedium *)defaultMedium { Stop(__func__); }
- (void)setDefaultMedium:(PHASEMedium *)value { Stop(__func__); }
- (PHASEReverbPreset)defaultReverbPreset { Stop(__func__); }
- (void)setDefaultReverbPreset:(PHASEReverbPreset)value { Stop(__func__); }
- (double)unitsPerSecond { Stop(__func__); }
- (void)setUnitsPerSecond:(double)value { Stop(__func__); }
- (double)unitsPerMeter { Stop(__func__); }
- (void)setUnitsPerMeter:(double)value { Stop(__func__); }
- (PHASEAssetRegistry *)assetRegistry { Stop(__func__); }
- (NSArray<PHASESoundEvent *> *)soundEvents { Stop(__func__); }
- (NSDictionary<NSString *,PHASEGroup *> *)groups { Stop(__func__); }
- (NSArray<PHASEDucker *> *)duckers { Stop(__func__); }
- (PHASEGroupPreset *)activeGroupPreset { Stop(__func__); }
- (AVAudioTime *)lastRenderTime { Stop(__func__); }
@end

@implementation PHASEEnvelope
- (nullable instancetype)initWithStartPoint:(simd_double2)startPoint segments:(nonnull NSArray<PHASEEnvelopeSegment *> *)segments { Stop(__func__); }
- (double)evaluateForValue:(double)x { Stop(__func__); }
- (simd_double2)startPoint { Stop(__func__); }
- (NSArray<PHASEEnvelopeSegment *> *)segments { Stop(__func__); }
- (PHASENumericPair *)domain { Stop(__func__); }
- (PHASENumericPair *)range { Stop(__func__); }
@end

@implementation PHASEEnvelopeDistanceModelParameters
- (nonnull instancetype)initWithEnvelope:(nonnull PHASEEnvelope *)envelope { Stop(__func__); }
- (PHASEEnvelope *)envelope { Stop(__func__); }
@end

@implementation PHASEEnvelopeSegment
- (nonnull instancetype)initWithEndPoint:(simd_double2)endPoint curveType:(PHASECurveType)curveType { Stop(__func__); }
- (simd_double2)endPoint { Stop(__func__); }
- (void)setEndPoint:(simd_double2)value { Stop(__func__); }
- (PHASECurveType)curveType { Stop(__func__); }
- (void)setCurveType:(PHASECurveType)value { Stop(__func__); }
@end

@implementation PHASEGeneratorNodeDefinition
- (void)setCalibrationMode:(PHASECalibrationMode)calibrationMode level:(double)level { Stop(__func__); }
- (PHASECalibrationMode)calibrationMode { Stop(__func__); }
- (double)level { Stop(__func__); }
- (double)rate { Stop(__func__); }
- (void)setRate:(double)value { Stop(__func__); }
- (PHASEGroup *)group { Stop(__func__); }
- (void)setGroup:(PHASEGroup *)value { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)gainMetaParameterDefinition { Stop(__func__); }
- (void)setGainMetaParameterDefinition:(PHASENumberMetaParameterDefinition *)value { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)rateMetaParameterDefinition { Stop(__func__); }
- (void)setRateMetaParameterDefinition:(PHASENumberMetaParameterDefinition *)value { Stop(__func__); }
- (PHASEMixerDefinition *)mixerDefinition { Stop(__func__); }
@end

@implementation PHASEGeometricSpreadingDistanceModelParameters
- (nonnull instancetype)init { Stop(__func__); }
- (double)rolloffFactor { Stop(__func__); }
- (void)setRolloffFactor:(double)value { Stop(__func__); }
@end

@implementation PHASEGlobalMetaParameterAsset
@end

@implementation PHASEGroup
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (void)registerWithEngine:(nonnull PHASEEngine *)engine { Stop(__func__); }
- (void)unregisterFromEngine { Stop(__func__); }
- (void)fadeGain:(double)gain duration:(double)duration curveType:(PHASECurveType)curveType { Stop(__func__); }
- (void)fadeRate:(double)rate duration:(double)duration curveType:(PHASECurveType)curveType { Stop(__func__); }
- (void)mute { Stop(__func__); }
- (void)unmute { Stop(__func__); }
- (void)solo { Stop(__func__); }
- (void)unsolo { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (void)setGain:(double)value { Stop(__func__); }
- (double)rate { Stop(__func__); }
- (void)setRate:(double)value { Stop(__func__); }
- (BOOL)isMuted { Stop(__func__); }
- (BOOL)isSoloed { Stop(__func__); }
@end

@implementation PHASEGroupPreset
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine settings:(nonnull NSDictionary<NSString *,PHASEGroupPresetSetting *> *)settings timeToTarget:(double)timeToTarget timeToReset:(double)timeToReset { Stop(__func__); }
- (NSDictionary<NSString *,PHASEGroupPresetSetting *> *)settings { Stop(__func__); }
- (double)timeToTarget { Stop(__func__); }
- (double)timeToReset { Stop(__func__); }
- (void)activate { Stop(__func__); }
- (void)activateWithTimeToTargetOverride:(double)timeToTargetOverride { Stop(__func__); }
- (void)deactivate { Stop(__func__); }
- (void)deactivateWithTimeToResetOverride:(double)timeToResetOverride { Stop(__func__); }
@end

@implementation PHASEGroupPresetSetting
- (nonnull instancetype)initWithGain:(double)gain rate:(double)rate gainCurveType:(PHASECurveType)gainCurveType rateCurveType:(PHASECurveType)rateCurveType { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (double)rate { Stop(__func__); }
- (PHASECurveType)gainCurveType { Stop(__func__); }
- (PHASECurveType)rateCurveType { Stop(__func__); }
@end

@implementation PHASEListener
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (void)setGain:(double)value { Stop(__func__); }
- (PHASEAutomaticHeadTrackingFlags)automaticHeadTrackingFlags { Stop(__func__); }
- (void)setAutomaticHeadTrackingFlags:(PHASEAutomaticHeadTrackingFlags)value { Stop(__func__); }
@end

@implementation PHASEMappedMetaParameterDefinition
- (nonnull instancetype)initWithInputMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)inputMetaParameterDefinition envelope:(nonnull PHASEEnvelope *)envelope identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithInputMetaParameterDefinition:(nonnull PHASENumberMetaParameterDefinition *)inputMetaParameterDefinition envelope:(nonnull PHASEEnvelope *)envelope { Stop(__func__); }
- (PHASEEnvelope *)envelope { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)inputMetaParameterDefinition { Stop(__func__); }
- (double)minimum { Stop(__func__); }
- (double)maximum { Stop(__func__); }
@end

@implementation PHASEMaterial
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine preset:(PHASEMaterialPreset)preset { Stop(__func__); }
@end

@implementation PHASEMedium
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine preset:(PHASEMediumPreset)preset { Stop(__func__); }
@end

@implementation PHASEMetaParameter
- (NSString *)identifier { Stop(__func__); }
- (id)value { Stop(__func__); }
- (void)setValue:(id)value { Stop(__func__); }
@end

@implementation PHASEMetaParameterDefinition
- (id)value { Stop(__func__); }
@end

@implementation PHASEMixer
- (NSString *)identifier { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (PHASEMetaParameter *)gainMetaParameter { Stop(__func__); }
@end

@implementation PHASEMixerDefinition
- (double)gain { Stop(__func__); }
- (void)setGain:(double)value { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)gainMetaParameterDefinition { Stop(__func__); }
- (void)setGainMetaParameterDefinition:(PHASENumberMetaParameterDefinition *)value { Stop(__func__); }
@end

@implementation PHASEMixerParameters
- (void)addSpatialMixerParametersWithIdentifier:(nonnull NSString *)identifier source:(nonnull PHASESource *)source listener:(nonnull PHASEListener *)listener { Stop(__func__); }
- (void)addAmbientMixerParametersWithIdentifier:(nonnull NSString *)identifier listener:(nonnull PHASEListener *)listener { Stop(__func__); }
@end

@implementation PHASENumberMetaParameter
- (double)minimum { Stop(__func__); }
- (double)maximum { Stop(__func__); }
- (void)fadeToValue:(double)value duration:(NSTimeInterval)duration { Stop(__func__); }
@end

@implementation PHASENumberMetaParameterDefinition
- (nonnull instancetype)initWithValue:(double)value identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithValue:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithValue:(double)value minimum:(double)minimum maximum:(double)maximum { Stop(__func__); }
- (double)minimum { Stop(__func__); }
- (double)maximum { Stop(__func__); }
@end

@implementation PHASENumericPair
- (nonnull instancetype)initWithFirstValue:(double)first secondValue:(double)second { Stop(__func__); }
- (double)first { Stop(__func__); }
- (void)setFirst:(double)value { Stop(__func__); }
- (double)second { Stop(__func__); }
- (void)setSecond:(double)value { Stop(__func__); }
@end

@implementation PHASEObject
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine { Stop(__func__); }
- (BOOL)addChild:(nonnull PHASEObject *)child error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)removeChild:(nonnull PHASEObject *)child { Stop(__func__); }
- (void)removeChildren { Stop(__func__); }
- (PHASEObject *)parent { Stop(__func__); }
- (NSArray<PHASEObject *> *)children { Stop(__func__); }
+ (simd_float3)right { Stop(__func__); }
+ (simd_float3)up { Stop(__func__); }
+ (simd_float3)forward { Stop(__func__); }
- (simd_float4x4)transform { Stop(__func__); }
- (void)setTransform:(simd_float4x4)value { Stop(__func__); }
- (simd_float4x4)worldTransform { Stop(__func__); }
- (void)setWorldTransform:(simd_float4x4)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHASEOccluder
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine shapes:(nonnull NSArray<PHASEShape *> *)shapes { Stop(__func__); }
- (NSArray<PHASEShape *> *)shapes { Stop(__func__); }
@end

@implementation PHASEPullStreamNode
- (PHASEPullStreamRenderBlock)renderBlock { Stop(__func__); }
- (void)setRenderBlock:(PHASEPullStreamRenderBlock)value { Stop(__func__); }
@end

@implementation PHASEPullStreamNodeDefinition
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
- (BOOL)normalize { Stop(__func__); }
- (void)setNormalize:(BOOL)value { Stop(__func__); }
@end

@implementation PHASEPushStreamNode
- (PHASENumberMetaParameter *)gainMetaParameter { Stop(__func__); }
- (PHASENumberMetaParameter *)rateMetaParameter { Stop(__func__); }
- (PHASEMixer *)mixer { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer completionCallbackType:(PHASEPushStreamCompletionCallbackCondition)completionCallbackType completionHandler:(nonnull void (^)(PHASEPushStreamCompletionCallbackCondition))completionHandler { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)when options:(PHASEPushStreamBufferOptions)options { Stop(__func__); }
- (void)scheduleBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)when options:(PHASEPushStreamBufferOptions)options completionCallbackType:(PHASEPushStreamCompletionCallbackCondition)completionCallbackType completionHandler:(nonnull void (^)(PHASEPushStreamCompletionCallbackCondition))completionHandler { Stop(__func__); }
@end

@implementation PHASEPushStreamNodeDefinition
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithMixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition format:(nonnull AVAudioFormat *)format { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
- (BOOL)normalize { Stop(__func__); }
- (void)setNormalize:(BOOL)value { Stop(__func__); }
@end

@implementation PHASERandomNodeDefinition
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree weight:(nonnull NSNumber *)weight { Stop(__func__); }
- (NSInteger)uniqueSelectionQueueLength { Stop(__func__); }
- (void)setUniqueSelectionQueueLength:(NSInteger)value { Stop(__func__); }
@end

@implementation PHASESamplerNodeDefinition
- (nonnull instancetype)initWithSoundAssetIdentifier:(nonnull NSString *)soundAssetIdentifier mixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithSoundAssetIdentifier:(nonnull NSString *)soundAssetIdentifier mixerDefinition:(nonnull PHASEMixerDefinition *)mixerDefinition { Stop(__func__); }
- (NSString *)assetIdentifier { Stop(__func__); }
- (PHASECullOption)cullOption { Stop(__func__); }
- (void)setCullOption:(PHASECullOption)value { Stop(__func__); }
- (PHASEPlaybackMode)playbackMode { Stop(__func__); }
- (void)setPlaybackMode:(PHASEPlaybackMode)value { Stop(__func__); }
@end

@implementation PHASEShape
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine mesh:(nonnull MDLMesh *)mesh { Stop(__func__); }
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine mesh:(nonnull MDLMesh *)mesh materials:(nonnull NSArray<PHASEMaterial *> *)materials { Stop(__func__); }
- (NSArray<PHASEShapeElement *> *)elements { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation PHASEShapeElement
- (PHASEMaterial *)material { Stop(__func__); }
- (void)setMaterial:(PHASEMaterial *)value { Stop(__func__); }
@end

@implementation PHASESoundAsset
- (NSURL *)url { Stop(__func__); }
- (NSData *)data { Stop(__func__); }
- (PHASEAssetType)type { Stop(__func__); }
@end

@implementation PHASESoundEvent
- (nullable instancetype)initWithEngine:(nonnull PHASEEngine *)engine assetIdentifier:(nonnull NSString *)assetIdentifier mixerParameters:(nonnull PHASEMixerParameters *)mixerParameters error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithEngine:(nonnull PHASEEngine *)engine assetIdentifier:(nonnull NSString *)assetIdentifier error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)prepareWithCompletion:(void (^ _Nullable)(PHASESoundEventPrepareHandlerReason))handler { Stop(__func__); }
- (void)startWithCompletion:(void (^ _Nullable)(PHASESoundEventStartHandlerReason))handler { Stop(__func__); }
- (void)startAtTime:(nullable AVAudioTime *)when completion:(void (^ _Nullable)(PHASESoundEventStartHandlerReason))handler { Stop(__func__); }
- (void)seekToTime:(double)time completion:(nullable void (^)(PHASESoundEventSeekHandlerReason))handler { Stop(__func__); }
- (void)seekToTime:(double)time resumeAtEngineTime:(nonnull AVAudioTime *)engineTime completion:(nullable void (^)(PHASESoundEventSeekHandlerReason))handler { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)resume { Stop(__func__); }
- (void)resumeAtTime:(nullable AVAudioTime *)time { Stop(__func__); }
- (void)stopAndInvalidate { Stop(__func__); }
- (PHASERenderingState)renderingState { Stop(__func__); }
- (PHASESoundEventPrepareState)prepareState { Stop(__func__); }
- (NSDictionary<NSString *,PHASEMetaParameter *> *)metaParameters { Stop(__func__); }
- (NSDictionary<NSString *,PHASEMixer *> *)mixers { Stop(__func__); }
- (NSDictionary<NSString *,PHASEPushStreamNode *> *)pushStreamNodes { Stop(__func__); }
- (NSDictionary<NSString *,PHASEPullStreamNode *> *)pullStreamNodes { Stop(__func__); }
- (BOOL)isIndefinite { Stop(__func__); }
@end

@implementation PHASESoundEventNodeAsset
@end

@implementation PHASESoundEventNodeDefinition
- (NSArray<PHASESoundEventNodeDefinition *> *)children { Stop(__func__); }
@end

@implementation PHASESource
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine { Stop(__func__); }
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine shapes:(nonnull NSArray<PHASEShape *> *)shapes { Stop(__func__); }
- (double)gain { Stop(__func__); }
- (void)setGain:(double)value { Stop(__func__); }
- (NSArray<PHASEShape *> *)shapes { Stop(__func__); }
@end

@implementation PHASESpatialMixerDefinition
- (nonnull instancetype)initWithSpatialPipeline:(nonnull PHASESpatialPipeline *)spatialPipeline { Stop(__func__); }
- (nonnull instancetype)initWithSpatialPipeline:(nonnull PHASESpatialPipeline *)spatialPipeline identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (PHASESpatialPipeline *)spatialPipeline { Stop(__func__); }
- (PHASEDistanceModelParameters *)distanceModelParameters { Stop(__func__); }
- (void)setDistanceModelParameters:(PHASEDistanceModelParameters *)value { Stop(__func__); }
- (PHASEDirectivityModelParameters *)listenerDirectivityModelParameters { Stop(__func__); }
- (void)setListenerDirectivityModelParameters:(PHASEDirectivityModelParameters *)value { Stop(__func__); }
- (PHASEDirectivityModelParameters *)sourceDirectivityModelParameters { Stop(__func__); }
- (void)setSourceDirectivityModelParameters:(PHASEDirectivityModelParameters *)value { Stop(__func__); }
@end

@implementation PHASESpatialPipeline
- (nullable instancetype)initWithFlags:(PHASESpatialPipelineFlags)flags { Stop(__func__); }
- (PHASESpatialPipelineFlags)flags { Stop(__func__); }
- (NSDictionary<PHASESpatialCategory,PHASESpatialPipelineEntry *> *)entries { Stop(__func__); }
@end

@implementation PHASESpatialPipelineEntry
- (double)sendLevel { Stop(__func__); }
- (void)setSendLevel:(double)value { Stop(__func__); }
- (PHASENumberMetaParameterDefinition *)sendLevelMetaParameterDefinition { Stop(__func__); }
- (void)setSendLevelMetaParameterDefinition:(PHASENumberMetaParameterDefinition *)value { Stop(__func__); }
@end

@implementation PHASEStreamNode
- (PHASENumberMetaParameter *)gainMetaParameter { Stop(__func__); }
- (PHASENumberMetaParameter *)rateMetaParameter { Stop(__func__); }
- (PHASEMixer *)mixer { Stop(__func__); }
- (AVAudioFormat *)format { Stop(__func__); }
@end

@implementation PHASEStringMetaParameter
@end

@implementation PHASEStringMetaParameterDefinition
- (nonnull instancetype)initWithValue:(nonnull NSString *)value identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithValue:(nonnull NSString *)value { Stop(__func__); }
@end

@implementation PHASESwitchNodeDefinition
- (nonnull instancetype)initWithSwitchMetaParameterDefinition:(nonnull PHASEStringMetaParameterDefinition *)switchMetaParameterDefinition identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithSwitchMetaParameterDefinition:(nonnull PHASEStringMetaParameterDefinition *)switchMetaParameterDefinition { Stop(__func__); }
- (void)addSubtree:(nonnull PHASESoundEventNodeDefinition *)subtree switchValue:(nonnull NSString *)switchValue { Stop(__func__); }
- (PHASEStringMetaParameterDefinition *)switchMetaParameterDefinition { Stop(__func__); }
@end
