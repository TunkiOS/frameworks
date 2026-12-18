#import <Foundation/Foundation.h>
#import <CoreBluetooth/CBManagerAuthorization.h>

NS_ASSUME_NONNULL_BEGIN

/** The state of a manager's radio. */
typedef NS_ENUM(NSInteger, CBManagerState) {
    /** The state has not been read yet; an update follows. */
    CBManagerStateUnknown = 0,
    /** The connection to the system's Bluetooth service is being re-established. */
    CBManagerStateResetting,
    /** This device has no Bluetooth low energy radio. */
    CBManagerStateUnsupported,
    /** The app may not use Bluetooth. */
    CBManagerStateUnauthorized,
    /** Bluetooth is switched off. */
    CBManagerStatePoweredOff,
    /** Bluetooth is on and ready. */
    CBManagerStatePoweredOn,
};

/** The base of the central and peripheral managers: it carries the radio's state and the app's authorization. */
@interface CBManager : NSObject

/** The state of the radio; a manager reports a change to its delegate. */
@property (nonatomic, assign, readonly) CBManagerState state;

/** The app's authorization to use Bluetooth, as this manager sees it. */
@property (nonatomic, assign, readonly) CBManagerAuthorization authorization;

/** The app's authorization to use Bluetooth, before any manager exists. */
@property (class, nonatomic, assign, readonly) CBManagerAuthorization authorization;

@end

NS_ASSUME_NONNULL_END
