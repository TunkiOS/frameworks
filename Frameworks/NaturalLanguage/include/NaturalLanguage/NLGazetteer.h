#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NaturalLanguage/NLLanguage.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15))
@interface NLGazetteer : NSObject
+ (nullable instancetype)gazetteerWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (nullable instancetype)initWithData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (nullable instancetype)initWithDictionary:(nonnull NSDictionary<NSString *,NSArray<NSString *> *> *)dictionary language:(nullable NLLanguage)language error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
- (nullable NSString *)labelForString:(nonnull NSString *)string API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0));
@property (readonly, copy, nullable) NLLanguage language API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@property (readonly, copy) NSData * _Nonnull data API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
+ (BOOL)writeGazetteerForDictionary:(nonnull NSDictionary<NSString *,NSArray<NSString *> *> *)dictionary language:(nullable NLLanguage)language toURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((swift_name("write(_:language:to:)")));
@end

#ifdef __cplusplus
}
#endif
