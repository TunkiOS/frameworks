#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFData.h>
#include <CoreFoundation/CFError.h>
#include <Security/SecBase.h>
#include <Security/SecTrust.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kSecQWACTLSBindingErrorDomain API_AVAILABLE(anyappleos(27.3));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SecQWACTLSBindingError : CFIndex;
typedef enum SecQWACTLSBindingError SecQWACTLSBindingError;

enum SecQWACTLSBindingError : CFIndex {
    kSecQWACTLSBindingErrorUnavailable = 1,
    kSecQWACTLSBindingErrorMalformed = 2,
    kSecQWACTLSBindingErrorProfile = 3,
    kSecQWACTLSBindingErrorSignature = 4,
    kSecQWACTLSBindingErrorCertificate = 5,
    kSecQWACTLSBindingErrorNotBound = 6,
    kSecQWACTLSBindingErrorExpired = 7
};
#else
typedef CFIndex SecQWACTLSBindingError;

enum {
    kSecQWACTLSBindingErrorUnavailable = 1,
    kSecQWACTLSBindingErrorMalformed = 2,
    kSecQWACTLSBindingErrorProfile = 3,
    kSecQWACTLSBindingErrorSignature = 4,
    kSecQWACTLSBindingErrorCertificate = 5,
    kSecQWACTLSBindingErrorNotBound = 6,
    kSecQWACTLSBindingErrorExpired = 7
};
#endif
__attribute__((cf_returns_retained)) SecTrustRef SecTrustCreateAndVerifyQWACTLSBinding(CFDataRef _Nonnull bindingData, SecTrustRef _Nonnull tlsTrust, __attribute__((cf_returns_retained)) CFErrorRef _Nullable *error) API_AVAILABLE(anyappleos(27.3));

#ifdef __cplusplus
}
#endif
