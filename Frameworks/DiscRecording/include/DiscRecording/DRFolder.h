#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <DiscRecording/DRFSObject.h>

@interface DRFolder : DRFSObject
+ (DRFolder *)folderWithPath:(NSString *)path;
- (id)initWithPath:(NSString *)path;
@end

@interface DRFolder(VirtualFolders)
+ (DRFolder *)virtualFolderWithName:(NSString *)name;
- (id)initWithName:(NSString *)name;
- (void)makeVirtual;
- (void)addChild:(DRFSObject *)child;
- (void)removeChild:(DRFSObject *)child;
- (NSUInteger)count;
- (NSArray *)children;
@end
