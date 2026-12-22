#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const InstallerState_Choice_Identifier;
extern NSString *const InstallerState_Choice_Installed;
extern NSString *const InstallerState_Choice_CustomLocation;
struct InstallerState_Private;
typedef struct InstallerState_Private InstallerState_Private;

@interface InstallerState : NSObject {
@private
    InstallerState_Private *_private;
}
@property (readonly, atomic) BOOL licenseAgreed;
@property (readonly, atomic, strong) NSString *licenseAgreedLanguage;
@property (readonly, atomic, strong) NSString *targetVolumePath;
@property (readonly, atomic, strong) NSString *targetPath;
@property (readonly, atomic, strong) NSArray *choiceDictionaries;
- (NSDictionary *)choiceDictionaryForIdentifier:(NSString *)choiceIdentifier;
@property (readonly, atomic) BOOL installStarted;
@property (readonly, atomic) BOOL installSucceeded;
@end

#ifdef __cplusplus
}
#endif
