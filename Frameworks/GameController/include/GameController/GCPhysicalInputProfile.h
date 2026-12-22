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

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCPhysicalInputProfile : NSObject
@property (readonly, nonatomic, weak) id<GCDevice> _Nullable device API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, atomic) NSTimeInterval lastEventTimestamp API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) BOOL hasRemappedElements API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (copy, nonatomic, nullable) void (^valueDidChangeHandler)(__kindof GCPhysicalInputProfile * _Nonnull __strong, GCControllerElement * _Nonnull) API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerElement *> * _Nonnull elements API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerButtonInput *> * _Nonnull buttons API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerAxisInput *> * _Nonnull axes API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerDirectionPad *> * _Nonnull dpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSDictionary<NSString *,GCControllerTouchpad *> * _Nonnull touchpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSSet<GCControllerElement *> * _Nonnull allElements API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSSet<GCControllerButtonInput *> * _Nonnull allButtons API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSSet<GCControllerAxisInput *> * _Nonnull allAxes API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSSet<GCControllerDirectionPad *> * _Nonnull allDpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic, strong) NSSet<GCControllerTouchpad *> * _Nonnull allTouchpads API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
- (__kindof GCControllerElement * _Nullable)objectForKeyedSubscript:(nonnull NSString *)key API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (nonnull instancetype)capture API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (void)setStateFromPhysicalInput:(nonnull GCPhysicalInputProfile *)physicalInput API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
- (nonnull NSString *)mappedElementAliasForPhysicalInputName:(nonnull NSString *)inputName API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull NSSet<NSString *> *)mappedPhysicalInputNamesForElementAlias:(nonnull NSString *)elementAlias API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
