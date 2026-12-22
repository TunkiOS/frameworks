#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <AudioToolbox/AUParameters.h>
#include <AudioToolbox/AudioUnitProperties.h>
#include <Foundation/NSExtensionRequestHandling.h>
#include <CoreMIDI/MIDIServices.h>

typedef UInt32 AUAudioObjectID;
@class AVAudioFormat;
@class AUAudioUnitBusArray;
@class AUAudioUnitBus;
@class AUAudioUnitPreset;
@class MIDICIProfile;
@class MIDICIProfileState;
typedef uint8_t MIDIChannelNumber;
@protocol AUAudioUnitFactory;
@protocol AUMessageChannel;
typedef OSStatus AUAudioUnitStatus;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum : AUEventSampleTime {
    AUEventSampleTimeImmediate = (AUEventSampleTime)18446744069414584320ULL
};
typedef uint32_t AUAudioFrameCount;
typedef uint32_t AUAudioChannelCount;
enum __attribute__((enum_extensibility(open))) AUAudioUnitBusType : NSInteger;
typedef enum AUAudioUnitBusType AUAudioUnitBusType;

enum AUAudioUnitBusType : NSInteger {
    AUAudioUnitBusTypeInput = 1,
    AUAudioUnitBusTypeOutput = 2
};
typedef AUAudioUnitStatus (^AURenderPullInputBlock)(AudioUnitRenderActionFlags * _Nonnull, const AudioTimeStamp * _Nonnull, AUAudioFrameCount, NSInteger, AudioBufferList * _Nonnull) __attribute__((nonblocking));
typedef AUAudioUnitStatus (^AURenderBlock)(AudioUnitRenderActionFlags * _Nonnull, const AudioTimeStamp * _Nonnull, AUAudioFrameCount, NSInteger, AudioBufferList * _Nonnull, AURenderPullInputBlock _Nullable) __attribute__((nonblocking));
typedef void (^AURenderObserver)(AudioUnitRenderActionFlags, const AudioTimeStamp * _Nonnull, AUAudioFrameCount, NSInteger) __attribute__((nonblocking));
typedef void (^AUScheduleParameterBlock)(AUEventSampleTime, AUAudioFrameCount, AUParameterAddress, AUValue) __attribute__((nonblocking));
typedef void (^AUScheduleMIDIEventBlock)(AUEventSampleTime, uint8_t, NSInteger, const uint8_t * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (^AUMIDIOutputEventBlock)(AUEventSampleTime, uint8_t, NSInteger, const uint8_t * _Nonnull) __attribute__((nonblocking));
typedef BOOL (^AUHostMusicalContextBlock)(double * _Nullable, double * _Nullable, NSInteger * _Nullable, double * _Nullable, NSInteger * _Nullable, double * _Nullable) __attribute__((nonblocking));
typedef void (^AUMIDICIProfileChangedBlock)(uint8_t, MIDIChannelNumber, MIDICIProfile * _Nonnull __strong, BOOL) API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AUHostTransportStateFlags : NSUInteger;
typedef enum AUHostTransportStateFlags AUHostTransportStateFlags;

enum AUHostTransportStateFlags : NSUInteger {
    AUHostTransportStateChanged = 1,
    AUHostTransportStateMoving = 2,
    AUHostTransportStateRecording = 4,
    AUHostTransportStateCycling = 8
};
typedef BOOL (^AUHostTransportStateBlock)(AUHostTransportStateFlags * _Nullable, double * _Nullable, double * _Nullable, double * _Nullable) __attribute__((nonblocking));

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUAudioUnit : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription error:(NSError * _Nullable * _Nullable)outError;
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(AUAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler;
@property (readonly, atomic) AudioComponentDescription componentDescription;
@property (readonly, atomic) AudioComponent _Nonnull component;
@property (readonly, copy, atomic, nullable) NSString *componentName;
@property (readonly, copy, atomic, nullable) NSString *audioUnitName;
@property (readonly, copy, atomic, nullable) NSString *manufacturerName;
@property (readonly, copy, atomic, nullable) NSString *audioUnitShortName API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, atomic) uint32_t componentVersion;
- (BOOL)allocateRenderResourcesAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (void)deallocateRenderResources;
@property (readonly, atomic) BOOL renderResourcesAllocated;
- (void)reset;
@property (readonly, atomic) AUAudioUnitBusArray * _Nonnull inputBusses;
@property (readonly, atomic) AUAudioUnitBusArray * _Nonnull outputBusses;
@property (readonly, atomic) AURenderBlock _Nonnull renderBlock;
@property (readonly, atomic) AUScheduleParameterBlock _Nonnull scheduleParameterBlock;
- (NSInteger)tokenByAddingRenderObserver:(nonnull AURenderObserver)observer;
- (void)removeRenderObserver:(NSInteger)token;
@property (atomic) AUAudioFrameCount maximumFramesToRender;
@property (retain, atomic, nullable) AUParameterTree *parameterTree;
- (nonnull NSArray<NSNumber *> *)parametersForOverviewWithCount:(NSInteger)count;
@property (readonly, atomic) BOOL allParameterValues;
@property (readonly, getter=isMusicDeviceOrEffect, atomic) BOOL musicDeviceOrEffect;
@property (readonly, atomic) NSInteger virtualMIDICableCount;
@property (readonly, atomic, nullable) AUScheduleMIDIEventBlock scheduleMIDIEventBlock;
@property (readonly, atomic, nullable) AUMIDIEventListBlock scheduleMIDIEventListBlock API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, atomic) NSArray<NSString *> * _Nonnull MIDIOutputNames API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (readonly, atomic) BOOL providesUserInterface API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (copy, atomic, nullable) AUMIDIOutputEventBlock MIDIOutputEventBlock API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (copy, atomic, nullable) AUMIDIEventListBlock MIDIOutputEventListBlock API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@property (readonly, atomic) MIDIProtocolID AudioUnitMIDIProtocol API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@property (atomic) MIDIProtocolID hostMIDIProtocol API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@property (copy, atomic, nullable) NSDictionary<NSString *,id> *fullState;
@property (copy, atomic, nullable) NSDictionary<NSString *,id> *fullStateForDocument;
@property (readonly, copy, atomic, nullable) NSArray<AUAudioUnitPreset *> *factoryPresets;
@property (readonly, copy, atomic) NSArray<AUAudioUnitPreset *> * _Nonnull userPresets API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
- (BOOL)saveUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (BOOL)deleteUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (nullable NSDictionary<NSString *,id> *)presetStateFor:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
@property (readonly, atomic) BOOL supportsUserPresets API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, atomic) BOOL isLoadedInProcess API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (retain, atomic, nullable) AUAudioUnitPreset *currentPreset;
@property (readonly, atomic) NSTimeInterval latency;
@property (readonly, atomic) NSTimeInterval tailTime;
@property (atomic) NSInteger renderQuality;
@property (atomic) BOOL shouldBypassEffect;
@property (readonly, atomic) BOOL canProcessInPlace;
@property (getter=isRenderingOffline, atomic) BOOL renderingOffline;
@property (readonly, copy, atomic, nullable) NSArray<NSNumber *> *channelCapabilities;
@property (copy, atomic, nullable) AUHostMusicalContextBlock musicalContextBlock;
@property (copy, atomic, nullable) AUHostTransportStateBlock transportStateBlock;
@property (copy, atomic, nullable) NSString *contextName;
@property (readonly, atomic) NSArray * _Nonnull migrateFromPlugin API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0));
@property (readonly, atomic) BOOL supportsMPE API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
@property (copy, atomic, nullable) NSArray<NSNumber *> *channelMap API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), watchos(3.0));
- (nonnull MIDICIProfileState *)profileStateForCable:(uint8_t)cable channel:(MIDIChannelNumber)channel API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
- (BOOL)enableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
- (BOOL)disableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.14), ios(12.0)) API_UNAVAILABLE(watchos, tvos);
@property (nonatomic, nullable) AUMIDICIProfileChangedBlock profileChangedBlock API_AVAILABLE(ios(12.0), macos(10.14)) API_UNAVAILABLE(tvos, watchos);
- (nonnull id<AUMessageChannel>)messageChannelFor:(nonnull NSString *)channelName API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos);
@end

typedef void (^AUInputHandler)(AudioUnitRenderActionFlags * _Nonnull, const AudioTimeStamp * _Nonnull, AUAudioFrameCount, NSInteger) __attribute__((nonblocking));

@interface AUAudioUnit(AUAudioInputOutputUnit)
@property (readonly, nonatomic) BOOL canPerformInput;
@property (readonly, nonatomic) BOOL canPerformOutput;
@property (getter=isInputEnabled, nonatomic) BOOL inputEnabled;
@property (getter=isOutputEnabled, nonatomic) BOOL outputEnabled;
@property (copy, nonatomic, nullable) AURenderPullInputBlock outputProvider;
@property (copy, nonatomic, nullable) AUInputHandler inputHandler;
@property (readonly, nonatomic) AUAudioObjectID deviceID;
- (BOOL)setDeviceID:(AUAudioObjectID)deviceID error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nonatomic) NSTimeInterval deviceInputLatency API_AVAILABLE(macos(10.13));
@property (readonly, nonatomic) NSTimeInterval deviceOutputLatency API_AVAILABLE(macos(10.13));
@property (readonly, getter=isRunning, nonatomic) BOOL running API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (BOOL)startHardwareAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (void)stopHardware;
@property (readonly, atomic) os_workgroup_t osWorkgroup API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUAudioUnitBusArray : NSObject <NSFastEnumeration>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType busses:(nonnull NSArray<AUAudioUnitBus *> *)busArray __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType;
@property (readonly, atomic) NSUInteger count;
- (nonnull AUAudioUnitBus *)objectAtIndexedSubscript:(NSUInteger)index;
@property (readonly, getter=isCountChangeable, atomic) BOOL countChangeable;
- (BOOL)setBusCount:(NSUInteger)count error:(NSError * _Nullable * _Nullable)outError;
- (void)addObserverToAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void * _Nullable)context;
- (void)removeObserverFromAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath context:(void * _Nullable)context;
@property (readonly, assign, atomic) AUAudioUnit * _Nonnull ownerAudioUnit;
@property (readonly, atomic) AUAudioUnitBusType busType;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUAudioUnitBus : NSObject
@property (readonly, atomic) AVAudioFormat * _Nonnull format;
- (BOOL)setFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError;
@property (atomic) BOOL shouldAllocateBuffer API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
@property (getter=isEnabled, atomic) BOOL enabled;
@property (copy, atomic, nullable) NSString *name;
@property (readonly, atomic) NSUInteger index;
@property (readonly, atomic) AUAudioUnitBusType busType;
@property (readonly, assign, atomic) AUAudioUnit * _Nonnull ownerAudioUnit;
@property (readonly, copy, atomic, nullable) NSArray<NSNumber *> *supportedChannelLayoutTags;
@property (atomic) NSTimeInterval contextPresentationLatency;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUAudioUnitPreset : NSObject <NSSecureCoding>
@property (atomic) NSInteger number;
@property (copy, atomic) NSString * _Nonnull name;
@end

typedef NSDictionary * _Nonnull (^CallHostBlock)(NSDictionary * _Nonnull);

API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(tvos, watchos)
@protocol AUMessageChannel
@optional
- (nonnull NSDictionary *)callAudioUnit:(nonnull NSDictionary *)message;
@property (copy, atomic, nullable) CallHostBlock callHostBlock;
@end

@class CASpatialAudioExperience;

API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AUAudioUnit(IntendedSpatialExperience)
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private));
@end

#endif

#ifdef __cplusplus
}
#endif
