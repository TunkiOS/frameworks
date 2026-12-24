// Written for this project: Apple publishes no header for this framework. The names are in the SDK's list of exports, and the
// values are those read on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of the push service that programs under development use.
__attribute__((visibility("default"))) extern NSString *const APSEnvironmentDevelopment;
/// The name of the push service that released programs use.
__attribute__((visibility("default"))) extern NSString *const APSEnvironmentProduction;
/// The name of the push service that demonstrations use.
__attribute__((visibility("default"))) extern NSString *const APSEnvironmentDemo;

NS_ASSUME_NONNULL_END
