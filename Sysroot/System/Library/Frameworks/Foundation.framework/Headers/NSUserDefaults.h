/* Settings kept from one run to the next. See NSUserDefaults in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_USERDEFAULTS_H
#define _SYSROOT_NS_USERDEFAULTS_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSData, NSDictionary<KeyType, ObjectType>, NSString, NSURL;

NS_ASSUME_NONNULL_BEGIN

/* The settings of every app, those of the command line, and what the app
 * registers to use where nothing is set. */
FOUNDATION_EXPORT NSString *const NSGlobalDomain __attribute__((__swift_name__("UserDefaults.globalDomain")));
FOUNDATION_EXPORT NSString *const NSArgumentDomain __attribute__((__swift_name__("UserDefaults.argumentDomain")));
FOUNDATION_EXPORT NSString *const NSRegistrationDomain __attribute__((__swift_name__("UserDefaults.registrationDomain")));

FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE NS_SWIFT_NAME(UserDefaults)
@interface NSUserDefaults : NSObject

/* The app's, and with a name a group's or another app's. */
@property (class, readonly, strong) NSUserDefaults *standardUserDefaults __attribute__((__swift_name__("standard")));
- (instancetype)init;
- (nullable instancetype)initWithSuiteName:(nullable NSString *)name NS_DESIGNATED_INITIALIZER;
- (void)addSuiteNamed:(NSString *)name NS_SWIFT_NAME(addSuite(named:));
- (void)removeSuiteNamed:(NSString *)name NS_SWIFT_NAME(removeSuite(named:));

/* A null, 0 or NO where there is no setting, or none of that type. */
- (nullable id)objectForKey:(NSString *)key;
- (nullable NSString *)stringForKey:(NSString *)key;
- (nullable NSArray *)arrayForKey:(NSString *)key;
- (nullable NSArray<NSString *> *)stringArrayForKey:(NSString *)key;
- (nullable NSDictionary<NSString *, id> *)dictionaryForKey:(NSString *)key;
- (nullable NSData *)dataForKey:(NSString *)key;
- (nullable NSURL *)URLForKey:(NSString *)key;
- (NSInteger)integerForKey:(NSString *)key;
- (float)floatForKey:(NSString *)key;
- (double)doubleForKey:(NSString *)key;
- (BOOL)boolForKey:(NSString *)key;

/* Property list values only. */
- (void)setObject:(nullable id)value forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)setURL:(nullable NSURL *)url forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)setInteger:(NSInteger)value forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)setFloat:(float)value forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)setDouble:(double)value forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)setBool:(BOOL)value forKey:(NSString *)key NS_SWIFT_NAME(set(_:forKey:));
- (void)removeObjectForKey:(NSString *)key;
- (BOOL)synchronize;

/* What a key has until it is set. */
- (void)registerDefaults:(NSDictionary<NSString *, id> *)values NS_SWIFT_NAME(register(defaults:));
- (NSDictionary<NSString *, id> *)dictionaryRepresentation;

/* One domain at a time. */
- (nullable NSDictionary<NSString *, id> *)persistentDomainForName:(NSString *)name;
- (void)setPersistentDomain:(NSDictionary<NSString *, id> *)values forName:(NSString *)name;
- (void)removePersistentDomainForName:(NSString *)name;

@end

FOUNDATION_EXPORT const NSNotificationName NSUserDefaultsDidChangeNotification __attribute__((__swift_name__("UserDefaults.didChangeNotification")));

NS_ASSUME_NONNULL_END

#endif
