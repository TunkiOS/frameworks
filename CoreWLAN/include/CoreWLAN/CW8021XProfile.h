#import <Foundation/Foundation.h>
#import <CoreWLAN/CWDefines.h>

NS_ASSUME_NONNULL_BEGIN

/** The 802.1X credentials of an enterprise network, as the first generation of the API modeled them. */
DEPRECATED_MSG_ATTRIBUTE("Pass credentials to -associateToEnterpriseNetwork:identity:username:password:error:.")
@interface CW8021XProfile : NSObject <NSCopying, NSSecureCoding>

/** A name the user gave the profile. */
@property (copy, nullable) NSString *userDefinedName;

/** The network the profile is for. */
@property (copy, nullable) NSString *ssid;

/** The account name. */
@property (copy, nullable) NSString *username;

/** The account's password. */
@property (copy, nullable) NSString *password;

/** Whether to ask for the password on every connection. */
@property BOOL alwaysPromptForPassword;

/** A new, empty profile. */
+ (instancetype)profile NS_SWIFT_NAME(profile());

/** The profiles saved for the signed-in user; this implementation keeps none, so the array is empty. */
+ (NSArray<CW8021XProfile *> *)allUser8021XProfiles;

/** Whether another profile has the same contents. */
- (BOOL)isEqualToProfile:(CW8021XProfile *)profile;

@end

NS_ASSUME_NONNULL_END
