#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@class OSALanguage;
@class OSALanguageInstancePrivate;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface OSALanguageInstance : NSObject {
@private
    OSALanguageInstancePrivate *_private;
}
+ (nonnull instancetype)languageInstanceWithLanguage:(nonnull OSALanguage *)language API_UNAVAILABLE(ios);
- (nonnull instancetype)initWithLanguage:(nonnull OSALanguage *)language API_UNAVAILABLE(ios);
@property (readonly, strong) OSALanguage * _Nonnull language;
@property (readonly) ComponentInstance _Nonnull componentInstance;
@property (strong, nullable) NSAppleEventDescriptor *defaultTarget API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios);
- (nullable NSAttributedString *)richTextFromDescriptor:(nonnull NSAppleEventDescriptor *)descriptor API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
