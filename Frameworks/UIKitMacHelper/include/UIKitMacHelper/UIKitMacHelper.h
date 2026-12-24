// Written for this project: Apple publishes no header for this framework. The names are in the SDK's list of exports, and the
// types are those that calls agree with on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

/// The scale at which the user's defaults say that an iPad program is drawn on a Mac, under the key `iOSMacScaleFactor`, as a
/// number with a fraction. Nil if the defaults have no number or text there; text that isn't a number gives 0.
__attribute__((visibility("default"))) extern NSNumber *_Nullable UINSDefaultsScaleFactor(void);
/// Whether the user's defaults say that a program takes the Mac's idiom, under the key `UIUserInterfaceIdiomMac`, as a Boolean
/// number. Nil if the defaults have no number or text there.
__attribute__((visibility("default"))) extern NSNumber *_Nullable UINSDefaultsUserInterfaceIdiomMac(void);

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END
