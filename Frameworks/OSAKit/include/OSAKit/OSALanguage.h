#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>

@class OSAScript;
@class OSALanguageInstance;
@class OSALanguagePrivate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) OSALanguageFeatures : NSUInteger;
typedef enum OSALanguageFeatures OSALanguageFeatures API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) OSALanguageFeatures : NSUInteger {
    OSASupportsCompiling API_UNAVAILABLE(ios) = 2,
    OSASupportsGetSource API_UNAVAILABLE(ios) = 4,
    OSASupportsAECoercion API_UNAVAILABLE(ios) = 8,
    OSASupportsAESending API_UNAVAILABLE(ios) = 16,
    OSASupportsRecording API_UNAVAILABLE(ios) = 32,
    OSASupportsConvenience API_UNAVAILABLE(ios) = 64,
    OSASupportsDialects API_UNAVAILABLE(ios) = 128,
    OSASupportsEventHandling API_UNAVAILABLE(ios) = 256
};

API_UNAVAILABLE(ios)
@interface OSALanguage : NSObject {
@private
    OSALanguagePrivate *_private;
}
+ (nonnull NSArray<OSALanguage *> *)availableLanguages API_UNAVAILABLE(ios);
+ (nullable OSALanguage *)languageForName:(nonnull NSString *)name API_UNAVAILABLE(ios);
+ (nullable OSALanguage *)languageForScriptDataDescriptor:(nonnull NSAppleEventDescriptor *)descriptor API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
+ (nullable OSALanguage *)defaultLanguage API_UNAVAILABLE(ios);
+ (void)setDefaultLanguage:(nonnull OSALanguage *)defaultLanguage API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithComponent:(nonnull Component)component API_UNAVAILABLE(ios);
- (nonnull OSALanguageInstance *)sharedLanguageInstance API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@property (readonly) ComponentInstance _Nonnull componentInstance;
@property (readonly, copy, nullable) NSString *name;
@property (readonly, copy, nullable) NSString *info;
@property (readonly, copy, nullable) NSString *version;
@property (readonly) OSType type;
@property (readonly) OSType subType;
@property (readonly) OSType manufacturer;
@property (readonly) OSALanguageFeatures features;
@property (readonly, getter=isThreadSafe) BOOL threadSafe API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
