#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineCore/BEMacros.h>

@class AVAudioSession;
@class AVAudioSessionPortDescription;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos)
@interface BEAudioSession : NSObject
- (nonnull instancetype)initWithAudioSession:(nonnull AVAudioSession *)audioSession;
@property (readonly, nullable) NSArray<AVAudioSessionPortDescription *> *availableOutputs;
- (BOOL)setPreferredOutput:(nullable AVAudioSessionPortDescription *)outPort error:(NSError * _Nullable * _Nullable)outError;
@property (readonly, nullable) AVAudioSessionPortDescription *preferredOutput;
@end

#ifdef __cplusplus
}
#endif
