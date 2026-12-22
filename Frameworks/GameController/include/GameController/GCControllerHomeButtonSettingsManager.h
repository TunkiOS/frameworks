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

enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingSystemAction : NSInteger {
    GCControllerHomeButtonSettingSystemActionUnavailable = -1,
    GCControllerHomeButtonSettingSystemActionOther = 0,
    GCControllerHomeButtonSettingSystemActionOpenCurrentApplication = 1,
    GCControllerHomeButtonSettingSystemActionDisabled API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, visionos) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingInAppAction : NSInteger;
typedef enum GCControllerHomeButtonSettingInAppAction GCControllerHomeButtonSettingInAppAction;

enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingInAppAction : NSInteger {
    GCControllerHomeButtonSettingInAppActionUnavailable = -1,
    GCControllerHomeButtonSettingInAppActionDefault __attribute__((swift_name("systemDefault"))) = 0,
    GCControllerHomeButtonSettingInAppActionDefer = 1,
    GCControllerHomeButtonSettingInAppActionDisabled API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, visionos) = 9223372036854775807L
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingCustomizationStatus : NSInteger;
typedef enum GCControllerHomeButtonSettingCustomizationStatus GCControllerHomeButtonSettingCustomizationStatus;

enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingCustomizationStatus : NSInteger {
    GCControllerHomeButtonSettingCustomizationDefault __attribute__((swift_name("systemDefault"))) = 0,
    GCControllerHomeButtonSettingCustomizationUser
};
enum __attribute__((enum_extensibility(open))) GCControllerHomeButtonSettingsCustomizationActivity : NSInteger;
typedef enum GCControllerHomeButtonSettingsCustomizationActivity GCControllerHomeButtonSettingsCustomizationActivity;

enum API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) GCControllerHomeButtonSettingsCustomizationActivity : NSInteger {
    GCControllerHomeButtonSettingsCustomizeSystemActionActivity __attribute__((swift_name("customizeSystemAction"))) = 1,
    GCControllerHomeButtonSettingsCustomizeInAppActionActivity __attribute__((swift_name("customizeInAppAction")))
};
typedef void (^GCControllerHomeButtonSettingsDidChangeHandler)(GCControllerHomeButtonSettingsManager * _Nonnull) __attribute__((swift_private));

API_AVAILABLE(macos(27.0), ios(27.0), visionos(27.0)) API_UNAVAILABLE(tvos) __attribute__((swift_private))
@interface GCControllerHomeButtonSettingsManager : NSObject
- (nonnull instancetype)initWithQueue:(nullable dispatch_queue_t)queue __attribute__((objc_designated_initializer));
- (nonnull instancetype)init;
@property (copy, atomic, nullable) GCControllerHomeButtonSettingsDidChangeHandler settingsDidChangeHandler;
- (BOOL)openControllerHomeButtonSettingsForActivity:(GCControllerHomeButtonSettingsCustomizationActivity)activity error:(NSError * _Nullable * _Nullable)error;
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error;
- (GCControllerHomeButtonSettingSystemAction)readControllerHomeButtonSystemActionWithError:(NSError * _Nullable * _Nullable)error;
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppAction:(GCControllerHomeButtonSettingCustomizationStatus * _Nullable)customization withError:(NSError * _Nullable * _Nullable)error;
- (GCControllerHomeButtonSettingInAppAction)readControllerHomeButtonInAppActionWithError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
