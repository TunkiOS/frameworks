#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <WebKit/WKWebsiteDataRecord.h>
#import <Network/Network.h>

@class WKHTTPCookieStore;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface WKWebsiteDataStore : NSObject <NSSecureCoding>
+ (nonnull WKWebsiteDataStore *)defaultDataStore;
+ (nonnull WKWebsiteDataStore *)nonPersistentDataStore;
- (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, getter=isPersistent, nonatomic) BOOL persistent;
+ (nonnull NSSet<NSString *> *)allWebsiteDataTypes;
- (void)fetchDataRecordsOfTypes:(nonnull NSSet<NSString *> *)dataTypes completionHandler:(nonnull void (^)(NSArray<WKWebsiteDataRecord *> * _Nonnull))completionHandler __attribute__((swift_async_name("dataRecords(ofTypes:)")));
- (void)removeDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes forDataRecords:(nonnull NSArray<WKWebsiteDataRecord *> *)dataRecords completionHandler:(nonnull void (^)(void))completionHandler;
- (void)removeDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes modifiedSince:(nonnull NSDate *)date completionHandler:(nonnull void (^)(void))completionHandler;
@property (readonly, nonatomic) WKHTTPCookieStore * _Nonnull httpCookieStore API_AVAILABLE(ios(11.0), macos(10.13));
@property (readonly, nonatomic, nullable) NSUUID *identifier API_AVAILABLE(ios(17.0), macos(14.0));
- (void)fetchDataOfTypes:(nonnull NSSet<NSString *> *)dataTypes completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_name("fetchData(of:completionHandler:)"))) API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
- (void)restoreData:(nonnull NSData *)data completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("restoreData(_:completionHandler:)"))) API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0));
+ (nonnull WKWebsiteDataStore *)dataStoreForIdentifier:(nonnull NSUUID *)identifier API_AVAILABLE(macos(14.0), ios(17.0));
+ (void)removeDataStoreForIdentifier:(nonnull NSUUID *)identifier completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(14.0), ios(17.0));
+ (void)fetchAllDataStoreIdentifiers:(nonnull void (^)(NSArray<NSUUID *> * _Nonnull))completionHandler __attribute__((swift_async_name("getter:allDataStoreIdentifiers()"))) API_AVAILABLE(macos(14.0), ios(17.0));
@property (copy, nonatomic, nullable) NSArray<nw_proxy_config_t> *proxyConfigurations __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0));
@end

#ifdef __cplusplus
}
#endif
