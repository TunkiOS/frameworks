#import <Foundation/Foundation.h>
#import <CoreImage/CoreImageDefines.h>

#if TARGET_OS_OSX

NS_ASSUME_NONNULL_BEGIN

/// Loads image units, bundles of filters. Nothing is loaded by this
/// implementation: the methods return without effect and no filters are added.
@interface CIPlugIn : NSObject

/// Loads the image units in the system's, the computer's and the user's Image Units folders; loads none.
+ (void)loadAllPlugIns NS_DEPRECATED_MAC(10_4, 10_15);
/// Loads the image units that hold no executable code; loads none.
+ (void)loadNonExecutablePlugIns;
/// Loads the image unit at a URL; loads none.
+ (void)loadPlugIn:(NSURL *)url allowNonExecutable:(BOOL)allowNonExecutable NS_DEPRECATED_MAC(10_4, 10_7);
/// Loads the image unit at a URL, with or without its executable code; loads none.
+ (void)loadPlugIn:(NSURL *)url allowExecutableCode:(BOOL)allowExecutableCode NS_DEPRECATED_MAC(10_7, 10_15);
/// Loads the image unit at a URL if it holds no executable code; loads none.
+ (void)loadNonExecutablePlugIn:(NSURL *)url NS_AVAILABLE_MAC(10_15);

@end

NS_ASSUME_NONNULL_END

#endif
