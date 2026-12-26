/* A person's name in its parts. See NSPersonNameComponents in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_PERSONNAMECOMPONENTS_H
#define _SYSROOT_NS_PERSONNAMECOMPONENTS_H

#include <Foundation/NSDictionary.h>
#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT __attribute__((__swift_bridge__("PersonNameComponents")))
@interface NSPersonNameComponents : NSObject <NSCopying, NSSecureCoding>

@property (nullable, copy) NSString *namePrefix;
@property (nullable, copy) NSString *givenName;
@property (nullable, copy) NSString *middleName;
@property (nullable, copy) NSString *familyName;
@property (nullable, copy) NSString *nameSuffix;
@property (nullable, copy) NSString *nickname;
/* How the parts are said, itself without one. */
@property (nullable, copy) NSPersonNameComponents *phoneticRepresentation;

@end

NS_ASSUME_NONNULL_END

#endif
