// Placeholder bodies for what OSAKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OSAKit/OSAKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OSAKit: %s is not implemented\n", name);
    abort();
}


@implementation OSALanguage
+ (nonnull NSArray<OSALanguage *> *)availableLanguages { Stop(__func__); }
+ (nullable OSALanguage *)languageForName:(nonnull NSString *)name { Stop(__func__); }
+ (nullable OSALanguage *)languageForScriptDataDescriptor:(nonnull NSAppleEventDescriptor *)descriptor { Stop(__func__); }
+ (nullable OSALanguage *)defaultLanguage { Stop(__func__); }
+ (void)setDefaultLanguage:(nonnull OSALanguage *)defaultLanguage { Stop(__func__); }
- (nonnull instancetype)initWithComponent:(nonnull Component)component { Stop(__func__); }
- (nonnull OSALanguageInstance *)sharedLanguageInstance { Stop(__func__); }
- (ComponentInstance)componentInstance { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)info { Stop(__func__); }
- (NSString *)version { Stop(__func__); }
- (OSType)type { Stop(__func__); }
- (OSType)subType { Stop(__func__); }
- (OSType)manufacturer { Stop(__func__); }
- (OSALanguageFeatures)features { Stop(__func__); }
- (BOOL)isThreadSafe { Stop(__func__); }
@end

@implementation OSALanguageInstance
+ (nonnull instancetype)languageInstanceWithLanguage:(nonnull OSALanguage *)language { Stop(__func__); }
- (nonnull instancetype)initWithLanguage:(nonnull OSALanguage *)language { Stop(__func__); }
- (OSALanguage *)language { Stop(__func__); }
- (ComponentInstance)componentInstance { Stop(__func__); }
- (NSAppleEventDescriptor *)defaultTarget { Stop(__func__); }
- (void)setDefaultTarget:(NSAppleEventDescriptor *)value { Stop(__func__); }
- (nullable NSAttributedString *)richTextFromDescriptor:(nonnull NSAppleEventDescriptor *)descriptor { Stop(__func__); }
@end

@implementation OSAScript
+ (nullable NSAppleEventDescriptor *)scriptDataDescriptorWithContentsOfURL:(nonnull NSURL *)url { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull NSString *)source { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull NSString *)source language:(nullable OSALanguage *)language { Stop(__func__); }
- (nonnull instancetype)initWithSource:(nonnull NSString *)source fromURL:(nullable NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nonnull id)initWithContentsOfURL:(nonnull NSURL *)url language:(nonnull OSALanguage *)language error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nonnull id)initWithCompiledData:(nonnull NSData *)data error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable instancetype)initWithCompiledData:(nonnull NSData *)data fromURL:(nullable NSURL *)url usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable instancetype)initWithScriptDataDescriptor:(nonnull NSAppleEventDescriptor *)data fromURL:(nullable NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (NSString *)source { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (OSALanguage *)language { Stop(__func__); }
- (void)setLanguage:(OSALanguage *)value { Stop(__func__); }
- (OSALanguageInstance *)languageInstance { Stop(__func__); }
- (void)setLanguageInstance:(OSALanguageInstance *)value { Stop(__func__); }
- (BOOL)isCompiled { Stop(__func__); }
- (BOOL)compileAndReturnError:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable NSAppleEventDescriptor *)executeAndReturnError:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable NSAppleEventDescriptor *)executeAppleEvent:(nonnull NSAppleEventDescriptor *)event error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable NSAppleEventDescriptor *)executeAndReturnDisplayValue:(NSAttributedString * _Nullable * _Nonnull)displayValue error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable NSAppleEventDescriptor *)executeHandlerWithName:(nonnull NSString *)name arguments:(nonnull NSArray *)arguments error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (NSAttributedString *)richTextSource { Stop(__func__); }
- (nullable NSAttributedString *)richTextFromDescriptor:(nonnull NSAppleEventDescriptor *)descriptor { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nullable NSData *)compiledDataForType:(nonnull NSString *)type usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation OSAScriptController
- (OSAScriptView *)scriptView { Stop(__func__); }
- (void)setScriptView:(OSAScriptView *)value { Stop(__func__); }
- (NSTextView *)resultView { Stop(__func__); }
- (void)setResultView:(NSTextView *)value { Stop(__func__); }
- (OSAScript *)script { Stop(__func__); }
- (void)setScript:(OSAScript *)value { Stop(__func__); }
- (OSALanguage *)language { Stop(__func__); }
- (void)setLanguage:(OSALanguage *)value { Stop(__func__); }
- (OSAScriptState)scriptState { Stop(__func__); }
- (BOOL)isCompiling { Stop(__func__); }
- (void)compileScript:(nullable id)sender { Stop(__func__); }
- (void)recordScript:(nullable id)sender { Stop(__func__); }
- (void)runScript:(nullable id)sender { Stop(__func__); }
- (void)stopScript:(nullable id)sender { Stop(__func__); }
@end

@implementation OSAScriptView
- (NSString *)source { Stop(__func__); }
- (void)setSource:(NSString *)value { Stop(__func__); }
- (BOOL)usesScriptAssistant { Stop(__func__); }
- (void)setUsesScriptAssistant:(BOOL)value { Stop(__func__); }
- (BOOL)usesTabs { Stop(__func__); }
- (void)setUsesTabs:(BOOL)value { Stop(__func__); }
- (NSUInteger)tabWidth { Stop(__func__); }
- (void)setTabWidth:(NSUInteger)value { Stop(__func__); }
- (BOOL)wrapsLines { Stop(__func__); }
- (void)setWrapsLines:(BOOL)value { Stop(__func__); }
- (BOOL)indentsWrappedLines { Stop(__func__); }
- (void)setIndentsWrappedLines:(BOOL)value { Stop(__func__); }
- (NSUInteger)indentWidth { Stop(__func__); }
- (void)setIndentWidth:(NSUInteger)value { Stop(__func__); }
@end
