// The constants ReplayKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <ReplayKit/ReplayKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Nonnull RPApplicationInfoBundleIdentifierKey = @"RPApplicationInfoBundleIdentifier";
NSErrorDomain _Nonnull const RPRecordingErrorDomain = @"com.apple.ReplayKit.RPRecordingErrorDomain";
NSString *const _Nonnull RPVideoSampleOrientationKey = @"RPSampleBufferVideoOrientation";
NSErrorDomain _Nonnull const SCStreamErrorDomain = @"com.apple.ScreenCaptureKit.SCStreamErrorDomain";
