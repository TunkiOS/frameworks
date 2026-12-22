#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <AudioToolbox/AUAudioUnit.h>

#pragma pack(push, 4)
union AURenderEvent;
#pragma pack(pop)
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AURenderEventType : uint8_t;
typedef enum AURenderEventType AURenderEventType;

enum AURenderEventType : uint8_t {
    AURenderEventParameter = 1,
    AURenderEventParameterRamp = 2,
    AURenderEventMIDI = 8,
    AURenderEventMIDISysEx = 9,
    AURenderEventMIDIEventList = 10
};

#pragma pack(push, 4)
struct AURenderEventHeader {
    union AURenderEvent * _Nullable next;
    AUEventSampleTime eventSampleTime;
    AURenderEventType eventType;
    uint8_t reserved;
};
#pragma pack(pop)
typedef struct AURenderEventHeader AURenderEventHeader;

#pragma pack(push, 4)
struct AUParameterEvent {
    union AURenderEvent * _Nullable next;
    AUEventSampleTime eventSampleTime;
    AURenderEventType eventType;
    uint8_t reserved[3];
    AUAudioFrameCount rampDurationSampleFrames;
    AUParameterAddress parameterAddress;
    AUValue value;
};
#pragma pack(pop)
typedef struct AUParameterEvent AUParameterEvent;

#pragma pack(push, 4)
struct AUMIDIEvent {
    union AURenderEvent * _Nullable next;
    AUEventSampleTime eventSampleTime;
    AURenderEventType eventType;
    uint8_t reserved;
    uint16_t length;
    uint8_t cable;
    uint8_t data[3];
};
#pragma pack(pop)
typedef struct AUMIDIEvent AUMIDIEvent;

#pragma pack(push, 4)
struct AUMIDIEventList {
    union AURenderEvent * _Nullable next;
    AUEventSampleTime eventSampleTime;
    AURenderEventType eventType;
    uint8_t reserved;
    uint8_t cable;
    MIDIEventList eventList;
};
#pragma pack(pop)
typedef struct AUMIDIEventList AUMIDIEventList;

#pragma pack(push, 4)
union AURenderEvent {
    AURenderEventHeader head;
    AUParameterEvent parameter;
    AUMIDIEvent MIDI;
    AUMIDIEventList MIDIEventsList;
};
#pragma pack(pop)
typedef union AURenderEvent AURenderEvent;
typedef AUAudioUnitStatus (^AUInternalRenderBlock)(AudioUnitRenderActionFlags * _Nonnull, const AudioTimeStamp * _Nonnull, AUAudioFrameCount, NSInteger, AudioBufferList * _Nonnull, const AURenderEvent * _Nullable, AURenderPullInputBlock _Nullable __unsafe_unretained) __attribute__((nonblocking));

@interface AUAudioUnit(AUAudioUnitImplementation)
+ (void)registerSubclass:(nonnull Class)cls asComponentDescription:(AudioComponentDescription)componentDescription name:(nonnull NSString *)name version:(UInt32)version;
@property (readonly, nonatomic) AUInternalRenderBlock _Nonnull internalRenderBlock;
@property (readonly, nonatomic) AURenderContextObserver renderContextObserver API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
@property (atomic) NSInteger MIDIOutputBufferSizeHint API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0));
- (BOOL)shouldChangeToFormat:(nonnull AVAudioFormat *)format forBus:(nonnull AUAudioUnitBus *)bus;
- (void)setRenderResourcesAllocated:(BOOL)flag;
@end

@interface AUAudioUnitBus(AUAudioUnitImplementation)
- (nullable instancetype)initWithFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError;
@property (retain, nonatomic, nullable) NSArray<NSNumber *> *supportedChannelCounts;
@property (nonatomic) AUAudioChannelCount maximumChannelCount;
@end

@interface AUAudioUnitBusArray(AUAudioUnitBusImplementation)
- (void)replaceBusses:(nonnull NSArray<AUAudioUnitBus *> *)busArray;
@end

@interface AUParameterTree(Factory)
+ (nonnull AUParameter *)createParameterWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name address:(AUParameterAddress)address min:(AUValue)min max:(AUValue)max unit:(AudioUnitParameterUnit)unit unitName:(NSString * _Nullable)unitName flags:(AudioUnitParameterOptions)flags valueStrings:(NSArray<NSString *> * _Nullable)valueStrings dependentParameters:(NSArray<NSNumber *> * _Nullable)dependentParameters;
+ (nonnull AUParameterGroup *)createGroupWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name children:(nonnull NSArray<AUParameterNode *> *)children;
+ (nonnull AUParameterGroup *)createGroupTemplate:(nonnull NSArray<AUParameterNode *> *)children;
+ (nonnull AUParameterGroup *)createGroupFromTemplate:(nonnull AUParameterGroup *)templateGroup identifier:(nonnull NSString *)identifier name:(nonnull NSString *)name addressOffset:(AUParameterAddress)addressOffset;
+ (nonnull AUParameterTree *)createTreeWithChildren:(nonnull NSArray<AUParameterNode *> *)children;
@end

typedef void (^AUImplementorValueObserver)(AUParameter * _Nonnull __strong, AUValue);
typedef AUValue (^AUImplementorValueProvider)(AUParameter * _Nonnull);
typedef NSString * _Nonnull (^AUImplementorStringFromValueCallback)(AUParameter * _Nonnull __strong, const AUValue * _Nullable);
typedef AUValue (^AUImplementorValueFromStringCallback)(AUParameter * _Nonnull __strong, NSString * _Nonnull);
typedef NSString * _Nonnull (^AUImplementorDisplayNameWithLengthCallback)(AUParameterNode * _Nonnull __strong, NSInteger);

@interface AUParameterNode(AUParameterNodeImplementation)
@property (copy, atomic) AUImplementorValueObserver _Nonnull implementorValueObserver;
@property (copy, atomic) AUImplementorValueProvider _Nonnull implementorValueProvider;
@property (copy, atomic) AUImplementorStringFromValueCallback _Nonnull implementorStringFromValueCallback;
@property (copy, atomic) AUImplementorValueFromStringCallback _Nonnull implementorValueFromStringCallback;
@property (copy, atomic) AUImplementorDisplayNameWithLengthCallback _Nonnull implementorDisplayNameWithLengthCallback;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUAudioUnitV2Bridge : AUAudioUnit
@property (readonly, nonatomic) AudioUnit _Nonnull audioUnit API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@end

@protocol AUAudioUnitFactory <NSExtensionRequestHandling>
- (nullable AUAudioUnit *)createAudioUnitWithComponentDescription:(AudioComponentDescription)desc error:(NSError * _Nullable * _Nullable)error;
@end

#endif

#ifdef __cplusplus
}
#endif
