/* Which scripts a text is written in, and which languages each of them
 * stands for. See NSOrthography in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_ORTHOGRAPHY_H
#define _SYSROOT_NS_ORTHOGRAPHY_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSOrthography : NSObject <NSCopying, NSSecureCoding>

/* Scripts go by their ISO 15924 codes, languages by their BCP 47 tags. */
- (instancetype)initWithDominantScript:(NSString *)script
                           languageMap:(NSDictionary<NSString *, NSArray<NSString *> *> *)languages NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) NSString *dominantScript;
@property (readonly, copy) NSDictionary<NSString *, NSArray<NSString *> *> *languageMap;

@end

@interface NSOrthography (NSOrthographyExtended)
+ (instancetype)defaultOrthographyForLanguage:(NSString *)language;
/* The likeliest language comes first. */
- (nullable NSArray<NSString *> *)languagesForScript:(NSString *)script;
- (nullable NSString *)dominantLanguageForScript:(NSString *)script;
@property (readonly, copy) NSString *dominantLanguage;
@property (readonly, copy) NSArray<NSString *> *allScripts;
@property (readonly, copy) NSArray<NSString *> *allLanguages;
@end

@interface NSOrthography (NSOrthographyCreation)
+ (instancetype)orthographyWithDominantScript:(NSString *)script
                                  languageMap:(NSDictionary<NSString *, NSArray<NSString *> *> *)languages;
@end

NS_ASSUME_NONNULL_END

#endif
