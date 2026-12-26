/* What a script may do with a class's objects, as the app's scripting
 * definition says. See NSScriptClassDescription in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_SCRIPTCLASSDESCRIPTION_H
#define _SYSROOT_NS_SCRIPTCLASSDESCRIPTION_H

#include <Foundation/NSClassDescription.h>
#include <MacTypes.h>

@class NSDictionary, NSScriptCommandDescription, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSScriptClassDescription : NSClassDescription

+ (nullable NSScriptClassDescription *)classDescriptionForClass:(Class)type;
- (nullable instancetype)initWithSuiteName:(NSString *)suite
                                 className:(NSString *)name
                                dictionary:(nullable NSDictionary *)declaration NS_DESIGNATED_INITIALIZER;

/* Which class, for the script and for the app. */
@property (nullable, readonly, copy) NSString *suiteName;
@property (nullable, readonly, copy) NSString *className;
@property (nullable, readonly, copy) NSString *implementationClassName;
@property (nullable, readonly, retain) NSScriptClassDescription *superclassDescription;
@property (readonly) FourCharCode appleEventCode;
/* Its own, or that of a class it is a kind of. */
- (BOOL)matchesAppleEventCode:(FourCharCode)code;

/* The commands it answers. */
- (BOOL)supportsCommand:(NSScriptCommandDescription *)command;
- (nullable SEL)selectorForCommand:(NSScriptCommandDescription *)command;

/* What it has. */
- (nullable NSString *)typeForKey:(NSString *)key;
- (nullable NSScriptClassDescription *)classDescriptionForKey:(NSString *)key;
- (FourCharCode)appleEventCodeForKey:(NSString *)key;
- (nullable NSString *)keyWithAppleEventCode:(FourCharCode)code;
@property (nullable, readonly, copy) NSString *defaultSubcontainerAttributeKey;
- (BOOL)isLocationRequiredToCreateForKey:(NSString *)key;
- (BOOL)hasPropertyForKey:(NSString *)key;
- (BOOL)hasOrderedToManyRelationshipForKey:(NSString *)key;
- (BOOL)hasReadablePropertyForKey:(NSString *)key;
- (BOOL)hasWritablePropertyForKey:(NSString *)key;

@end

/* The same asked of an object. */
@interface NSObject (NSScriptClassDescription)
@property (readonly) FourCharCode classCode;
@property (readonly, copy) NSString *className;
@end

NS_ASSUME_NONNULL_END

#endif
