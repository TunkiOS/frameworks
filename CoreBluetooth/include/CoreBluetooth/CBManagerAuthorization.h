#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** Whether the app may use Bluetooth. */
typedef NS_ENUM(NSInteger, CBManagerAuthorization) {
    /** The user has not been asked yet. */
    CBManagerAuthorizationNotDetermined = 0,
    /** Bluetooth use is restricted by the system, for example by a policy. */
    CBManagerAuthorizationRestricted,
    /** The user refused access. */
    CBManagerAuthorizationDenied,
    /** The app may use Bluetooth at any time. */
    CBManagerAuthorizationAllowedAlways
};

NS_ASSUME_NONNULL_END
