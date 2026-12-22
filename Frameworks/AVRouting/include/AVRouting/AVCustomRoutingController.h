#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVRouting/AVRoutingDefines.h>

@class AVCustomDeviceRoute;
@class AVCustomRoutingEvent;
@class AVCustomRoutingActionItem;
@class AVCustomRoutingPartialIP;
@protocol AVCustomRoutingControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSNotificationName AVCustomRoutingControllerAuthorizedRoutesDidChangeNotification __attribute__((swift_name("AVCustomRoutingController.authorizedRoutesDidChange"))) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVCustomRoutingController : NSObject
@property (nonatomic, weak, nullable) id<AVCustomRoutingControllerDelegate> delegate API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic) NSArray<AVCustomDeviceRoute *> *authorizedRoutes API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (nonatomic, strong) NSArray<AVCustomRoutingPartialIP *> *knownRouteIPs API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos);
@property (nonatomic, strong) NSArray<AVCustomRoutingActionItem *> *customActionItems API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)invalidateAuthorizationForRoute:(nonnull AVCustomDeviceRoute *)route;
- (void)setActive:(BOOL)active forRoute:(nonnull AVCustomDeviceRoute *)route;
- (BOOL)isRouteActive:(nonnull AVCustomDeviceRoute *)route;
@end

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol AVCustomRoutingControllerDelegate <NSObject>
- (void)customRoutingController:(nonnull AVCustomRoutingController *)controller handleEvent:(nonnull AVCustomRoutingEvent *)event completionHandler:(nonnull void (^)(BOOL))completionHandler;
@optional
- (void)customRoutingController:(nonnull AVCustomRoutingController *)controller eventDidTimeOut:(nonnull AVCustomRoutingEvent *)event;
- (void)customRoutingController:(nonnull AVCustomRoutingController *)controller didSelectItem:(nonnull AVCustomRoutingActionItem *)customActionItem;
@end

API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVCustomRoutingPartialIP : NSObject
@property (readonly, copy, nonatomic) NSData *address API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, copy, nonatomic) NSData *mask API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull instancetype)initWithAddress:(nonnull NSData *)address mask:(nonnull NSData *)mask API_AVAILABLE(ios(16.1)) API_UNAVAILABLE(macos, tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
