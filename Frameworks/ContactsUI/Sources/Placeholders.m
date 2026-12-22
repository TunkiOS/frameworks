// Placeholder bodies for what ContactsUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ContactsUI/ContactsUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ContactsUI: %s is not implemented\n", name);
    abort();
}


@implementation CNContactPicker
- (NSArray<NSString *> *)displayedKeys { Stop(__func__); }
- (void)setDisplayedKeys:(NSArray<NSString *> *)value { Stop(__func__); }
- (id<CNContactPickerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<CNContactPickerDelegate>)value { Stop(__func__); }
- (void)showRelativeToRect:(NSRect)positioningRect ofView:(nonnull NSView *)positioningView preferredEdge:(NSRectEdge)preferredEdge { Stop(__func__); }
- (void)close { Stop(__func__); }
@end

@implementation CNContactViewController
+ (nonnull id<CNKeyDescriptor>)descriptorForRequiredKeys { Stop(__func__); }
- (CNContact *)contact { Stop(__func__); }
- (void)setContact:(CNContact *)value { Stop(__func__); }
@end
