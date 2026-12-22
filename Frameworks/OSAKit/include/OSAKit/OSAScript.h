#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>
#import <OSAKit/OSALanguage.h>

@class OSAScriptPrivate;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorMessageKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorBriefMessageKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorNumberKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorPartialResultKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorOffendingObjectKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorExpectedTypeKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorAppAddressKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorAppNameKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorRangeKey;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorMessage;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorNumber;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorAppName;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorBriefMessage;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAScriptErrorRange;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAStorageScriptType;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAStorageScriptBundleType;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAStorageApplicationType;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAStorageApplicationBundleType;
API_UNAVAILABLE(ios) extern NSString *const _Nonnull OSAStorageTextType;
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) OSAStorageOptions : NSUInteger;
typedef enum OSAStorageOptions OSAStorageOptions API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) OSAStorageOptions : NSUInteger {
    OSANull API_UNAVAILABLE(ios) = 0,
    OSAPreventGetSource API_UNAVAILABLE(ios) = 1,
    OSACompileIntoContext API_UNAVAILABLE(ios) = 2,
    OSADontSetScriptLocation API_UNAVAILABLE(ios) = 16777216,
    OSAStayOpenApplet API_UNAVAILABLE(ios) = 268435456,
    OSAShowStartupScreen API_UNAVAILABLE(ios) = 536870912
};

API_UNAVAILABLE(ios)
@interface OSAScript : NSObject <NSCopying> {
@private
    OSAScriptPrivate *_private;
    void *_reserved1;
    void *_reserved2;
    void *_reserved3;
    void *_reserved4;
    void *_reserved5;
    void *_reserved6;
}
+ (nullable NSAppleEventDescriptor *)scriptDataDescriptorWithContentsOfURL:(nonnull NSURL *)url API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithSource:(nonnull NSString *)source API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithSource:(nonnull NSString *)source language:(nullable OSALanguage *)language API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithSource:(nonnull NSString *)source fromURL:(nullable NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nonnull id)initWithContentsOfURL:(nonnull NSURL *)url language:(nonnull OSALanguage *)language error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios);
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
- (nonnull id)initWithCompiledData:(nonnull NSData *)data error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios);
- (nullable instancetype)initWithCompiledData:(nonnull NSData *)data fromURL:(nullable NSURL *)url usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
- (nullable instancetype)initWithScriptDataDescriptor:(nonnull NSAppleEventDescriptor *)data fromURL:(nullable NSURL *)url languageInstance:(nullable OSALanguageInstance *)instance usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSError * _Nullable * _Nullable)errorInfo API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@property (readonly, copy) NSString * _Nonnull source;
@property (readonly, copy, nullable) NSURL *url;
@property (strong) OSALanguage * _Nonnull language;
@property (strong) OSALanguageInstance *languageInstance API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@property (readonly, getter=isCompiled) BOOL compiled;
- (BOOL)compileAndReturnError:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nullable NSAppleEventDescriptor *)executeAndReturnError:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nullable NSAppleEventDescriptor *)executeAppleEvent:(nonnull NSAppleEventDescriptor *)event error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nullable NSAppleEventDescriptor *)executeAndReturnDisplayValue:(NSAttributedString * _Nullable * _Nonnull)displayValue error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nullable NSAppleEventDescriptor *)executeHandlerWithName:(nonnull NSString *)name arguments:(nonnull NSArray *)arguments error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
@property (readonly, copy, nullable) NSAttributedString *richTextSource;
- (nullable NSAttributedString *)richTextFromDescriptor:(nonnull NSAppleEventDescriptor *)descriptor API_UNAVAILABLE(ios);
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (BOOL)writeToURL:(nonnull NSURL *)url ofType:(nonnull NSString *)type usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
- (nullable NSData *)compiledDataForType:(nonnull NSString *)type usingStorageOptions:(OSAStorageOptions)storageOptions error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
