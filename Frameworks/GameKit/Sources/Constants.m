// The constants GameKit exports, with the values the installed library holds.
#import <GameKit/GameKit.h>

// The frameworks the headers build on.
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
#else
__asm__(".linker_option \"-framework\", \"UIKit\"");
#endif
__asm__(".linker_option \"-framework\", \"Contacts\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"GameController\"");
__asm__(".linker_option \"-framework\", \"GameplayKit\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"MetalKit\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"SceneKit\"");
__asm__(".linker_option \"-framework\", \"SpriteKit\"");

NSString * _Nonnull GKErrorDomain = @"GKErrorDomain";
NSTimeInterval GKExchangeTimeoutDefault = 604800;
NSTimeInterval GKExchangeTimeoutNone = 0;
NSString *GKGameSessionErrorDomain = @"GKGameSessionErrorDomain";
NSNotificationName _Nonnull GKPlayerAuthenticationDidChangeNotificationName = @"GKPlayerAuthenticationDidChangeNotificationName";
NSNotificationName _Nonnull GKPlayerDidChangeNotificationName = @"GKPlayerDidChangeNotificationName";
NSString *const GKPlayerIDNoLongerAvailable = @"playerID is no longer available";
NSString *const _Nonnull GKSessionErrorDomain = @"com.apple.gamekit.GKSessionErrorDomain";
NSTimeInterval GKTurnTimeoutDefault = 604800;
NSTimeInterval GKTurnTimeoutNone = 0;
NSString *const GKVoiceChatServiceErrorDomain = @"GKVoiceChatServiceErrorDomain";
