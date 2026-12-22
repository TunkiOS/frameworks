// Placeholder bodies for what QuartzComposer declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QuartzComposer/QuartzComposer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QuartzComposer: %s is not implemented\n", name);
    abort();
}


@implementation QCComposition
+ (QCComposition *)compositionWithFile:(NSString *)path { Stop(__func__); }
+ (QCComposition *)compositionWithData:(NSData *)data { Stop(__func__); }
- (NSArray *)protocols { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)inputKeys { Stop(__func__); }
- (NSArray *)outputKeys { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation QCCompositionLayer
+ (QCCompositionLayer *)compositionLayerWithFile:(NSString *)path { Stop(__func__); }
+ (QCCompositionLayer *)compositionLayerWithComposition:(QCComposition *)composition { Stop(__func__); }
- (id)initWithFile:(NSString *)path { Stop(__func__); }
- (id)initWithComposition:(QCComposition *)composition { Stop(__func__); }
- (QCComposition *)composition { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)inputKeys { Stop(__func__); }
- (NSArray *)outputKeys { Stop(__func__); }
- (BOOL)setValue:(id)value forInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key ofType:(NSString *)type { Stop(__func__); }
- (id)propertyListFromInputValues { Stop(__func__); }
- (void)setInputValuesWithPropertyList:(id)plist { Stop(__func__); }
- (NSMutableDictionary *)userInfo { Stop(__func__); }
@end

@implementation QCCompositionParameterView
- (void)setCompositionRenderer:(id<QCCompositionRenderer>)renderer { Stop(__func__); }
- (id<QCCompositionRenderer>)compositionRenderer { Stop(__func__); }
- (BOOL)hasParameters { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)color { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setDrawsBackground:(BOOL)flag { Stop(__func__); }
- (BOOL)drawsBackground { Stop(__func__); }
- (void)setDelegate:(id)delegate { Stop(__func__); }
- (id)delegate { Stop(__func__); }
@end

@implementation QCCompositionPickerPanel
+ (QCCompositionPickerPanel *)sharedCompositionPickerPanel { Stop(__func__); }
- (QCCompositionPickerView *)compositionPickerView { Stop(__func__); }
@end

@implementation QCCompositionPickerView
- (void)setCompositionsFromRepositoryWithProtocol:(NSString *)protocol andAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)compositions { Stop(__func__); }
- (void)setDelegate:(id)delegate { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (void)setShowsCompositionNames:(BOOL)flag { Stop(__func__); }
- (BOOL)showsCompositionNames { Stop(__func__); }
- (void)setAllowsEmptySelection:(BOOL)flag { Stop(__func__); }
- (BOOL)allowsEmptySelection { Stop(__func__); }
- (void)setCompositionAspectRatio:(NSSize)ratio { Stop(__func__); }
- (NSSize)compositionAspectRatio { Stop(__func__); }
- (void)setDefaultValue:(id)value forInputKey:(NSString *)key { Stop(__func__); }
- (void)resetDefaultInputValues { Stop(__func__); }
- (void)setSelectedComposition:(QCComposition *)composition { Stop(__func__); }
- (QCComposition *)selectedComposition { Stop(__func__); }
- (void)startAnimation:(id)sender { Stop(__func__); }
- (void)stopAnimation:(id)sender { Stop(__func__); }
- (BOOL)isAnimating { Stop(__func__); }
- (void)setMaxAnimationFrameRate:(float)maxFPS { Stop(__func__); }
- (float)maxAnimationFrameRate { Stop(__func__); }
- (void)setBackgroundColor:(NSColor *)color { Stop(__func__); }
- (NSColor *)backgroundColor { Stop(__func__); }
- (void)setDrawsBackground:(BOOL)flag { Stop(__func__); }
- (BOOL)drawsBackground { Stop(__func__); }
- (NSUInteger)numberOfColumns { Stop(__func__); }
- (void)setNumberOfColumns:(NSUInteger)columns { Stop(__func__); }
- (NSUInteger)numberOfRows { Stop(__func__); }
- (void)setNumberOfRows:(NSUInteger)rows { Stop(__func__); }
@end

@implementation QCCompositionRepository
+ (QCCompositionRepository *)sharedCompositionRepository { Stop(__func__); }
- (QCComposition *)compositionWithIdentifier:(NSString *)identifier { Stop(__func__); }
- (NSArray *)compositionsWithProtocols:(NSArray *)protocols andAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)allCompositions { Stop(__func__); }
@end

@implementation QCPatchController
@end

@implementation QCPlugIn
+ (NSDictionary *)attributes { Stop(__func__); }
+ (NSDictionary *)attributesForPropertyPortWithKey:(NSString *)key { Stop(__func__); }
+ (NSArray *)sortedPropertyPortKeys { Stop(__func__); }
+ (QCPlugInExecutionMode)executionMode { Stop(__func__); }
+ (QCPlugInTimeMode)timeMode { Stop(__func__); }
+ (NSArray *)plugInKeys { Stop(__func__); }
- (BOOL)startExecution:(id<QCPlugInContext>)context { Stop(__func__); }
- (void)enableExecution:(id<QCPlugInContext>)context { Stop(__func__); }
- (NSTimeInterval)executionTimeForContext:(id<QCPlugInContext>)context atTime:(NSTimeInterval)time withArguments:(NSDictionary *)arguments { Stop(__func__); }
- (BOOL)execute:(id<QCPlugInContext>)context atTime:(NSTimeInterval)time withArguments:(NSDictionary *)arguments { Stop(__func__); }
- (void)disableExecution:(id<QCPlugInContext>)context { Stop(__func__); }
- (void)stopExecution:(id<QCPlugInContext>)context { Stop(__func__); }
- (id)serializedValueForKey:(NSString *)key { Stop(__func__); }
- (void)setSerializedValue:(id)serializedValue forKey:(NSString *)key { Stop(__func__); }
- (BOOL)didValueForInputKeyChange:(NSString *)key { Stop(__func__); }
- (id)valueForInputKey:(NSString *)key { Stop(__func__); }
- (BOOL)setValue:(id)value forOutputKey:(NSString *)key { Stop(__func__); }
- (void)addInputPortWithType:(NSString *)type forKey:(NSString *)key withAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (void)removeInputPortForKey:(NSString *)key { Stop(__func__); }
- (void)addOutputPortWithType:(NSString *)type forKey:(NSString *)key withAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (void)removeOutputPortForKey:(NSString *)key { Stop(__func__); }
+ (BOOL)loadPlugInAtPath:(NSString *)path { Stop(__func__); }
+ (void)registerPlugInClass:(Class)aClass { Stop(__func__); }
- (QCPlugInViewController *)createViewController { Stop(__func__); }
@end

@implementation QCPlugInViewController
- (id)initWithPlugIn:(QCPlugIn *)plugIn viewNibName:(NSString *)name { Stop(__func__); }
- (QCPlugIn *)plugIn { Stop(__func__); }
@end

@implementation QCRenderer
- (id)initWithComposition:(QCComposition *)composition colorSpace:(CGColorSpaceRef)colorSpace { Stop(__func__); }
- (id)initWithCGLContext:(CGLContextObj)context pixelFormat:(CGLPixelFormatObj)format colorSpace:(CGColorSpaceRef)colorSpace composition:(QCComposition *)composition { Stop(__func__); }
- (id)initOffScreenWithSize:(NSSize)size colorSpace:(CGColorSpaceRef)colorSpace composition:(QCComposition *)composition { Stop(__func__); }
- (id)initWithOpenGLContext:(NSOpenGLContext *)context pixelFormat:(NSOpenGLPixelFormat *)format file:(NSString *)path { Stop(__func__); }
- (BOOL)renderAtTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments { Stop(__func__); }
- (NSTimeInterval)renderingTimeForTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments { Stop(__func__); }
- (QCComposition *)composition { Stop(__func__); }
- (NSImage *)snapshotImage { Stop(__func__); }
- (id)createSnapshotImageOfType:(NSString *)type { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)inputKeys { Stop(__func__); }
- (NSArray *)outputKeys { Stop(__func__); }
- (BOOL)setValue:(id)value forInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key ofType:(NSString *)type { Stop(__func__); }
- (id)propertyListFromInputValues { Stop(__func__); }
- (void)setInputValuesWithPropertyList:(id)plist { Stop(__func__); }
- (NSMutableDictionary *)userInfo { Stop(__func__); }
@end

@implementation QCView
- (BOOL)loadCompositionFromFile:(NSString *)path { Stop(__func__); }
- (BOOL)loadComposition:(QCComposition *)composition { Stop(__func__); }
- (QCComposition *)loadedComposition { Stop(__func__); }
- (void)unloadComposition { Stop(__func__); }
- (void)setAutostartsRendering:(BOOL)flag { Stop(__func__); }
- (BOOL)autostartsRendering { Stop(__func__); }
- (void)setEraseColor:(NSColor *)color { Stop(__func__); }
- (NSColor *)eraseColor { Stop(__func__); }
- (void)setEventForwardingMask:(NSUInteger)mask { Stop(__func__); }
- (NSUInteger)eventForwardingMask { Stop(__func__); }
- (void)setMaxRenderingFrameRate:(float)maxFPS { Stop(__func__); }
- (float)maxRenderingFrameRate { Stop(__func__); }
- (void)erase { Stop(__func__); }
- (BOOL)startRendering { Stop(__func__); }
- (BOOL)renderAtTime:(NSTimeInterval)time arguments:(NSDictionary *)arguments { Stop(__func__); }
- (void)pauseRendering { Stop(__func__); }
- (BOOL)isPausedRendering { Stop(__func__); }
- (void)resumeRendering { Stop(__func__); }
- (void)stopRendering { Stop(__func__); }
- (BOOL)isRendering { Stop(__func__); }
- (NSImage *)snapshotImage { Stop(__func__); }
- (id)createSnapshotImageOfType:(NSString *)type { Stop(__func__); }
- (NSOpenGLContext *)openGLContext { Stop(__func__); }
- (NSOpenGLPixelFormat *)openGLPixelFormat { Stop(__func__); }
- (void)start:(id)sender { Stop(__func__); }
- (void)stop:(id)sender { Stop(__func__); }
- (void)play:(id)sender { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (NSArray *)inputKeys { Stop(__func__); }
- (NSArray *)outputKeys { Stop(__func__); }
- (BOOL)setValue:(id)value forInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForInputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key { Stop(__func__); }
- (id)valueForOutputKey:(NSString *)key ofType:(NSString *)type { Stop(__func__); }
- (id)propertyListFromInputValues { Stop(__func__); }
- (void)setInputValuesWithPropertyList:(id)plist { Stop(__func__); }
- (NSMutableDictionary *)userInfo { Stop(__func__); }
@end

@implementation NSObject (QuartzComposerPlaceholders)
- (BOOL)compositionParameterView:(QCCompositionParameterView *)parameterView shouldDisplayParameterWithKey:(NSString *)portKey attributes:(NSDictionary *)portAttributes { Stop(__func__); }
- (void)compositionParameterView:(QCCompositionParameterView *)parameterView didChangeParameterWithKey:(NSString *)portKey { Stop(__func__); }
- (void)compositionPickerView:(QCCompositionPickerView *)pickerView didSelectComposition:(QCComposition *)composition { Stop(__func__); }
- (void)compositionPickerViewDidStartAnimating:(QCCompositionPickerView *)pickerView { Stop(__func__); }
- (void)compositionPickerViewWillStopAnimating:(QCCompositionPickerView *)pickerView { Stop(__func__); }
@end
