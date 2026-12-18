#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>
#import <CoreWLAN/CoreWLANTypes.h>

NS_ASSUME_NONNULL_BEGIN

@class CWInterface;

/** What a delegate implements to hear about events a client monitors. All requirements are optional. */
@protocol CWEventDelegate
@optional

/** The connection to the Wi-Fi service was interrupted. */
- (void)clientConnectionInterrupted;

/** The connection to the Wi-Fi service ended and cannot be used again. */
- (void)clientConnectionInvalidated;

/** The named interface was powered on or off. */
- (void)powerStateDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface changed network. */
- (void)ssidDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface changed access point. */
- (void)bssidDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface's country code changed. */
- (void)countryCodeDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface's link changed. */
- (void)linkDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface's signal strength or transmit rate changed. */
- (void)linkQualityDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName rssi:(NSInteger)rssi transmitRate:(double)transmitRate;

/** The named interface's mode changed. */
- (void)modeDidChangeForWiFiInterfaceWithName:(NSString *)interfaceName;

/** The named interface's scan results changed. */
- (void)scanCacheUpdatedForWiFiInterfaceWithName:(NSString *)interfaceName;

@end

/** A connection to the system's Wi-Fi service: it hands out interfaces and reports events. */
CW_CLASS_AVAILABLE(10_10)
@interface CWWiFiClient : NSObject

/** The object told about monitored events; held weakly. Callbacks arrive on the main queue. */
@property (nonatomic, nullable) id<CWEventDelegate> delegate CW_AVAILABLE(10_10);

/** The client every caller shares. */
+ (CWWiFiClient *)sharedWiFiClient CW_AVAILABLE(10_10);

/** Creates a client of its own. */
- (instancetype)init CW_AVAILABLE(10_10);

/** The default Wi-Fi interface, or nil when the system has none. */
- (nullable CWInterface *)interface CW_AVAILABLE(10_10);

/** The names of the system's Wi-Fi interfaces. */
- (nullable NSArray<NSString *> *)interfaceNames CW_AVAILABLE(13_0);

/** The names of the system's Wi-Fi interfaces. */
+ (nullable NSArray<NSString *> *)interfaceNames CW_DEPRECATED_MSG(10_10, 13_0, "Use -[CWWiFiClient interfaceNames] instead");

/** The interface with the given name, or the default one for nil. */
- (nullable CWInterface *)interfaceWithName:(nullable NSString *)interfaceName CW_AVAILABLE(10_10);

/** All of the system's Wi-Fi interfaces. */
- (nullable NSArray<CWInterface *> *)interfaces CW_AVAILABLE(10_10);

/** Starts telling the delegate about events of a kind. */
- (BOOL)startMonitoringEventWithType:(CWEventType)type error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_10);

/** Stops telling the delegate about events of a kind. */
- (BOOL)stopMonitoringEventWithType:(CWEventType)type error:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_10);

/** Stops all monitoring. */
- (BOOL)stopMonitoringAllEventsAndReturnError:(out NSError * _Nullable * _Nullable)error CW_AVAILABLE(10_10);

@end

NS_ASSUME_NONNULL_END
