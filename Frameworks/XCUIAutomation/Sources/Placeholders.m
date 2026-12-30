// Placeholder bodies for what XCUIAutomation's headers here declare; this repository has not written the framework.
// Written by hand, in the form Scripts/scaffold-framework.py gives the frameworks of the SDK.
#import <XCUIAutomation/XCUIAutomation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "XCUIAutomation: %s is not implemented\n", name);
    abort();
}

@implementation XCUIElement
- (BOOL)exists { Stop(__func__); }
- (BOOL)waitForExistenceWithTimeout:(NSTimeInterval)timeout { Stop(__func__); }
- (BOOL)waitForNonExistenceWithTimeout:(NSTimeInterval)timeout { Stop(__func__); }
- (BOOL)isHittable { Stop(__func__); }
- (NSString *)debugDescription { Stop(__func__); }
- (void)typeText:(NSString *)text { Stop(__func__); }
+ (void)performWithKeyModifiers:(XCUIKeyModifierFlags)flags block:(NS_NOESCAPE void (^)(void))block { Stop(__func__); }
- (void)typeKey:(NSString *)key modifierFlags:(XCUIKeyModifierFlags)flags { Stop(__func__); }
@end
