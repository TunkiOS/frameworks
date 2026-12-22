#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRTrack.h>
#import <DiscRecording/DRMSF.h>
#import <DiscRecording/DRFolder.h>
#import <AvailabilityMacros.h>

@interface DRTrack(AudioContentCreation)
+ (DRTrack *)trackForAudioOfLength:(DRMSF *)length producer:(id)producer;
+ (DRTrack *)trackForAudioFile:(NSString *)path;
@end

@interface DRTrack(DataContentCreation)
+ (DRTrack *)trackForRootFolder:(DRFolder *)rootFolder;
@end
