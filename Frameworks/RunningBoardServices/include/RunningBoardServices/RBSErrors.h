// Written for this project: Apple publishes no header for these names. They are in the SDK's list of exports, and the values are
// those read on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The domain of the errors that taking or ending an assertion gives. Code 1 says that the assertion has ended, and code 2 that
/// it was refused.
__attribute__((visibility("default"))) extern NSErrorDomain const RBSAssertionErrorDomain;
/// The key of an error's user info under which the domain of a refused attribute is.
__attribute__((visibility("default"))) extern NSString *const RBSAssertionErrorDomainKey;
/// The domain of the errors of other requests about processes.
__attribute__((visibility("default"))) extern NSErrorDomain const RBSRequestErrorDomain;
/// The domain of the errors of the connection to the service that manages processes.
__attribute__((visibility("default"))) extern NSErrorDomain const RBSServiceErrorDomain;

NS_ASSUME_NONNULL_END
