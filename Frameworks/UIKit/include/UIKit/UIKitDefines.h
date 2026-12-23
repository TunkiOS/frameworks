#import <Foundation/Foundation.h>

// Macros older headers and programs use. The availability ones mark nothing:
// availability is written with API_AVAILABLE and API_UNAVAILABLE instead.

/// Marks a class that may not be subclassed.
#define UIKIT_FINAL __attribute__((objc_subclassing_restricted))
/// Says that the framework holds the string drawing and text attribute symbols.
#define UIKIT_HAS_UIFOUNDATION_SYMBOLS 1
/// Gives the declaration for Swift, as it is.
#define UIKIT_SWIFT_FORWARD_DECLARE(DECLARATION) DECLARATION

#define UIKIT_AVAILABLE_IOS_ONLY(vers)
#define UIKIT_AVAILABLE_TVOS_ONLY(vers)
#define UIKIT_AVAILABLE_WATCHOS_ONLY(vers)
#define UIKIT_AVAILABLE_IOS_TVOS(_ios, _tvos)
#define UIKIT_AVAILABLE_IOS_WATCHOS_TVOS(_ios, _watchos, _tvos)
#define UIKIT_CLASS_AVAILABLE_IOS_ONLY(vers)
#define UIKIT_CLASS_AVAILABLE_TVOS_ONLY(vers)
#define UIKIT_CLASS_AVAILABLE_WATCHOS_ONLY(vers)
#define UIKIT_CLASS_AVAILABLE_IOS_TVOS(_ios, _tvos)
#define UIKIT_CLASS_AVAILABLE_IOS_WATCHOS_TVOS(_ios, _watchos, _tvos)
