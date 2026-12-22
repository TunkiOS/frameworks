// Placeholder bodies for what Automator declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Automator/Automator.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"OSAKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Automator: %s is not implemented\n", name);
    abort();
}


@implementation AMAction
- (nullable instancetype)initWithDefinition:(NSDictionary<NSString *,id> * _Nullable)dict fromArchive:(BOOL)archived { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (BOOL)ignoresInput { Stop(__func__); }
- (NSString *)selectedInputType { Stop(__func__); }
- (void)setSelectedInputType:(NSString *)value { Stop(__func__); }
- (NSString *)selectedOutputType { Stop(__func__); }
- (void)setSelectedOutputType:(NSString *)value { Stop(__func__); }
- (CGFloat)progressValue { Stop(__func__); }
- (void)setProgressValue:(CGFloat)value { Stop(__func__); }
- (nullable id)runWithInput:(nullable id)input fromAction:(nullable AMAction *)anAction error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable id)runWithInput:(nullable id)input error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)runAsynchronouslyWithInput:(nullable id)input { Stop(__func__); }
- (void)willFinishRunning { Stop(__func__); }
- (void)didFinishRunningWithError:(nullable NSDictionary<NSString *,id> *)errorInfo { Stop(__func__); }
- (void)finishRunningWithError:(nullable NSError *)error { Stop(__func__); }
- (id)output { Stop(__func__); }
- (void)setOutput:(id)value { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (void)writeToDictionary:(nonnull NSMutableDictionary<NSString *,id> *)dictionary { Stop(__func__); }
- (void)opened { Stop(__func__); }
- (void)activated { Stop(__func__); }
- (void)closed { Stop(__func__); }
- (void)updateParameters { Stop(__func__); }
- (void)parametersUpdated { Stop(__func__); }
- (void)logMessageWithLevel:(AMLogLevel)level format:(nonnull NSString *)format, ... { Stop(__func__); }
- (BOOL)isStopped { Stop(__func__); }
@end

@implementation AMAppleScriptAction
- (OSAScript *)script { Stop(__func__); }
- (void)setScript:(OSAScript *)value { Stop(__func__); }
@end

@implementation AMBundleAction
- (void)awakeFromBundle { Stop(__func__); }
- (BOOL)hasView { Stop(__func__); }
- (NSView *)view { Stop(__func__); }
- (NSBundle *)bundle { Stop(__func__); }
- (NSMutableDictionary<NSString *,id> *)parameters { Stop(__func__); }
- (void)setParameters:(NSMutableDictionary<NSString *,id> *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AMShellScriptAction
- (BOOL)remapLineEndings { Stop(__func__); }
- (NSString *)inputFieldSeparator { Stop(__func__); }
- (NSString *)outputFieldSeparator { Stop(__func__); }
@end

@implementation AMWorkflow
+ (nullable id)runWorkflowAtURL:(nonnull NSURL *)fileURL withInput:(nullable id)input error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)setValue:(nullable id)value forVariableWithName:(nonnull NSString *)variableName { Stop(__func__); }
- (nullable id)valueForVariableWithName:(nonnull NSString *)variableName { Stop(__func__); }
- (void)addAction:(nonnull AMAction *)action { Stop(__func__); }
- (void)removeAction:(nonnull AMAction *)action { Stop(__func__); }
- (void)insertAction:(nonnull AMAction *)action atIndex:(NSUInteger)index { Stop(__func__); }
- (void)moveActionAtIndex:(NSUInteger)startIndex toIndex:(NSUInteger)endIndex { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
- (NSArray<__kindof AMAction *> *)actions { Stop(__func__); }
- (id)input { Stop(__func__); }
- (void)setInput:(id)value { Stop(__func__); }
- (id)output { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation AMWorkflowController
- (AMWorkflow *)workflow { Stop(__func__); }
- (void)setWorkflow:(AMWorkflow *)value { Stop(__func__); }
- (AMWorkflowView *)workflowView { Stop(__func__); }
- (void)setWorkflowView:(AMWorkflowView *)value { Stop(__func__); }
- (id<AMWorkflowControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<AMWorkflowControllerDelegate>)value { Stop(__func__); }
- (BOOL)canRun { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (BOOL)isPaused { Stop(__func__); }
- (void)run:(nonnull id)sender { Stop(__func__); }
- (void)stop:(nonnull id)sender { Stop(__func__); }
- (void)pause:(nonnull id)sender { Stop(__func__); }
- (void)step:(nonnull id)sender { Stop(__func__); }
- (void)reset:(nonnull id)sender { Stop(__func__); }
@end

@implementation AMWorkflowView
- (BOOL)isEditable { Stop(__func__); }
- (void)setEditable:(BOOL)value { Stop(__func__); }
- (AMWorkflowController *)workflowController { Stop(__func__); }
- (void)setWorkflowController:(AMWorkflowController *)value { Stop(__func__); }
@end

@implementation AMWorkspace
+ (AMWorkspace *)sharedWorkspace { Stop(__func__); }
- (id)runWorkflowAtPath:(NSString *)path withInput:(id)input error:(NSError * *)error { Stop(__func__); }
@end
