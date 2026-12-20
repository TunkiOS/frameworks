#import <Foundation/Foundation.h>
#import <TargetConditionals.h>

/*
 * Availability markers for this framework's declarations. On macOS they are
 * the usual macOS availability attributes. On other systems they vanish, so
 * that a build of the framework for those systems (used to test and package
 * it) does not mark its own declarations unavailable.
 */
#if TARGET_OS_OSX
#define CW_AVAILABLE(version) NS_AVAILABLE_MAC(version)
#define CW_CLASS_AVAILABLE(version) NS_CLASS_AVAILABLE_MAC(version)
#define CW_ENUM_AVAILABLE(version) NS_ENUM_AVAILABLE_MAC(version)
#define CW_ENUM_DEPRECATED(introduced, deprecated) NS_ENUM_DEPRECATED_MAC(introduced, deprecated)
#define CW_DEPRECATED(introduced, deprecated) NS_DEPRECATED_MAC(introduced, deprecated)
#define CW_DEPRECATED_MSG(introduced, deprecated, message) NS_DEPRECATED_MAC(introduced, deprecated, message)
#else
#define CW_AVAILABLE(version)
#define CW_CLASS_AVAILABLE(version)
#define CW_ENUM_AVAILABLE(version)
#define CW_ENUM_DEPRECATED(introduced, deprecated)
#define CW_DEPRECATED(introduced, deprecated)
#define CW_DEPRECATED_MSG(introduced, deprecated, message)
#endif
