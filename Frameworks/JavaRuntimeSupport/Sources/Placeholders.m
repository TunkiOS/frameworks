// Placeholder bodies for what JavaRuntimeSupport declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <JavaRuntimeSupport/JavaRuntimeSupport.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "JavaRuntimeSupport: %s is not implemented\n", name);
    abort();
}

void JRSAccessibilityUnregisterUniqueIdForUIElement(id element) { Stop(__func__); }
#ifdef __x86_64__
char *JRSCopyCanonicalLanguageForPrimaryLanguage(const char *primaryLanguage) { Stop(__func__); }
#endif
#ifdef __x86_64__
char *JRSCopyOSJavaSupportVersion(void) { Stop(__func__); }
#endif
#ifdef __x86_64__
char *JRSCopyOSName(void) { Stop(__func__); }
#endif
#ifdef __x86_64__
char *JRSCopyOSVersion(void) { Stop(__func__); }
#endif
#ifdef __x86_64__
char *JRSCopyPrimaryLanguage(void) { Stop(__func__); }
#endif
JRSFontRenderingStyle JRSFontAlignStyleForFractionalMeasurement(const JRSFontRenderingStyle style) { Stop(__func__); }
JRSFontRenderingStyle JRSFontAlignStyleForIntegerMeasurement(JRSFontRenderingStyle style) { Stop(__func__); }
CTFontRef JRSFontCreateFallbackFontForCharacters(const CTFontRef font, const UTF16Char *unichars, const CFIndex length) { Stop(__func__); }
CGFloat JRSFontGetAdvancesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const JRSFontRenderingStyle style, const CGGlyph glyphs[], size_t count, CGSize advances[]) { Stop(__func__); }
CGRect JRSFontGetBoundingBoxesForGlyphsAndStyle(const CTFontRef font, const CGAffineTransform *tx, const JRSFontRenderingStyle style, const CGGlyph glyphs[], size_t count, CGRect bboxes[]) { Stop(__func__); }
JRSFontRenderingStyle JRSFontGetRenderingStyleForContext(const CGContextRef context) { Stop(__func__); }
JRSFontRenderingStyle JRSFontGetRenderingStyleForHints(const int fmHint, const int aaHint) { Stop(__func__); }
void JRSFontSetRenderingStyleOnContext(const CGContextRef context, const JRSFontRenderingStyle style) { Stop(__func__); }
bool JRSFontStyleIsAntialiased(const JRSFontRenderingStyle style) { Stop(__func__); }
bool JRSFontStyleUsesFractionalMetrics(const JRSFontRenderingStyle style) { Stop(__func__); }
#ifdef __x86_64__
void JRSSetDefaultLocalization(const char *primaryLanguage) { Stop(__func__); }
#endif
JRSUIControlRef JRSUIControlCreate(Boolean isFlipped) { Stop(__func__); }
void JRSUIControlDraw(JRSUIRendererRef renderer, JRSUIControlRef control, CGContextRef context, CGRect bounds) { Stop(__func__); }
JRSUIPartHit JRSUIControlGetHitPart(JRSUIRendererRef renderer, JRSUIControlRef control, CGRect bounds, CGPoint point) { Stop(__func__); }
CGFloat JRSUIControlGetScrollBarOffsetFor(JRSUIControlRef control, CGRect frame, CGFloat offset, CGFloat visibleAmount, CGFloat extent) { Stop(__func__); }
CGRect JRSUIControlGetScrollBarPartBounds(JRSUIControlRef control, CGRect frame, JRSUIScrollBarPart part) { Stop(__func__); }
void JRSUIControlRelease(JRSUIControlRef control) { Stop(__func__); }
void JRSUIControlSetAlignmentHorizontal(JRSUIControlRef control, JRSUIAlignmentVertical value) { Stop(__func__); }
void JRSUIControlSetAlignmentVertical(JRSUIControlRef control, JRSUIAlignmentHorizontal value) { Stop(__func__); }
void JRSUIControlSetAnimating(JRSUIControlRef control, Boolean value) { Stop(__func__); }
void JRSUIControlSetDirection(JRSUIControlRef control, JRSUIDirection value) { Stop(__func__); }
void JRSUIControlSetOrientation(JRSUIControlRef control, JRSUIOrintation value) { Stop(__func__); }
void JRSUIControlSetPresentationState(JRSUIControlRef control, JRSUIPresentationState value) { Stop(__func__); }
void JRSUIControlSetScrollBarPart(JRSUIControlRef control, JRSUIScrollBarPart value) { Stop(__func__); }
void JRSUIControlSetSegmentPosition(JRSUIControlRef control, JRSUISegmentPosition value) { Stop(__func__); }
void JRSUIControlSetShowArrows(JRSUIControlRef control, Boolean value) { Stop(__func__); }
void JRSUIControlSetSize(JRSUIControlRef control, JRSUISize value) { Stop(__func__); }
void JRSUIControlSetState(JRSUIControlRef control, JRSUIState value) { Stop(__func__); }
void JRSUIControlSetUserInterfaceLayoutDirection(JRSUIControlRef control, JRSUIUserInterfaceLayoutDirection value) { Stop(__func__); }
void JRSUIControlSetValueByKey(JRSUIControlRef control, CFTypeRef key, CFTypeRef value) { Stop(__func__); }
void JRSUIControlSetVariant(JRSUIControlRef control, JRSUIVariant value) { Stop(__func__); }
void JRSUIControlSetWidget(JRSUIControlRef control, JRSUIWidget value) { Stop(__func__); }
void JRSUIControlSetWindowType(JRSUIControlRef control, JRSUIWindowType value) { Stop(__func__); }
Boolean JRSUIControlShouldScrollToClick(void) { Stop(__func__); }
CFTypeRef JRSUIGetKey(JRSUIKey value) { Stop(__func__); }
JRSUIRendererRef JRSUIRendererCreate(void) { Stop(__func__); }
void JRSUIRendererRelease(JRSUIRendererRef renderer) { Stop(__func__); }

@implementation JRSAppKitAWT
+ (id<NSApplicationDelegate>)awtAppDelegate { Stop(__func__); }
+ (void)registerAWTAppWithOptions:(NSDictionary *)options { Stop(__func__); }
+ (BOOL)markAppIsDaemon { Stop(__func__); }
@end

@implementation JRSDrag
+ (NSDragOperation)currentAllowableActions { Stop(__func__); }
+ (NSUInteger)currentModifiers { Stop(__func__); }
@end

@implementation JRSInputMethodController
+ (JRSInputMethodController *)controller { Stop(__func__); }
- (NSArray *)availableInputMethodLocales { Stop(__func__); }
- (NSString *)currentInputMethodName { Stop(__func__); }
- (NSString *)currentInputMethodLocale { Stop(__func__); }
- (void)setCurrentInputMethodForLocale:(NSString *)theLocale { Stop(__func__); }
@end

@implementation JRSRenderServer
+ (mach_port_t)startRenderServer { Stop(__func__); }
+ (NSString *)sendRenderServer:(mach_port_t)serverPort { Stop(__func__); }
+ (mach_port_t)recieveRenderServer:(NSString *)serverName { Stop(__func__); }
@end

#ifdef __x86_64__
@implementation JRSSecurity
+ (JRSSecurityExecutionPolicy)executionPolicyForExecutableCodeSignatureEvaluation:(JRSSecurityExecutableCodeSignatureEvaluation)evaluation { Stop(__func__); }
@end
#endif

@implementation JRSSymbolicator
+ (JRSSymbolicator *)symbolicatorForPid:(pid_t)pid { Stop(__func__); }
- (uint64_t)addressForSymbol:(NSString *)symbolName { Stop(__func__); }
@end

@implementation CALayer (JavaRuntimeSupportPlaceholders)
- (NSObject<JRSRemoteLayer> *)createRemoteLayerBoundTo:(mach_port_t)serverPort { Stop(__func__); }
- (void)hostRemoteLayer:(uint32_t)layerID { Stop(__func__); }
@end

@implementation NSCursor (JavaRuntimeSupportPlaceholders)
+ (NSCursor *)javaBusyButClickableCursor { Stop(__func__); }
+ (NSCursor *)javaResizeNECursor { Stop(__func__); }
+ (NSCursor *)javaResizeNWCursor { Stop(__func__); }
+ (NSCursor *)javaResizeSECursor { Stop(__func__); }
+ (NSCursor *)javaResizeSWCursor { Stop(__func__); }
+ (NSCursor *)javaMoveCursor { Stop(__func__); }
+ (void)javaSetAllowsCursorSetInBackground:(BOOL)allows { Stop(__func__); }
@end

@implementation NSEvent (JavaRuntimeSupportPlaceholders)
- (unichar)deadKeyCharacter { Stop(__func__); }
- (BOOL)willBeHandledByComplexInputMethod { Stop(__func__); }
@end

@implementation NSMenu (JavaRuntimeSupportPlaceholders)
+ (NSMenu *)javaMenuWithTitle:(NSString *)title { Stop(__func__); }
- (void)setJavaMenuDelegate:(id<JRSMenuDelegate>)delegate { Stop(__func__); }
- (BOOL)isJavaMenu { Stop(__func__); }
@end

@implementation NSWindow (JavaRuntimeSupportPlaceholders)
- (void)javaAddToOrderingGroup:(NSWindow *)ownedWindow { Stop(__func__); }
- (void)javaRemoveFromOrderingGroup:(NSWindow *)ownedWindow { Stop(__func__); }
@end
