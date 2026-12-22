#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/Contacts.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(9.0), watchos(3.0))
@interface PKContact : NSObject
@property (nonatomic, strong, nullable) NSPersonNameComponents *name;
@property (nonatomic, strong, nullable) CNPostalAddress *postalAddress;
@property (nonatomic, strong, nullable) CNPhoneNumber *phoneNumber;
@property (nonatomic, strong, nullable) NSString *emailAddress;
@property (retain, nonatomic, nullable) NSString *supplementarySubLocality API_DEPRECATED("No longer supported.", ios(9.2, 10.3), watchos(3.0, 3.2));
@end

#ifdef __cplusplus
}
#endif
