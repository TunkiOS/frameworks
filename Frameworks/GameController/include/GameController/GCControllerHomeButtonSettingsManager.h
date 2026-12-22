#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

@class GCControllerHomeButtonSettingsManager;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingSystemAction : NSInteger;
typedef enum GCControllerHomeButtonSettingSystemAction GCControllerHomeButtonSettingSystemAction;

/// What the home button does outside of programs.
enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingSystemAction : NSInteger {
    /// It isn't known.
    GCControllerHomeButtonSettingSystemActionUnavailable = -1,
    /// Something else.
    GCControllerHomeButtonSettingSystemActionOther = 0,
    /// It opens this program.
    GCControllerHomeButtonSettingSystemActionOpenCurrentApplication = 1,
    /// Nothing.
    GCControllerHomeButtonSettingSystemActionDisabled API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, visionos) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingInAppAction : NSInteger;
typedef enum GCControllerHomeButtonSettingInAppAction GCControllerHomeButtonSettingInAppAction;

/// What the home button does in this program.
enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingInAppAction : NSInteger {
    /// It isn't known.
    GCControllerHomeButtonSettingInAppActionUnavailable = -1,
    /// What it does everywhere.
    GCControllerHomeButtonSettingInAppActionDefault __attribute__((swift_name("systemDefault"))) = 0,
    /// What the program says.
    GCControllerHomeButtonSettingInAppActionDefer = 1,
    /// Nothing.
    GCControllerHomeButtonSettingInAppActionDisabled API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, visionos) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingCustomizationStatus : NSInteger;
typedef enum GCControllerHomeButtonSettingCustomizationStatus GCControllerHomeButtonSettingCustomizationStatus;

/// Who has set what the home button does.
enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingCustomizationStatus : NSInteger {
    /// Nobody.
    GCControllerHomeButtonSettingCustomizationDefault __attribute__((swift_name("systemDefault"))) = 0,
    /// The user.
    GCControllerHomeButtonSettingCustomizationUser
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingsCustomizationActivity : NSInteger;
typedef enum GCControllerHomeButtonSettingsCustomizationActivity GCControllerHomeButtonSettingsCustomizationActivity;

/// What to set.
enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingsCustomizationActivity : NSInteger {
    /// What the home button does outside of programs.
    GCControllerHomeButtonSettingsCustomizeSystemActionActivity __attribute__((swift_name("customizeSystemAction"))) = 1,
    /// What the home button does in this program.
    GCControllerHomeButtonSettingsCustomizeInAppActionActivity __attribute__((swift_name("customizeInAppAction")))
};
/// Is told that the user has given the home button another meaning.
typedef void (^GCControllerHomeButtonSettingsDidChangeHandler)(GCControllerHomeButtonSettingsManager * _Nonnull) __attribute__((swift_private));

/// Tells what the home button does.
API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) __attribute__((swift_private))
@interface GCControllerHomeButtonSettingsManager : NSObject
/// Makes a manager that calls its handler on a queue.
- (nonnull instancetype)initWithQueue:(nullable dispatch_queue_t)queue __attribute__((objc_designated_initializer));
/// Not for programs.
- (nonnull instancetype)init;
/// Called when the user has set something else.
@property (copy, atomic, nullable) GCControllerHomeButtonSettingsDidChangeHandler settingsDidChangeHandler;
/// Opens the settings, and returns whether that worked.
- (BOOL)openControllerHomeButtonSettingsForActivity:(GCControllerHomeButtonSettingsCustomizationActivity)activity error:(NSError * _Nullable * _Nullable)error;
/// Finds what the button does outside of programs, and who has set that.
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error;
/// What the button does outside of programs.
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemActionWithError:(NSError * _Nullable * _Nullable)error;
/// Finds what the button does in this program, and who has set that.
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error;
/// What the button does in this program.
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppActionWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
