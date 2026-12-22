#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/types.h>
#include <Kerberos/krb5.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kerberosVersion_Any = 0,
    kerberosVersion_V4 = 1,
    kerberosVersion_V5 = 2,
    kerberosVersion_All = 4294967295U
};
typedef int32_t KLEKerberosVersion;

enum {
    loginLibrary_LoginDialog,
    loginLibrary_OptionsDialog,
    loginLibrary_ChangePasswordDialog,
    loginLibrary_ProgressDialog,
    loginLibrary_PrompterDialog,
    loginLibrary_UnknownDialog = -1
};
typedef int32_t KLEDialogIdentifiers;

enum {
    loginOption_LoginName = 'name',
    loginOption_LoginInstance = 'inst',
    loginOption_RememberPrincipal = 'prin',
    loginOption_RememberExtras = 'extr',
    loginOption_MinimalTicketLifetime = '-lif',
    loginOption_MaximalTicketLifetime = '+lif',
    loginOption_DefaultTicketLifetime = '0lif',
    loginOption_DefaultRenewableTicket = '0rtx',
    loginOption_MinimalRenewableLifetime = '-rlf',
    loginOption_MaximalRenewableLifetime = '+rlf',
    loginOption_DefaultRenewableLifetime = '0rlf',
    loginOption_DefaultForwardableTicket = '0fwd',
    loginOption_DefaultProxiableTicket = '0prx',
    loginOption_DefaultAddresslessTicket = '0adr'
};
typedef int32_t KLEDefaultLoginOptions;

enum {
    realmList_Start = 0,
    realmList_End = 65535
};
typedef int32_t KLERealmListIndexes;

#define klFirstError 19276
#define klLastError 19876

enum {
    klNoErr = 0,
    klParameterErr = 19276,
    klBadPrincipalErr,
    klBadPasswordErr,
    klBadLoginOptionsErr,
    klInvalidVersionErr,
    klCapsLockErr,
    klBadV5ContextErr,
    klBufferTooSmallErr = 19376,
    klBufferTooLargeErr,
    klInvalidOptionErr,
    klBadOptionValueErr,
    klUserCanceledErr = 19476,
    klMemFullErr,
    klPreferencesReadErr,
    klPreferencesWriteErr,
    klV5InitializationFailedErr,
    klPrincipalDoesNotExistErr,
    klSystemDefaultDoesNotExistErr,
    klCredentialsExpiredErr,
    klNoRealmsErr,
    klRealmDoesNotExistErr,
    klNoCredentialsErr,
    klCredentialsBadAddressErr,
    klCacheDoesNotExistErr,
    klNoHostnameErr,
    klCredentialsNeedValidationErr,
    klPasswordMismatchErr = 19576,
    klInsecurePasswordErr,
    klPasswordChangeFailedErr,
    klCantContactServerErr = 19776,
    klCantDisplayUIErr,
    klServerInsecureErr
};
typedef int32_t KLEStatus;
typedef int32_t KLStatus;
typedef u_int32_t KLKerberosVersion;
typedef u_int32_t KLDefaultLoginOption;
typedef u_int32_t KLLoginMode;
typedef u_int32_t KLDialogIdentifier;
typedef u_int32_t KLIndex;
typedef u_int32_t KLLifetime;
typedef u_int32_t KLTime;
typedef u_int32_t KLSize;
typedef u_int32_t KLRefCon;
typedef int8_t KLBoolean;
typedef int16_t KLSInt16;
typedef void (*KLIdleCallback)(KLRefCon);
struct kim_identity_opaque;
typedef struct kim_identity_opaque *KLPrincipal;
struct kim_options_opaque;
typedef struct kim_options_opaque *KLLoginOptions;
KLStatus KLAcquireTickets(KLPrincipal inPrincipal, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewTickets(KLPrincipal inPrincipal, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetApplicationOptions(const void *inAppOptions) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetApplicationOptions(void *outAppOptions) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLDestroyTickets(KLPrincipal inPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLChangePassword(KLPrincipal inPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireInitialTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewInitialTicketsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewInitialTicketCredentialsWithPassword(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inPassword, krb5_context inV5Context, KLBoolean *outGotV4Credentials, KLBoolean *outGotV5Credentials, void *outV4Credentials, krb5_creds *outV5Credentials) __attribute__((deprecated("No longer supported.")));
KLStatus KLStoreNewInitialTicketCredentials(KLPrincipal inPrincipal, krb5_context inV5Context, void *inV4Credentials, krb5_creds *inV5Credentials, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLVerifyInitialTickets(KLPrincipal inPrincipal, KLBoolean inFailIfNoHostKey, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLVerifyInitialTicketCredentials(void *inV4Credentials, krb5_creds *inV5Credentials, KLBoolean inFailIfNoHostKey) __attribute__((deprecated("No longer supported.")));
KLStatus KLAcquireNewInitialTicketsWithKeytab(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, const char *inKeytabName, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLRenewInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLValidateInitialTickets(KLPrincipal inPrincipal, KLLoginOptions inLoginOptions, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLLastChangedTime(KLTime *outLastChangedTime) __attribute__((deprecated("No longer supported.")));
KLStatus KLCacheHasValidTickets(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLBoolean *outFoundValidTickets, KLPrincipal *outPrincipal, char **outCredCacheName) __attribute__((deprecated("No longer supported.")));
KLStatus KLTicketStartTime(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLTime *outStartTime) __attribute__((deprecated("No longer supported.")));
KLStatus KLTicketExpirationTime(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, KLTime *outExpirationTime) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetSystemDefaultCache(KLPrincipal inPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLHandleError(KLStatus inError, KLDialogIdentifier inDialogIdentifier, KLBoolean inShowAlert) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetErrorString(KLStatus inError, char **outErrorString) __attribute__((deprecated("No longer supported.")));
KLStatus KLCancelAllDialogs(void) __attribute__((deprecated("No longer supported.")));
KLStatus KLChangePasswordWithPasswords(KLPrincipal inPrincipal, const char *inOldPassword, const char *inNewPassword, KLBoolean *outRejected, char **outRejectionError, char **outRejectionDescription) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetIdleCallback(const KLIdleCallback inCallback, const KLRefCon inRefCon) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetIdleCallback(KLIdleCallback *inCallback, KLRefCon *inRefCon) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetDefaultLoginOption(const KLDefaultLoginOption inOption, void *ioBuffer, KLSize *ioBufferSize) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetDefaultLoginOption(const KLDefaultLoginOption inOption, const void *inBuffer, const KLSize inBufferSize) __attribute__((deprecated("No longer supported.")));
KLStatus KLFindKerberosRealmByName(const char *inRealmName, KLIndex *outIndex) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetKerberosRealm(KLIndex inIndex, char **outRealmName) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetKerberosRealm(KLIndex inIndex, const char *inRealmName) __attribute__((deprecated("No longer supported.")));
KLStatus KLRemoveKerberosRealm(KLIndex inIndex) __attribute__((deprecated("No longer supported.")));
KLStatus KLInsertKerberosRealm(KLIndex inInsertBeforeIndex, const char *inRealmName) __attribute__((deprecated("No longer supported.")));
KLStatus KLRemoveAllKerberosRealms(void) __attribute__((deprecated("No longer supported.")));
KLSize KLCountKerberosRealms(void) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetKerberosDefaultRealm(KLIndex *outIndex) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetKerberosDefaultRealmByName(char **outRealmName) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetKerberosDefaultRealm(KLIndex inIndex) __attribute__((deprecated("No longer supported.")));
KLStatus KLSetKerberosDefaultRealmByName(const char *inRealm) __attribute__((deprecated("No longer supported.")));
KLStatus KLCreatePrincipalFromTriplet(const char *inName, const char *inInstance, const char *inRealm, KLPrincipal *outPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLCreatePrincipalFromString(const char *inFullPrincipal, KLKerberosVersion inKerberosVersion, KLPrincipal *outPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLCreatePrincipalFromKerberos5Principal(krb5_principal inKerberos5Principal, KLPrincipal *outPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLCreatePrincipalFromPrincipal(KLPrincipal inPrincipal, KLPrincipal *outPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetTripletFromPrincipal(KLPrincipal inPrincipal, char **outName, char **outInstance, char **outRealm) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetStringFromPrincipal(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, char **outFullPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLGetDisplayStringFromPrincipal(KLPrincipal inPrincipal, KLKerberosVersion inKerberosVersion, char **outFullPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLComparePrincipal(KLPrincipal inFirstPrincipal, KLPrincipal inSecondPrincipal, KLBoolean *outAreEquivalent) __attribute__((deprecated("No longer supported.")));
KLStatus KLDisposePrincipal(KLPrincipal inPrincipal) __attribute__((deprecated("No longer supported.")));
KLStatus KLCreateLoginOptions(KLLoginOptions *outOptions) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetTicketLifetime(KLLoginOptions ioOptions, KLLifetime inTicketLifetime) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetForwardable(KLLoginOptions ioOptions, KLBoolean inForwardable) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetProxiable(KLLoginOptions ioOptions, KLBoolean inProxiable) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetRenewableLifetime(KLLoginOptions ioOptions, KLLifetime inRenewableLifetime) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetAddressless(KLLoginOptions ioOptions, KLBoolean inAddressless) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetTicketStartTime(KLLoginOptions ioOptions, KLTime inStartTime) __attribute__((deprecated("No longer supported.")));
KLStatus KLLoginOptionsSetServiceName(KLLoginOptions ioOptions, const char *inServiceName) __attribute__((deprecated("No longer supported.")));
KLStatus KLDisposeLoginOptions(KLLoginOptions ioOptions) __attribute__((deprecated("No longer supported.")));
KLStatus KLDisposeString(char *inStringToDispose) __attribute__((deprecated("No longer supported.")));

#ifdef __cplusplus
}
#endif
