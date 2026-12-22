#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#ifdef __OBJC__

#define __OD_USE_OBJC__ 1
#endif

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kODSessionProxyAddress API_AVAILABLE(macos(10.6));
extern const CFStringRef kODSessionProxyPort API_AVAILABLE(macos(10.6));
extern const CFStringRef kODSessionProxyUsername API_AVAILABLE(macos(10.6));
extern const CFStringRef kODSessionProxyPassword API_AVAILABLE(macos(10.6));
extern const CFStringRef kODModuleConfigOptionQueryTimeout API_AVAILABLE(macos(10.9));
extern const CFStringRef kODModuleConfigOptionConnectionSetupTimeout API_AVAILABLE(macos(10.9));
extern const CFStringRef kODModuleConfigOptionConnectionIdleDisconnect API_AVAILABLE(macos(10.9));
extern const CFStringRef kODModuleConfigOptionPacketSigning API_AVAILABLE(macos(10.9));
extern const CFStringRef kODModuleConfigOptionPacketEncryption API_AVAILABLE(macos(10.9));
extern const CFStringRef kODModuleConfigOptionManInTheMiddle API_AVAILABLE(macos(10.9));

enum {
    kODNodeTypeAuthentication = 8705,
    kODNodeTypeContacts = 8708,
    kODNodeTypeNetwork = 8709,
    kODNodeTypeLocalNodes = 8704,
    kODNodeTypeConfigure = 8706
};
typedef uint32_t ODNodeType;
extern const CFStringRef kODNodeOptionsQuerySkippedSubnode API_AVAILABLE(macos(10.8));

enum {
    kODMatchAny = 1,
    kODMatchEqualTo = 8193,
    kODMatchBeginsWith = 8194,
    kODMatchContains = 8196,
    kODMatchEndsWith = 8195,
    kODMatchInsensitiveEqualTo API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) = 8449,
    kODMatchInsensitiveBeginsWith API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) = 8450,
    kODMatchInsensitiveContains API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) = 8452,
    kODMatchInsensitiveEndsWith API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) = 8451,
    kODMatchGreaterThan = 8198,
    kODMatchLessThan = 8199
};
typedef uint32_t ODMatchType;

#ifdef __cplusplus
}
#endif

#ifdef __OBJC__

#include <Foundation/Foundation.h>

typedef NSString *ODRecordType;
#else
typedef CFStringRef ODRecordType;
#endif
#ifdef __OBJC__
typedef NSString *ODAttributeType;
#else
typedef CFStringRef ODAttributeType;
#endif
#ifdef __OBJC__
typedef NSString *ODAuthenticationType;
#else
typedef CFStringRef ODAuthenticationType;
#endif
#ifdef __OBJC__
typedef NSString *ODPolicyType;
#else
typedef CFStringRef ODPolicyType;
#endif
#ifdef __OBJC__
typedef NSString *ODErrorUserInfoKeyType;
#else
typedef CFStringRef ODErrorUserInfoKeyType;
#endif
#ifdef __OBJC__
typedef NSString *ODOptionKeyType;
#else
typedef CFStringRef ODOptionKeyType;
#endif
typedef ODRecordType _ODRecordType;
typedef ODAttributeType _ODAttributeType;
typedef ODAuthenticationType _ODAuthenticationType;

#ifdef __cplusplus
extern "C" {
#endif

extern const ODRecordType kODRecordTypeAttributeTypes;
extern const ODRecordType kODRecordTypeAFPServer;
extern const ODRecordType kODRecordTypeAliases;
extern const ODRecordType kODRecordTypeAugments;
extern const ODRecordType kODRecordTypeAutomount;
extern const ODRecordType kODRecordTypeAutomountMap;
extern const ODRecordType kODRecordTypeAutoServerSetup;
extern const ODRecordType kODRecordTypeBootp;
extern const ODRecordType kODRecordTypeCertificateAuthorities;
extern const ODRecordType kODRecordTypeComputerLists;
extern const ODRecordType kODRecordTypeComputerGroups;
extern const ODRecordType kODRecordTypeComputers;
extern const ODRecordType kODRecordTypeConfiguration;
extern const ODRecordType kODRecordTypeEthernets;
extern const ODRecordType kODRecordTypeFileMakerServers;
extern const ODRecordType kODRecordTypeFTPServer;
extern const ODRecordType kODRecordTypeGroups;
extern const ODRecordType kODRecordTypeHostServices;
extern const ODRecordType kODRecordTypeHosts;
extern const ODRecordType kODRecordTypeLDAPServer;
extern const ODRecordType kODRecordTypeLocations;
extern const ODRecordType kODRecordTypeMounts;
extern const ODRecordType kODRecordTypeNFS;
extern const ODRecordType kODRecordTypeNetDomains;
extern const ODRecordType kODRecordTypeNetGroups;
extern const ODRecordType kODRecordTypeNetworks;
extern const ODRecordType kODRecordTypePeople;
extern const ODRecordType kODRecordTypePresetComputers;
extern const ODRecordType kODRecordTypePresetComputerGroups;
extern const ODRecordType kODRecordTypePresetComputerLists;
extern const ODRecordType kODRecordTypePresetGroups;
extern const ODRecordType kODRecordTypePresetUsers;
extern const ODRecordType kODRecordTypePrintService;
extern const ODRecordType kODRecordTypePrintServiceUser;
extern const ODRecordType kODRecordTypePrinters;
extern const ODRecordType kODRecordTypeProtocols;
extern const ODRecordType kODRecordTypeQTSServer;
extern const ODRecordType kODRecordTypeQueryInformation;
extern const ODRecordType kODRecordTypeRecordTypes;
extern const ODRecordType kODRecordTypeResources;
extern const ODRecordType kODRecordTypeRPC;
extern const ODRecordType kODRecordTypeSMBServer;
extern const ODRecordType kODRecordTypeServer;
extern const ODRecordType kODRecordTypeServices;
extern const ODRecordType kODRecordTypeSharePoints;
extern const ODRecordType kODRecordTypeUsers;
extern const ODRecordType kODRecordTypeWebServer;
extern const ODAttributeType kODAttributeTypeAllAttributes;
extern const ODAttributeType kODAttributeTypeStandardOnly;
extern const ODAttributeType kODAttributeTypeNativeOnly;
extern const ODAttributeType kODAttributeTypeMetaAmbiguousName;
extern const ODAttributeType kODAttributeTypeMetaAugmentedAttributes;
extern const ODAttributeType kODAttributeTypeMetaRecordName;
extern const ODAttributeType kODAttributeTypeAdminLimits;
extern const ODAttributeType kODAttributeTypeAltSecurityIdentities API_AVAILABLE(macos(10.6));
extern const ODAttributeType kODAttributeTypeAuthenticationHint;
extern const ODAttributeType kODAttributeTypeAllTypes;
extern const ODAttributeType kODAttributeTypeAuthorityRevocationList;
extern const ODAttributeType kODAttributeTypeBirthday;
extern const ODAttributeType kODAttributeTypeCACertificate;
extern const ODAttributeType kODAttributeTypeCapacity;
extern const ODAttributeType kODAttributeTypeCertificateRevocationList;
extern const ODAttributeType kODAttributeTypeComment;
extern const ODAttributeType kODAttributeTypeContactGUID;
extern const ODAttributeType kODAttributeTypeContactPerson;
extern const ODAttributeType kODAttributeTypeCreationTimestamp;
extern const ODAttributeType kODAttributeTypeCrossCertificatePair;
extern const ODAttributeType kODAttributeTypeDataStamp;
extern const ODAttributeType kODAttributeTypeFullName;
extern const ODAttributeType kODAttributeTypeDNSDomain;
extern const ODAttributeType kODAttributeTypeDNSNameServer;
extern const ODAttributeType kODAttributeTypeENetAddress;
extern const ODAttributeType kODAttributeTypeExpire;
extern const ODAttributeType kODAttributeTypeFirstName;
extern const ODAttributeType kODAttributeTypeGUID;
extern const ODAttributeType kODAttributeTypeHardwareUUID API_AVAILABLE(macos(10.6));
extern const ODAttributeType kODAttributeTypeHomeDirectoryQuota;
extern const ODAttributeType kODAttributeTypeHomeDirectorySoftQuota;
extern const ODAttributeType kODAttributeTypeHomeLocOwner;
extern const ODAttributeType kODAttributeTypeInternetAlias;
extern const ODAttributeType kODAttributeTypeKDCConfigData;
extern const ODAttributeType kODAttributeTypeKerberosServices API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeLastName;
extern const ODAttributeType kODAttributeTypeLDAPSearchBaseSuffix;
extern const ODAttributeType kODAttributeTypeLocation;
extern const ODAttributeType kODAttributeTypeMapGUID;
extern const ODAttributeType kODAttributeTypeMCXFlags;
extern const ODAttributeType kODAttributeTypeMCXSettings;
extern const ODAttributeType kODAttributeTypeMailAttribute;
extern const ODAttributeType kODAttributeTypeMetaAutomountMap;
extern const ODAttributeType kODAttributeTypeMiddleName;
extern const ODAttributeType kODAttributeTypeModificationTimestamp;
extern const ODAttributeType kODAttributeTypeNFSHomeDirectory;
extern const ODAttributeType kODAttributeTypeNote;
extern const ODAttributeType kODAttributeTypeOperatingSystem API_AVAILABLE(macos(10.6));
extern const ODAttributeType kODAttributeTypeOperatingSystemVersion API_AVAILABLE(macos(10.6));
extern const ODAttributeType kODAttributeTypeOwner;
extern const ODAttributeType kODAttributeTypeOwnerGUID;
extern const ODAttributeType kODAttributeTypePassword;
extern const ODAttributeType kODAttributeTypePasswordPlus;
extern const ODAttributeType kODAttributeTypePasswordPolicyOptions;
extern const ODAttributeType kODAttributeTypePasswordServerList;
extern const ODAttributeType kODAttributeTypePasswordServerLocation;
extern const ODAttributeType kODAttributeTypePicture;
extern const ODAttributeType kODAttributeTypePort;
extern const ODAttributeType kODAttributeTypePresetUserIsAdmin;
extern const ODAttributeType kODAttributeTypePrimaryComputerGUID;
extern const ODAttributeType kODAttributeTypePrimaryComputerList;
extern const ODAttributeType kODAttributeTypePrimaryGroupID;
extern const ODAttributeType kODAttributeTypePrinter1284DeviceID;
extern const ODAttributeType kODAttributeTypePrinterLPRHost;
extern const ODAttributeType kODAttributeTypePrinterLPRQueue;
extern const ODAttributeType kODAttributeTypePrinterMakeAndModel;
extern const ODAttributeType kODAttributeTypePrinterType;
extern const ODAttributeType kODAttributeTypePrinterURI;
extern const ODAttributeType kODAttributeTypePrinterXRISupported;
extern const ODAttributeType kODAttributeTypePrintServiceInfoText;
extern const ODAttributeType kODAttributeTypePrintServiceInfoXML;
extern const ODAttributeType kODAttributeTypePrintServiceUserData;
extern const ODAttributeType kODAttributeTypeRealUserID;
extern const ODAttributeType kODAttributeTypeRelativeDNPrefix;
extern const ODAttributeType kODAttributeTypeSMBAcctFlags;
extern const ODAttributeType kODAttributeTypeSMBGroupRID;
extern const ODAttributeType kODAttributeTypeSMBHome;
extern const ODAttributeType kODAttributeTypeSMBHomeDrive;
extern const ODAttributeType kODAttributeTypeSMBKickoffTime;
extern const ODAttributeType kODAttributeTypeSMBLogoffTime;
extern const ODAttributeType kODAttributeTypeSMBLogonTime;
extern const ODAttributeType kODAttributeTypeSMBPrimaryGroupSID;
extern const ODAttributeType kODAttributeTypeSMBPWDLastSet;
extern const ODAttributeType kODAttributeTypeSMBProfilePath;
extern const ODAttributeType kODAttributeTypeSMBRID;
extern const ODAttributeType kODAttributeTypeSMBScriptPath;
extern const ODAttributeType kODAttributeTypeSMBSID;
extern const ODAttributeType kODAttributeTypeSMBUserWorkstations;
extern const ODAttributeType kODAttributeTypeServiceType;
extern const ODAttributeType kODAttributeTypeSetupAdvertising;
extern const ODAttributeType kODAttributeTypeSetupAutoRegister;
extern const ODAttributeType kODAttributeTypeSetupLocation;
extern const ODAttributeType kODAttributeTypeSetupOccupation;
extern const ODAttributeType kODAttributeTypeTimeToLive;
extern const ODAttributeType kODAttributeTypeTrustInformation;
extern const ODAttributeType kODAttributeTypeUniqueID;
extern const ODAttributeType kODAttributeTypeUserCertificate;
extern const ODAttributeType kODAttributeTypeUserPKCS12Data;
extern const ODAttributeType kODAttributeTypeUserShell;
extern const ODAttributeType kODAttributeTypeUserSMIMECertificate;
extern const ODAttributeType kODAttributeTypeVFSDumpFreq;
extern const ODAttributeType kODAttributeTypeVFSLinkDir;
extern const ODAttributeType kODAttributeTypeVFSPassNo;
extern const ODAttributeType kODAttributeTypeVFSType;
extern const ODAttributeType kODAttributeTypeWeblogURI;
extern const ODAttributeType kODAttributeTypeXMLPlist;
extern const ODAttributeType kODAttributeTypeProtocolNumber;
extern const ODAttributeType kODAttributeTypeRPCNumber;
extern const ODAttributeType kODAttributeTypeNetworkNumber;
extern const ODAttributeType kODAttributeTypeAccessControlEntry;
extern const ODAttributeType kODAttributeTypeAddressLine1;
extern const ODAttributeType kODAttributeTypeAddressLine2;
extern const ODAttributeType kODAttributeTypeAddressLine3;
extern const ODAttributeType kODAttributeTypeAreaCode;
extern const ODAttributeType kODAttributeTypeAuthenticationAuthority;
extern const ODAttributeType kODAttributeTypeAutomountInformation;
extern const ODAttributeType kODAttributeTypeBootParams;
extern const ODAttributeType kODAttributeTypeBuilding;
extern const ODAttributeType kODAttributeTypeServicesLocator;
extern const ODAttributeType kODAttributeTypeCity;
extern const ODAttributeType kODAttributeTypeCompany;
extern const ODAttributeType kODAttributeTypeComputers;
extern const ODAttributeType kODAttributeTypeCountry;
extern const ODAttributeType kODAttributeTypeDepartment;
extern const ODAttributeType kODAttributeTypeDNSName;
extern const ODAttributeType kODAttributeTypeEMailAddress;
extern const ODAttributeType kODAttributeTypeEMailContacts;
extern const ODAttributeType kODAttributeTypeFaxNumber;
extern const ODAttributeType kODAttributeTypeGroup;
extern const ODAttributeType kODAttributeTypeGroupMembers;
extern const ODAttributeType kODAttributeTypeGroupMembership;
extern const ODAttributeType kODAttributeTypeGroupServices;
extern const ODAttributeType kODAttributeTypeHomePhoneNumber;
extern const ODAttributeType kODAttributeTypeHTML;
extern const ODAttributeType kODAttributeTypeHomeDirectory;
extern const ODAttributeType kODAttributeTypeIMHandle;
extern const ODAttributeType kODAttributeTypeIPAddress;
extern const ODAttributeType kODAttributeTypeIPAddressAndENetAddress;
extern const ODAttributeType kODAttributeTypeIPv6Address;
extern const ODAttributeType kODAttributeTypeJPEGPhoto;
extern const ODAttributeType kODAttributeTypeJobTitle;
extern const ODAttributeType kODAttributeTypeKDCAuthKey;
extern const ODAttributeType kODAttributeTypeKeywords;
extern const ODAttributeType kODAttributeTypeLDAPReadReplicas;
extern const ODAttributeType kODAttributeTypeLDAPWriteReplicas;
extern const ODAttributeType kODAttributeTypeMapCoordinates;
extern const ODAttributeType kODAttributeTypeMapURI;
extern const ODAttributeType kODAttributeTypeMIME;
extern const ODAttributeType kODAttributeTypeMobileNumber;
extern const ODAttributeType kODAttributeTypeNestedGroups;
extern const ODAttributeType kODAttributeTypeNetGroups;
extern const ODAttributeType kODAttributeTypeNickName;
extern const ODAttributeType kODAttributeTypeOrganizationInfo;
extern const ODAttributeType kODAttributeTypeOrganizationName;
extern const ODAttributeType kODAttributeTypePagerNumber;
extern const ODAttributeType kODAttributeTypePhoneContacts;
extern const ODAttributeType kODAttributeTypePhoneNumber;
extern const ODAttributeType kODAttributeTypePGPPublicKey;
extern const ODAttributeType kODAttributeTypePostalAddress;
extern const ODAttributeType kODAttributeTypePostalAddressContacts;
extern const ODAttributeType kODAttributeTypePostalCode;
extern const ODAttributeType kODAttributeTypeNamePrefix;
extern const ODAttributeType kODAttributeTypeProfiles API_AVAILABLE(macos(10.9));
extern const ODAttributeType kODAttributeTypeProfilesTimestamp API_AVAILABLE(macos(10.9));
extern const ODAttributeType kODAttributeTypeProtocols;
extern const ODAttributeType kODAttributeTypeRecordName;
extern const ODAttributeType kODAttributeTypeRelationships;
extern const ODAttributeType kODAttributeTypeResourceInfo;
extern const ODAttributeType kODAttributeTypeResourceType;
extern const ODAttributeType kODAttributeTypeState;
extern const ODAttributeType kODAttributeTypeStreet;
extern const ODAttributeType kODAttributeTypeNameSuffix;
extern const ODAttributeType kODAttributeTypeURL;
extern const ODAttributeType kODAttributeTypeVFSOpts;
extern const ODAttributeType kODAttributeTypeAlias;
extern const ODAttributeType kODAttributeTypeAuthCredential;
extern const ODAttributeType kODAttributeTypeCopyTimestamp;
extern const ODAttributeType kODAttributeTypeDateRecordCreated;
extern const ODAttributeType kODAttributeTypeKerberosRealm;
extern const ODAttributeType kODAttributeTypeNTDomainComputerAccount;
extern const ODAttributeType kODAttributeTypeOriginalHomeDirectory;
extern const ODAttributeType kODAttributeTypeOriginalNFSHomeDirectory;
extern const ODAttributeType kODAttributeTypeOriginalNodeName;
extern const ODAttributeType kODAttributeTypePrimaryNTDomain;
extern const ODAttributeType kODAttributeTypePwdAgingPolicy;
extern const ODAttributeType kODAttributeTypeReadOnlyNode;
extern const ODAttributeType kODAttributeTypeTimePackage;
extern const ODAttributeType kODAttributeTypeTotalSize;
extern const ODAttributeType kODAttributeTypeAuthMethod;
extern const ODAttributeType kODAttributeTypeMetaNodeLocation;
extern const ODAttributeType kODAttributeTypeNodePath;
extern const ODAttributeType kODAttributeTypePlugInInfo;
extern const ODAttributeType kODAttributeTypeRecordType;
extern const ODAttributeType kODAttributeTypeSchema;
extern const ODAttributeType kODAttributeTypeSubNodes;
extern const ODAttributeType kODAttributeTypeNetGroupTriplet;
extern const ODAttributeType kODAttributeTypeSearchPath;
extern const ODAttributeType kODAttributeTypeSearchPolicy;
extern const ODAttributeType kODAttributeTypeAutomaticSearchPath;
extern const ODAttributeType kODAttributeTypeLocalOnlySearchPath;
extern const ODAttributeType kODAttributeTypeCustomSearchPath;
extern const ODAttributeType kODAttributeTypeNodeOptions API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeNodeSASLRealm API_AVAILABLE(macos(10.9));
extern const ODAttributeType kODAttributeTypeAdvertisedServices API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeLocaleRelay API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeLocaleSubnets API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeNetworkInterfaces API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeParentLocales API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypePrimaryLocale API_AVAILABLE(macos(10.7));
extern const ODAttributeType kODAttributeTypeBuildVersion;
extern const ODAttributeType kODAttributeTypeConfigAvailable;
extern const ODAttributeType kODAttributeTypeConfigFile;
extern const ODAttributeType kODAttributeTypeCoreFWVersion;
extern const ODAttributeType kODAttributeTypeFunctionalState;
extern const ODAttributeType kODAttributeTypeFWVersion;
extern const ODAttributeType kODAttributeTypePluginIndex;
extern const ODAttributeType kODAttributeTypeNumTableList;
extern const ODAttributeType kODAttributeTypeVersion;
extern const ODAttributeType kODAttributeTypePIDValue;
extern const ODAttributeType kODAttributeTypeProcessName;
extern const ODAttributeType kODAttributeTypeTotalRefCount;
extern const ODAttributeType kODAttributeTypeDirRefCount;
extern const ODAttributeType kODAttributeTypeNodeRefCount;
extern const ODAttributeType kODAttributeTypeRecRefCount;
extern const ODAttributeType kODAttributeTypeAttrListRefCount;
extern const ODAttributeType kODAttributeTypeAttrListValueRefCount;
extern const ODAttributeType kODAttributeTypeDirRefs;
extern const ODAttributeType kODAttributeTypeNodeRefs;
extern const ODAttributeType kODAttributeTypeRecRefs;
extern const ODAttributeType kODAttributeTypeAttrListRefs;
extern const ODAttributeType kODAttributeTypeAttrListValueRefs;
extern const ODAuthenticationType kODAuthenticationType2WayRandom;
extern const ODAuthenticationType kODAuthenticationType2WayRandomChangePasswd;
extern const ODAuthenticationType kODAuthenticationTypeAPOP;
extern const ODAuthenticationType kODAuthenticationTypeCRAM_MD5;
extern const ODAuthenticationType kODAuthenticationTypeChangePasswd;
extern const ODAuthenticationType kODAuthenticationTypeClearText;
extern const ODAuthenticationType kODAuthenticationTypeClearTextReadOnly;
extern const ODAuthenticationType kODAuthenticationTypeCrypt;
extern const ODAuthenticationType kODAuthenticationTypeDIGEST_MD5;
extern const ODAuthenticationType kODAuthenticationTypeDeleteUser;
extern const ODAuthenticationType kODAuthenticationTypeGetEffectivePolicy;
extern const ODAuthenticationType kODAuthenticationTypeGetGlobalPolicy;
extern const ODAuthenticationType kODAuthenticationTypeGetKerberosPrincipal;
extern const ODAuthenticationType kODAuthenticationTypeGetPolicy;
extern const ODAuthenticationType kODAuthenticationTypeGetUserData;
extern const ODAuthenticationType kODAuthenticationTypeGetUserName;
extern const ODAuthenticationType kODAuthenticationTypeKerberosTickets;
extern const ODAuthenticationType kODAuthenticationTypeMPPEPrimaryKeys;
extern const ODAuthenticationType kODAuthenticationTypeMPPEMasterKeys API_DEPRECATED("No longer supported.", macos(10.7, 12.0));
extern const ODAuthenticationType kODAuthenticationTypeMSCHAP2;
extern const ODAuthenticationType kODAuthenticationTypeNTLMv2;
extern const ODAuthenticationType kODAuthenticationTypeNTLMv2WithSessionKey;
extern const ODAuthenticationType kODAuthenticationTypeNewUser;
extern const ODAuthenticationType kODAuthenticationTypeNewUserWithPolicy;
extern const ODAuthenticationType kODAuthenticationTypeNodeNativeClearTextOK;
extern const ODAuthenticationType kODAuthenticationTypeNodeNativeNoClearText;
extern const ODAuthenticationType kODAuthenticationTypeReadSecureHash;
extern const ODAuthenticationType kODAuthenticationTypeSMBNTv2UserSessionKey;
extern const ODAuthenticationType kODAuthenticationTypeSMBWorkstationCredentialSessionKey;
extern const ODAuthenticationType kODAuthenticationTypeSMB_LM_Key;
extern const ODAuthenticationType kODAuthenticationTypeSMB_NT_Key;
extern const ODAuthenticationType kODAuthenticationTypeSMB_NT_UserSessionKey;
extern const ODAuthenticationType kODAuthenticationTypeSMB_NT_WithUserSessionKey;
extern const ODAuthenticationType kODAuthenticationTypeSecureHash API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
extern const ODAuthenticationType kODAuthenticationTypeSetCertificateHashAsCurrent API_AVAILABLE(macos(10.7));
extern const ODAuthenticationType kODAuthenticationTypeSetGlobalPolicy;
extern const ODAuthenticationType kODAuthenticationTypeSetLMHash;
extern const ODAuthenticationType kODAuthenticationTypeSetNTHash;
extern const ODAuthenticationType kODAuthenticationTypeSetPassword;
extern const ODAuthenticationType kODAuthenticationTypeSetPasswordAsCurrent;
extern const ODAuthenticationType kODAuthenticationTypeSetPolicy;
extern const ODAuthenticationType kODAuthenticationTypeSetPolicyAsCurrent;
extern const ODAuthenticationType kODAuthenticationTypeSetUserData;
extern const ODAuthenticationType kODAuthenticationTypeSetUserName;
extern const ODAuthenticationType kODAuthenticationTypeSetWorkstationPassword;
extern const ODAuthenticationType kODAuthenticationTypeWithAuthorizationRef;
extern const ODAuthenticationType kODAuthenticationTypeWriteSecureHash;
extern const ODPolicyType kODPolicyTypePasswordCannotBeAccountName API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordChangeRequired API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordHistory API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordMinimumNumberOfCharacters API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordMaximumNumberOfCharacters API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordMaximumAgeInMinutes API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordRequiresAlpha API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordRequiresMixedCase API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordRequiresNumeric API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordRequiresSymbol API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypePasswordSelfModification API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypeAccountExpiresOnDate API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypeAccountMaximumFailedLogins API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypeAccountMaximumMinutesUntilDisabled API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypeAccountMinutesUntilFailedLoginReset API_AVAILABLE(macos(10.9));
extern const ODPolicyType kODPolicyTypeAccountMaximumMinutesOfNonUse API_AVAILABLE(macos(10.9));

enum {
    kODExpirationTimeExpired = 0LL,
    kODExpirationTimeNeverExpires = -1LL
};
#ifdef __OBJC__
typedef NSString *ODPolicyKeyType;
#else
typedef CFStringRef ODPolicyKeyType;
#endif
extern const ODPolicyKeyType kODPolicyKeyIdentifier API_AVAILABLE(macos(10.10));
extern const ODPolicyKeyType kODPolicyKeyParameters API_AVAILABLE(macos(10.10));
extern const ODPolicyKeyType kODPolicyKeyContent API_AVAILABLE(macos(10.10));
extern const ODPolicyKeyType kODPolicyKeyContentDescription API_AVAILABLE(macos(10.11));
extern const ODPolicyKeyType kODPolicyKeyEvaluationDetails API_AVAILABLE(macos(10.11));
extern const ODPolicyKeyType kODPolicyKeyPolicySatisfied API_AVAILABLE(macos(10.11));
#ifdef __OBJC__
typedef NSString *ODPolicyCategoryType;
#else
typedef CFStringRef ODPolicyCategoryType;
#endif
extern ODPolicyCategoryType kODPolicyCategoryAuthentication API_AVAILABLE(macos(10.10));
extern ODPolicyCategoryType kODPolicyCategoryPasswordContent API_AVAILABLE(macos(10.10));
extern ODPolicyCategoryType kODPolicyCategoryPasswordChange API_AVAILABLE(macos(10.10));
#ifdef __OBJC__
typedef NSString *ODPolicyAttributeType;
#else
typedef CFStringRef ODPolicyAttributeType;
#endif
extern ODPolicyAttributeType kODPolicyAttributeRecordName API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeRecordType API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributePassword API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributePasswordHashes API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributePasswordHistory API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributePasswordHistoryDepth API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeCurrentDate API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeCurrentTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeCurrentTimeOfDay API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeCurrentDayOfWeek API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeFailedAuthentications API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeMaximumFailedAuthentications API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeLastFailedAuthenticationTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeLastAuthenticationTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeLastPasswordChangeTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeNewPasswordRequiredTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeCreationTime API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeExpiresEveryNDays API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeEnableOnDate API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeExpiresOnDate API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeEnableOnDayOfWeek API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeExpiresOnDayOfWeek API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeEnableAtTimeOfDay API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeExpiresAtTimeOfDay API_AVAILABLE(macos(10.10));
extern ODPolicyAttributeType kODPolicyAttributeDaysUntilExpiration API_AVAILABLE(macos(10.10));

enum ODFrameworkErrors {
    kODErrorSuccess = 0,
    kODErrorSessionLocalOnlyDaemonInUse = 1000,
    kODErrorSessionNormalDaemonInUse = 1001,
    kODErrorSessionDaemonNotRunning = 1002,
    kODErrorSessionDaemonRefused = 1003,
    kODErrorSessionProxyCommunicationError = 1100,
    kODErrorSessionProxyVersionMismatch = 1101,
    kODErrorSessionProxyIPUnreachable = 1102,
    kODErrorSessionProxyUnknownHost = 1103,
    kODErrorNodeUnknownName = 2000,
    kODErrorNodeUnknownType = 2001,
    kODErrorNodeDisabled = 2002,
    kODErrorNodeConnectionFailed = 2100,
    kODErrorNodeUnknownHost = 2200,
    kODErrorQuerySynchronize = 3000,
    kODErrorQueryInvalidMatchType = 3100,
    kODErrorQueryUnsupportedMatchType = 3101,
    kODErrorQueryTimeout = 3102,
    kODErrorRecordReadOnlyNode = 4000,
    kODErrorRecordPermissionError = 4001,
    kODErrorRecordParameterError = 4100,
    kODErrorRecordInvalidType = 4101,
    kODErrorRecordAlreadyExists = 4102,
    kODErrorRecordTypeDisabled = 4103,
    kODErrorRecordNoLongerExists = 4104,
    kODErrorRecordAttributeUnknownType = 4200,
    kODErrorRecordAttributeNotFound = 4201,
    kODErrorRecordAttributeValueSchemaError = 4202,
    kODErrorRecordAttributeValueNotFound = 4203,
    kODErrorCredentialsInvalid = 5000,
    kODErrorCredentialsMethodNotSupported = 5100,
    kODErrorCredentialsNotAuthorized = 5101,
    kODErrorCredentialsParameterError = 5102,
    kODErrorCredentialsOperationFailed = 5103,
    kODErrorCredentialsServerUnreachable = 5200,
    kODErrorCredentialsServerNotFound = 5201,
    kODErrorCredentialsServerError = 5202,
    kODErrorCredentialsServerTimeout = 5203,
    kODErrorCredentialsContactPrimary = 5204,
    kODErrorCredentialsContactMaster API_DEPRECATED("No longer supported.", macos(10.7, 10.7)) = kODErrorCredentialsContactPrimary,
    kODErrorCredentialsServerCommunicationError = 5205,
    kODErrorCredentialsAccountNotFound = 5300,
    kODErrorCredentialsAccountDisabled = 5301,
    kODErrorCredentialsAccountExpired = 5302,
    kODErrorCredentialsAccountInactive = 5303,
    kODErrorCredentialsAccountTemporarilyLocked = 5304,
    kODErrorCredentialsAccountLocked = 5305,
    kODErrorCredentialsPasswordExpired = 5400,
    kODErrorCredentialsPasswordChangeRequired = 5401,
    kODErrorCredentialsPasswordQualityFailed = 5402,
    kODErrorCredentialsPasswordTooShort = 5403,
    kODErrorCredentialsPasswordTooLong = 5404,
    kODErrorCredentialsPasswordNeedsLetter = 5405,
    kODErrorCredentialsPasswordNeedsDigit = 5406,
    kODErrorCredentialsPasswordChangeTooSoon = 5407,
    kODErrorCredentialsPasswordUnrecoverable = 5408,
    kODErrorCredentialsInvalidLogonHours = 5500,
    kODErrorCredentialsInvalidComputer = 5501,
    kODErrorPolicyUnsupported = 6000,
    kODErrorPolicyOutOfRange = 6001,
    kODErrorPluginOperationNotSupported = 10000,
    kODErrorPluginError = 10001,
    kODErrorDaemonError = 10002,
    kODErrorPluginOperationTimeout = 10003
};
extern ODErrorUserInfoKeyType kODBackOffSeconds API_AVAILABLE(macos(10.15));

#ifdef __cplusplus
}
#endif
