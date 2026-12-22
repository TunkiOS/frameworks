#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCSystemGestureState : NSInteger;
typedef enum GCSystemGestureState GCSystemGestureState;

enum __attribute__((swift_name("GCControllerElement.SystemGestureState"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) GCSystemGestureState : NSInteger {
    GCSystemGestureStateEnabled = 0,
    GCSystemGestureStateDisabled = 2,
    GCSystemGestureStateAlwaysReceive API_DEPRECATED("No longer supported.", macos(11.0, 27.0), ios(14.0, 27.0), tvos(14.0, 27.0), visionos(1.0, 27.0)) = 1
};

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerElement : NSObject
@property (readonly, nonatomic, weak, nullable) GCControllerElement *collection;
@property (readonly, getter=isAnalog, nonatomic) BOOL analog;
@property (nonatomic, strong, nullable) NSString *sfSymbolsName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (nonatomic, strong, nullable) NSString *localizedName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (nonatomic, strong, nullable) NSString *unmappedSfSymbolsName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (nonatomic, strong, nullable) NSString *unmappedLocalizedName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, copy, nonatomic) NSSet<NSString *> * _Nonnull aliases API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, getter=isBoundToSystemGesture, nonatomic) BOOL boundToSystemGesture API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readwrite, nonatomic) GCSystemGestureState preferredSystemGestureState API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
