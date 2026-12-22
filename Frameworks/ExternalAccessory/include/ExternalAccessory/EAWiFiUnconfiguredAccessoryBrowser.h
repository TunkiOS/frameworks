#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class EAWiFiUnconfiguredAccessory;
@class UIViewController;
@protocol EAWiFiUnconfiguredAccessoryBrowserDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) EAWiFiUnconfiguredAccessoryBrowserState : NSInteger;
typedef enum EAWiFiUnconfiguredAccessoryBrowserState EAWiFiUnconfiguredAccessoryBrowserState;

enum EAWiFiUnconfiguredAccessoryBrowserState : NSInteger {
    EAWiFiUnconfiguredAccessoryBrowserStateWiFiUnavailable = 0,
    EAWiFiUnconfiguredAccessoryBrowserStateStopped,
    EAWiFiUnconfiguredAccessoryBrowserStateSearching,
    EAWiFiUnconfiguredAccessoryBrowserStateConfiguring
};
enum __attribute__((enum_extensibility(open))) EAWiFiUnconfiguredAccessoryConfigurationStatus : NSInteger;
typedef enum EAWiFiUnconfiguredAccessoryConfigurationStatus EAWiFiUnconfiguredAccessoryConfigurationStatus;

enum EAWiFiUnconfiguredAccessoryConfigurationStatus : NSInteger {
    EAWiFiUnconfiguredAccessoryConfigurationStatusSuccess = 0,
    EAWiFiUnconfiguredAccessoryConfigurationStatusUserCancelledConfiguration,
    EAWiFiUnconfiguredAccessoryConfigurationStatusFailed
};

__attribute__((visibility("default"))) API_UNAVAILABLE(macos)
@interface EAWiFiUnconfiguredAccessoryBrowser : NSObject
@property (nonatomic, weak, nullable) id<EAWiFiUnconfiguredAccessoryBrowserDelegate> delegate;
@property (readonly, copy, atomic) NSSet<EAWiFiUnconfiguredAccessory *> * _Nonnull unconfiguredAccessories;
- (nonnull instancetype)initWithDelegate:(nullable id<EAWiFiUnconfiguredAccessoryBrowserDelegate>)delegate queue:(nullable dispatch_queue_t)queue API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)startSearchingForUnconfiguredAccessoriesMatchingPredicate:(nullable NSPredicate *)predicate API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)stopSearchingForUnconfiguredAccessories API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)configureAccessory:(nonnull EAWiFiUnconfiguredAccessory *)accessory withConfigurationUIOnViewController:(nonnull UIViewController *)viewController API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

@protocol EAWiFiUnconfiguredAccessoryBrowserDelegate <NSObject>
- (void)accessoryBrowser:(nonnull EAWiFiUnconfiguredAccessoryBrowser *)browser didUpdateState:(EAWiFiUnconfiguredAccessoryBrowserState)state API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)accessoryBrowser:(nonnull EAWiFiUnconfiguredAccessoryBrowser *)browser didFindUnconfiguredAccessories:(nonnull NSSet<EAWiFiUnconfiguredAccessory *> *)accessories API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)accessoryBrowser:(nonnull EAWiFiUnconfiguredAccessoryBrowser *)browser didRemoveUnconfiguredAccessories:(nonnull NSSet<EAWiFiUnconfiguredAccessory *> *)accessories API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
- (void)accessoryBrowser:(nonnull EAWiFiUnconfiguredAccessoryBrowser *)browser didFinishConfiguringAccessory:(nonnull EAWiFiUnconfiguredAccessory *)accessory withStatus:(EAWiFiUnconfiguredAccessoryConfigurationStatus)status API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
