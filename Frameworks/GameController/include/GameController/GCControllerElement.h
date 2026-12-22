#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCSystemGestureState : NSInteger;
typedef enum GCSystemGestureState GCSystemGestureState;

/// Whether the system uses a button for itself.
enum __attribute__((swift_name("GCControllerElement.SystemGestureState"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) GCSystemGestureState : NSInteger {
    /// It does. The program is told once it is clear that no gesture was meant.
    GCSystemGestureStateEnabled = 0,
    /// It doesn't.
    GCSystemGestureStateDisabled = 2,
    /// It does, and the program is told at once.
    GCSystemGestureStateAlwaysReceive API_DEPRECATED("No longer supported.", macos(11.0, 27.0), ios(14.0, 27.0), tvos(14.0, 27.0), visionos(1.0, 27.0)) = 1
};

/// A part of a controller.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0))
@interface GCControllerElement : NSObject
/// The part that this one belongs to.
@property (readonly, nonatomic, weak, nullable) GCControllerElement *collection;
/// Whether there are values between the ends.
@property (readonly, getter=isAnalog, nonatomic) BOOL analog;
/// The symbol for it, as the user has set the buttons.
@property (nonatomic, strong, nullable) NSString *sfSymbolsName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Its name, as the user has set the buttons.
@property (nonatomic, strong, nullable) NSString *localizedName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// The symbol for it, whatever the user has set.
@property (nonatomic, strong, nullable) NSString *unmappedSfSymbolsName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Its name, whatever the user has set.
@property (nonatomic, strong, nullable) NSString *unmappedLocalizedName API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// All names that it can be found by.
@property (readonly, copy, nonatomic) NSSet<NSString *> * _Nonnull aliases API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether the system uses it for something.
@property (readonly, getter=isBoundToSystemGesture, nonatomic) BOOL boundToSystemGesture API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
/// Whether the system should use it.
@property (readwrite, nonatomic) GCSystemGestureState preferredSystemGestureState API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
