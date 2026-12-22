#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <AudioToolbox/AudioUnitProperties.h>
#include <Foundation/Foundation.h>

@class AUParameter;
typedef float AUValue;
typedef uint64_t AUParameterAddress;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUParameterAutomationEventType : uint32_t;
typedef enum AUParameterAutomationEventType AUParameterAutomationEventType;

enum AUParameterAutomationEventType : uint32_t {
    AUParameterAutomationEventTypeValue = 0,
    AUParameterAutomationEventTypeTouch = 1,
    AUParameterAutomationEventTypeRelease = 2
};

struct AURecordedParameterEvent {
    uint64_t hostTime;
    AUParameterAddress address;
    AUValue value;
};
typedef struct AURecordedParameterEvent AURecordedParameterEvent;

struct AUParameterAutomationEvent {
    uint64_t hostTime;
    AUParameterAddress address;
    AUValue value;
    AUParameterAutomationEventType eventType;
    uint64_t reserved;
};
typedef struct AUParameterAutomationEvent AUParameterAutomationEvent;
typedef void (^AUParameterObserver)(AUParameterAddress, AUValue);
typedef void (^AUParameterRecordingObserver)(NSInteger, const AURecordedParameterEvent * _Nonnull);
typedef void (^AUParameterAutomationObserver)(NSInteger, const AUParameterAutomationEvent * _Nonnull);
typedef void *AUParameterObserverToken;

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUParameterNode : NSObject
@property (readonly, copy, atomic) NSString * _Nonnull identifier;
@property (readonly, copy, atomic) NSString * _Nonnull keyPath;
@property (readonly, copy, atomic) NSString * _Nonnull displayName;
- (nonnull NSString *)displayNameWithLength:(NSInteger)maximumLength;
- (nonnull AUParameterObserverToken)tokenByAddingParameterObserver:(nonnull AUParameterObserver)observer;
- (nonnull AUParameterObserverToken)tokenByAddingParameterRecordingObserver:(nonnull AUParameterRecordingObserver)observer;
- (nonnull AUParameterObserverToken)tokenByAddingParameterAutomationObserver:(nonnull AUParameterAutomationObserver)observer API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
- (void)removeParameterObserver:(nonnull AUParameterObserverToken)token;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUParameterGroup : AUParameterNode <NSSecureCoding>
@property (readonly, atomic) NSArray<AUParameterNode *> * _Nonnull children;
@property (readonly, atomic) NSArray<AUParameter *> * _Nonnull allParameters;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUParameterTree : AUParameterGroup <NSSecureCoding>
- (AUParameter * _Nullable)parameterWithAddress:(AUParameterAddress)address;
- (AUParameter * _Nullable)parameterWithID:(AudioUnitParameterID)paramID scope:(AudioUnitScope)scope element:(AudioUnitElement)element;
@end

API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0))
@interface AUParameter : AUParameterNode <NSSecureCoding>
@property (readonly, atomic) AUValue minValue;
@property (readonly, atomic) AUValue maxValue;
@property (readonly, atomic) AudioUnitParameterUnit unit;
@property (readonly, copy, atomic, nullable) NSString *unitName;
@property (readonly, atomic) AudioUnitParameterOptions flags;
@property (readonly, atomic) AUParameterAddress address;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *valueStrings;
@property (readonly, copy, atomic, nullable) NSArray<NSNumber *> *dependentParameters;
@property (atomic) AUValue value;
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator;
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime;
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime eventType:(AUParameterAutomationEventType)eventType API_AVAILABLE(macos(10.12), ios(10.0), watchos(3.0), tvos(10.0));
- (nonnull NSString *)stringFromValue:(const AUValue * _Nullable)value;
- (AUValue)valueFromString:(nonnull NSString *)string;
@end

#endif

#ifdef __cplusplus
}
#endif
