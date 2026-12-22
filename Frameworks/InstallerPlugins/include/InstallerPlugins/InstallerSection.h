#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <InstallerPlugins/InstallerPane.h>

@class InstallerState;

#ifdef __cplusplus
extern "C" {
#endif

struct InstallerSection_Private;
typedef struct InstallerSection_Private InstallerSection_Private;

@interface InstallerSection : NSObject {
@private
    InstallerPane *firstPane;
    InstallerSection_Private *_private;
}
@property (readonly, atomic, strong) NSBundle *bundle;
@property (readonly, atomic, strong) NSString *title;
@property (readonly, atomic, strong) InstallerPane *firstPane;
@property (readonly, atomic) BOOL shouldLoad;
- (void)willLoadMainNib;
- (void)didLoadMainNib;
- (NSMutableDictionary *)sharedDictionary;
@property (readonly, atomic, strong) InstallerState *installerState;
@property (readonly, atomic, strong) InstallerPane *activePane;
- (BOOL)gotoPane:(InstallerPane *)pane;
@end

#ifdef __cplusplus
}
#endif
