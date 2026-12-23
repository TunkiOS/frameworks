// Placeholder bodies for what AudioToolbox declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AudioToolbox/AudioToolbox.h>
#import <AudioToolbox/AUAudioUnit.h>
#import <AudioToolbox/AUAudioUnitImplementation.h>
#import <AudioToolbox/AUCocoaUIView.h>
#import <AudioToolbox/AUComponent.h>
#import <AudioToolbox/AUGraph.h>
#import <AudioToolbox/AUHeadTrackingBinauralRenderer.h>
#import <AudioToolbox/AUMIDIController.h>
#import <AudioToolbox/AUParameters.h>
#import <AudioToolbox/AudioCodec.h>
#import <AudioToolbox/AudioComponent.h>
#import <AudioToolbox/AudioConverter.h>
#import <AudioToolbox/AudioFile.h>
#import <AudioToolbox/AudioFileComponent.h>
#import <AudioToolbox/AudioFileStream.h>
#import <AudioToolbox/AudioFormat.h>
#import <AudioToolbox/AudioHardwareService.h>
#import <AudioToolbox/AudioOutputUnit.h>
#import <AudioToolbox/AudioQueue.h>
#import <AudioToolbox/AudioServices.h>
#import <AudioToolbox/AudioSession.h>
#import <AudioToolbox/AudioUnit.h>
#import <AudioToolbox/AudioUnitCarbonView.h>
#import <AudioToolbox/AudioUnitParameters.h>
#import <AudioToolbox/AudioUnitProperties.h>
#import <AudioToolbox/AudioUnitUtilities.h>
#import <AudioToolbox/AudioWorkInterval.h>
#import <AudioToolbox/CAFFile.h>
#import <AudioToolbox/CAShow.h>
#import <AudioToolbox/CoreAudioClock.h>
#import <AudioToolbox/DefaultAudioOutput.h>
#import <AudioToolbox/ExtendedAudioFile.h>
#import <AudioToolbox/MusicDevice.h>
#import <AudioToolbox/MusicPlayer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"CoreMIDI\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
#endif

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AudioToolbox: %s is not implemented\n", name);
    abort();
}

NSImage * _Nullable AudioComponentCopyIcon(AudioComponent _Nonnull comp) { Stop(__func__); }
NSImage * _Nullable AudioComponentGetIcon(AudioComponent _Nonnull comp) { Stop(__func__); }
OSStatus AudioFileCreate(const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, struct FSRef * _Nonnull outNewFileRef, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileInitialize(const struct FSRef * _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileOpen(const struct FSRef * _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
CFArrayRef _Nullable AudioUnitExtensionCopyComponentList(CFStringRef _Nonnull extensionIdentifier) { Stop(__func__); }
OSStatus AudioUnitExtensionSetComponentList(CFStringRef _Nonnull extensionIdentifier, CFArrayRef _Nullable audioComponentInfo) { Stop(__func__); }
os_workgroup_interval_t _Nonnull AudioWorkIntervalCreate(const char * _Nonnull name, os_clockid_t clock, os_workgroup_attr_t _Nullable attr) { Stop(__func__); }
OSStatus ExtAudioFileCreateNew(const struct FSRef * _Nonnull inParentDir, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileOpen(const struct FSRef * _Nonnull inFSRef, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus GetNameFromSoundBank(const struct FSRef * _Nonnull inSoundBankRef, CFStringRef _Nullable * _Nonnull outName) { Stop(__func__); }
OSStatus MusicSequenceLoadSMFWithFlags(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inFileRef, MusicSequenceLoadFlags inFlags) { Stop(__func__); }
OSStatus MusicSequenceSaveMIDIFile(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inParentDirectory, CFStringRef _Nonnull inFileName, UInt16 inResolution, UInt32 inFlags) { Stop(__func__); }

@implementation AUAudioUnit
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(AUAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (AudioComponentDescription)componentDescription { Stop(__func__); }
- (AudioComponent)component { Stop(__func__); }
- (NSString *)componentName { Stop(__func__); }
- (NSString *)audioUnitName { Stop(__func__); }
- (NSString *)manufacturerName { Stop(__func__); }
- (NSString *)audioUnitShortName { Stop(__func__); }
- (uint32_t)componentVersion { Stop(__func__); }
- (BOOL)allocateRenderResourcesAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)deallocateRenderResources { Stop(__func__); }
- (BOOL)renderResourcesAllocated { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (AUAudioUnitBusArray *)inputBusses { Stop(__func__); }
- (AUAudioUnitBusArray *)outputBusses { Stop(__func__); }
- (AURenderBlock)renderBlock { Stop(__func__); }
- (AUScheduleParameterBlock)scheduleParameterBlock { Stop(__func__); }
- (NSInteger)tokenByAddingRenderObserver:(nonnull AURenderObserver)observer { Stop(__func__); }
- (void)removeRenderObserver:(NSInteger)token { Stop(__func__); }
- (AUAudioFrameCount)maximumFramesToRender { Stop(__func__); }
- (void)setMaximumFramesToRender:(AUAudioFrameCount)value { Stop(__func__); }
- (AUParameterTree *)parameterTree { Stop(__func__); }
- (void)setParameterTree:(AUParameterTree *)value { Stop(__func__); }
- (nonnull NSArray<NSNumber *> *)parametersForOverviewWithCount:(NSInteger)count { Stop(__func__); }
- (BOOL)allParameterValues { Stop(__func__); }
- (BOOL)isMusicDeviceOrEffect { Stop(__func__); }
- (NSInteger)virtualMIDICableCount { Stop(__func__); }
- (AUScheduleMIDIEventBlock)scheduleMIDIEventBlock { Stop(__func__); }
- (AUMIDIEventListBlock)scheduleMIDIEventListBlock { Stop(__func__); }
- (NSArray<NSString *> *)MIDIOutputNames { Stop(__func__); }
- (BOOL)providesUserInterface { Stop(__func__); }
- (AUMIDIOutputEventBlock)MIDIOutputEventBlock { Stop(__func__); }
- (void)setMIDIOutputEventBlock:(AUMIDIOutputEventBlock)value { Stop(__func__); }
- (AUMIDIEventListBlock)MIDIOutputEventListBlock { Stop(__func__); }
- (void)setMIDIOutputEventListBlock:(AUMIDIEventListBlock)value { Stop(__func__); }
- (MIDIProtocolID)AudioUnitMIDIProtocol { Stop(__func__); }
- (MIDIProtocolID)hostMIDIProtocol { Stop(__func__); }
- (void)setHostMIDIProtocol:(MIDIProtocolID)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)fullState { Stop(__func__); }
- (void)setFullState:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)fullStateForDocument { Stop(__func__); }
- (void)setFullStateForDocument:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSArray<AUAudioUnitPreset *> *)factoryPresets { Stop(__func__); }
- (NSArray<AUAudioUnitPreset *> *)userPresets { Stop(__func__); }
- (BOOL)saveUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)deleteUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)presetStateFor:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)supportsUserPresets { Stop(__func__); }
- (BOOL)isLoadedInProcess { Stop(__func__); }
- (AUAudioUnitPreset *)currentPreset { Stop(__func__); }
- (void)setCurrentPreset:(AUAudioUnitPreset *)value { Stop(__func__); }
- (NSTimeInterval)latency { Stop(__func__); }
- (NSTimeInterval)tailTime { Stop(__func__); }
- (NSInteger)renderQuality { Stop(__func__); }
- (void)setRenderQuality:(NSInteger)value { Stop(__func__); }
- (BOOL)shouldBypassEffect { Stop(__func__); }
- (void)setShouldBypassEffect:(BOOL)value { Stop(__func__); }
- (BOOL)canProcessInPlace { Stop(__func__); }
- (BOOL)isRenderingOffline { Stop(__func__); }
- (void)setRenderingOffline:(BOOL)value { Stop(__func__); }
- (NSArray<NSNumber *> *)channelCapabilities { Stop(__func__); }
- (AUHostMusicalContextBlock)musicalContextBlock { Stop(__func__); }
- (void)setMusicalContextBlock:(AUHostMusicalContextBlock)value { Stop(__func__); }
- (AUHostTransportStateBlock)transportStateBlock { Stop(__func__); }
- (void)setTransportStateBlock:(AUHostTransportStateBlock)value { Stop(__func__); }
- (NSString *)contextName { Stop(__func__); }
- (void)setContextName:(NSString *)value { Stop(__func__); }
- (NSArray *)migrateFromPlugin { Stop(__func__); }
- (BOOL)supportsMPE { Stop(__func__); }
- (NSArray<NSNumber *> *)channelMap { Stop(__func__); }
- (void)setChannelMap:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (nonnull MIDICIProfileState *)profileStateForCable:(uint8_t)cable channel:(MIDIChannelNumber)channel { Stop(__func__); }
- (BOOL)enableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)disableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AUMIDICIProfileChangedBlock)profileChangedBlock { Stop(__func__); }
- (void)setProfileChangedBlock:(AUMIDICIProfileChangedBlock)value { Stop(__func__); }
- (nonnull id<AUMessageChannel>)messageChannelFor:(nonnull NSString *)channelName { Stop(__func__); }
- (BOOL)canPerformInput { Stop(__func__); }
- (BOOL)canPerformOutput { Stop(__func__); }
- (BOOL)isInputEnabled { Stop(__func__); }
- (void)setInputEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isOutputEnabled { Stop(__func__); }
- (void)setOutputEnabled:(BOOL)value { Stop(__func__); }
- (AURenderPullInputBlock)outputProvider { Stop(__func__); }
- (void)setOutputProvider:(AURenderPullInputBlock)value { Stop(__func__); }
- (AUInputHandler)inputHandler { Stop(__func__); }
- (void)setInputHandler:(AUInputHandler)value { Stop(__func__); }
- (AUAudioObjectID)deviceID { Stop(__func__); }
- (BOOL)setDeviceID:(AUAudioObjectID)deviceID error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSTimeInterval)deviceInputLatency { Stop(__func__); }
- (NSTimeInterval)deviceOutputLatency { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (BOOL)startHardwareAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)stopHardware { Stop(__func__); }
- (os_workgroup_t)osWorkgroup { Stop(__func__); }
+ (void)registerSubclass:(nonnull Class)cls asComponentDescription:(AudioComponentDescription)componentDescription name:(nonnull NSString *)name version:(UInt32)version { Stop(__func__); }
- (AUInternalRenderBlock)internalRenderBlock { Stop(__func__); }
- (AURenderContextObserver)renderContextObserver { Stop(__func__); }
- (NSInteger)MIDIOutputBufferSizeHint { Stop(__func__); }
- (void)setMIDIOutputBufferSizeHint:(NSInteger)value { Stop(__func__); }
- (BOOL)shouldChangeToFormat:(nonnull AVAudioFormat *)format forBus:(nonnull AUAudioUnitBus *)bus { Stop(__func__); }
- (void)setRenderResourcesAllocated:(BOOL)flag { Stop(__func__); }
@end

@implementation AUAudioUnitBus
- (AVAudioFormat *)format { Stop(__func__); }
- (BOOL)setFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)shouldAllocateBuffer { Stop(__func__); }
- (void)setShouldAllocateBuffer:(BOOL)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSUInteger)index { Stop(__func__); }
- (AUAudioUnitBusType)busType { Stop(__func__); }
- (AUAudioUnit *)ownerAudioUnit { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedChannelLayoutTags { Stop(__func__); }
- (NSTimeInterval)contextPresentationLatency { Stop(__func__); }
- (void)setContextPresentationLatency:(NSTimeInterval)value { Stop(__func__); }
- (nullable instancetype)initWithFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedChannelCounts { Stop(__func__); }
- (void)setSupportedChannelCounts:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (AUAudioChannelCount)maximumChannelCount { Stop(__func__); }
- (void)setMaximumChannelCount:(AUAudioChannelCount)value { Stop(__func__); }
@end

@implementation AUAudioUnitBusArray
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType busses:(nonnull NSArray<AUAudioUnitBus *> *)busArray { Stop(__func__); }
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (nonnull AUAudioUnitBus *)objectAtIndexedSubscript:(NSUInteger)index { Stop(__func__); }
- (BOOL)isCountChangeable { Stop(__func__); }
- (BOOL)setBusCount:(NSUInteger)count error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)addObserverToAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void * _Nullable)context { Stop(__func__); }
- (void)removeObserverFromAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath context:(void * _Nullable)context { Stop(__func__); }
- (AUAudioUnit *)ownerAudioUnit { Stop(__func__); }
- (AUAudioUnitBusType)busType { Stop(__func__); }
- (void)replaceBusses:(nonnull NSArray<AUAudioUnitBus *> *)busArray { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation AUAudioUnitPreset
- (NSInteger)number { Stop(__func__); }
- (void)setNumber:(NSInteger)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUAudioUnitV2Bridge
- (AudioUnit)audioUnit { Stop(__func__); }
@end

@implementation AUParameter
- (AUValue)minValue { Stop(__func__); }
- (AUValue)maxValue { Stop(__func__); }
- (AudioUnitParameterUnit)unit { Stop(__func__); }
- (NSString *)unitName { Stop(__func__); }
- (AudioUnitParameterOptions)flags { Stop(__func__); }
- (AUParameterAddress)address { Stop(__func__); }
- (NSArray<NSString *> *)valueStrings { Stop(__func__); }
- (NSArray<NSNumber *> *)dependentParameters { Stop(__func__); }
- (AUValue)value { Stop(__func__); }
- (void)setValue:(AUValue)value { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime eventType:(AUParameterAutomationEventType)eventType { Stop(__func__); }
- (nonnull NSString *)stringFromValue:(const AUValue * _Nullable)value { Stop(__func__); }
- (AUValue)valueFromString:(nonnull NSString *)string { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUParameterGroup
- (NSArray<AUParameterNode *> *)children { Stop(__func__); }
- (NSArray<AUParameter *> *)allParameters { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUParameterNode
- (NSString *)identifier { Stop(__func__); }
- (NSString *)keyPath { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (nonnull NSString *)displayNameWithLength:(NSInteger)maximumLength { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterObserver:(nonnull AUParameterObserver)observer { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterRecordingObserver:(nonnull AUParameterRecordingObserver)observer { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterAutomationObserver:(nonnull AUParameterAutomationObserver)observer { Stop(__func__); }
- (void)removeParameterObserver:(nonnull AUParameterObserverToken)token { Stop(__func__); }
- (AUImplementorValueObserver)implementorValueObserver { Stop(__func__); }
- (void)setImplementorValueObserver:(AUImplementorValueObserver)value { Stop(__func__); }
- (AUImplementorValueProvider)implementorValueProvider { Stop(__func__); }
- (void)setImplementorValueProvider:(AUImplementorValueProvider)value { Stop(__func__); }
- (AUImplementorStringFromValueCallback)implementorStringFromValueCallback { Stop(__func__); }
- (void)setImplementorStringFromValueCallback:(AUImplementorStringFromValueCallback)value { Stop(__func__); }
- (AUImplementorValueFromStringCallback)implementorValueFromStringCallback { Stop(__func__); }
- (void)setImplementorValueFromStringCallback:(AUImplementorValueFromStringCallback)value { Stop(__func__); }
- (AUImplementorDisplayNameWithLengthCallback)implementorDisplayNameWithLengthCallback { Stop(__func__); }
- (void)setImplementorDisplayNameWithLengthCallback:(AUImplementorDisplayNameWithLengthCallback)value { Stop(__func__); }
@end

@implementation AUParameterTree
- (AUParameter * _Nullable)parameterWithAddress:(AUParameterAddress)address { Stop(__func__); }
- (AUParameter * _Nullable)parameterWithID:(AudioUnitParameterID)paramID scope:(AudioUnitScope)scope element:(AudioUnitElement)element { Stop(__func__); }
+ (nonnull AUParameter *)createParameterWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name address:(AUParameterAddress)address min:(AUValue)min max:(AUValue)max unit:(AudioUnitParameterUnit)unit unitName:(NSString * _Nullable)unitName flags:(AudioUnitParameterOptions)flags valueStrings:(NSArray<NSString *> * _Nullable)valueStrings dependentParameters:(NSArray<NSNumber *> * _Nullable)dependentParameters { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name children:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupTemplate:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupFromTemplate:(nonnull AUParameterGroup *)templateGroup identifier:(nonnull NSString *)identifier name:(nonnull NSString *)name addressOffset:(AUParameterAddress)addressOffset { Stop(__func__); }
+ (nonnull AUParameterTree *)createTreeWithChildren:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
@end
