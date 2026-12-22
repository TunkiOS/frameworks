#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

@protocol GCDevice;
@class GCControllerElement;
@class GCControllerButtonInput;
@class GCControllerAxisInput;
@class GCControllerDirectionPad;
@class GCControllerTouchpad;

#ifdef __cplusplus
extern "C" {
#endif

/// The parts of a device, by their names.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCPhysicalInputProfile : NSObject
/// The device.
@property (readonly, nonatomic, weak) id<GCDevice> _Nullable device API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// When something last changed, in seconds since the device was started.
@property (readonly, atomic) NSTimeInterval lastEventTimestamp API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether the user has given buttons other meanings.
@property (readonly, nonatomic) BOOL hasRemappedElements API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
/// Called with a part when it has changed.
@property (copy, nonatomic, nullable) void (^valueDidChangeHandler)(__kindof GCPhysicalInputProfile * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
/// All parts by their names.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerElement *> * _Nonnull elements API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The buttons by their names.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerButtonInput *> * _Nonnull buttons API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The axes by their names.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerAxisInput *> * _Nonnull axes API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The direction pads and sticks by their names.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerDirectionPad *> * _Nonnull dpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The touchpads by their names.
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerTouchpad *> * _Nonnull touchpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All parts.
@property (readonly, nonatomic, strong) NSSet<GCControllerElement *> * _Nonnull allElements API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All buttons.
@property (readonly, nonatomic, strong) NSSet<GCControllerButtonInput *> * _Nonnull allButtons API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All axes.
@property (readonly, nonatomic, strong) NSSet<GCControllerAxisInput *> * _Nonnull allAxes API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All direction pads and sticks.
@property (readonly, nonatomic, strong) NSSet<GCControllerDirectionPad *> * _Nonnull allDpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All touchpads.
@property (readonly, nonatomic, strong) NSSet<GCControllerTouchpad *> * _Nonnull allTouchpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The part with a name.
- (__kindof GCControllerElement * _Nullable)objectForKeyedSubscript:(nonnull NSString *)key API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// The parts as they are now, which no longer change.
- (nonnull instancetype)capture API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// Takes the values of another, in a state that no longer changes.
- (void)setStateFromPhysicalInput:(nonnull GCPhysicalInputProfile *)physicalInput API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
/// What the user has set a part to be.
- (nonnull NSString *)mappedElementAliasForPhysicalInputName:(nonnull NSString *)inputName API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The parts that the user has set to be another.
- (nonnull NSSet<NSString *> *)mappedPhysicalInputNamesForElementAlias:(nonnull NSString *)elementAlias API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
