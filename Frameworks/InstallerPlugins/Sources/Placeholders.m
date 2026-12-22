// Placeholder bodies for what InstallerPlugins declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <InstallerPlugins/InstallerPlugins.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "InstallerPlugins: %s is not implemented\n", name);
    abort();
}


@implementation InstallerPane
- (NSView *)contentView { Stop(__func__); }
- (void)setContentView:(NSView *)value { Stop(__func__); }
- (NSView *)initialKeyView { Stop(__func__); }
- (void)setInitialKeyView:(NSView *)value { Stop(__func__); }
- (NSView *)firstKeyView { Stop(__func__); }
- (void)setFirstKeyView:(NSView *)value { Stop(__func__); }
- (NSView *)lastKeyView { Stop(__func__); }
- (void)setLastKeyView:(NSView *)value { Stop(__func__); }
- (InstallerPane *)nextPane { Stop(__func__); }
- (void)setNextPane:(InstallerPane *)value { Stop(__func__); }
- (instancetype)initWithSection:(id)parent { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (InstallerSection *)section { Stop(__func__); }
- (void)willEnterPane:(InstallerSectionDirection)dir { Stop(__func__); }
- (void)didEnterPane:(InstallerSectionDirection)dir { Stop(__func__); }
- (BOOL)shouldExitPane:(InstallerSectionDirection)dir { Stop(__func__); }
- (void)willExitPane:(InstallerSectionDirection)dir { Stop(__func__); }
- (void)didExitPane:(InstallerSectionDirection)dir { Stop(__func__); }
- (BOOL)nextEnabled { Stop(__func__); }
- (void)setNextEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)previousEnabled { Stop(__func__); }
- (void)setPreviousEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)gotoNextPane { Stop(__func__); }
- (BOOL)gotoPreviousPane { Stop(__func__); }
@end

@implementation InstallerSection
- (NSBundle *)bundle { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (InstallerPane *)firstPane { Stop(__func__); }
- (BOOL)shouldLoad { Stop(__func__); }
- (void)willLoadMainNib { Stop(__func__); }
- (void)didLoadMainNib { Stop(__func__); }
- (NSMutableDictionary *)sharedDictionary { Stop(__func__); }
- (InstallerState *)installerState { Stop(__func__); }
- (InstallerPane *)activePane { Stop(__func__); }
- (BOOL)gotoPane:(InstallerPane *)pane { Stop(__func__); }
@end

@implementation InstallerState
- (BOOL)licenseAgreed { Stop(__func__); }
- (NSString *)licenseAgreedLanguage { Stop(__func__); }
- (NSString *)targetVolumePath { Stop(__func__); }
- (NSString *)targetPath { Stop(__func__); }
- (NSArray *)choiceDictionaries { Stop(__func__); }
- (NSDictionary *)choiceDictionaryForIdentifier:(NSString *)choiceIdentifier { Stop(__func__); }
- (BOOL)installStarted { Stop(__func__); }
- (BOOL)installSucceeded { Stop(__func__); }
@end
