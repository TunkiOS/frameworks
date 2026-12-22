// The constants VideoSubscriberAccount exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <VideoSubscriberAccount/VideoSubscriberAccount.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

const VSAccountProviderAuthenticationScheme VSAccountProviderAuthenticationSchemeAPI = @"API";
const VSAccountProviderAuthenticationScheme VSAccountProviderAuthenticationSchemeSAML = @"SAML";
const VSCheckAccessOption VSCheckAccessOptionPrompt = @"VSCheckAccessOptionPrompt";
const NSErrorDomain VSErrorDomain = @"VSErrorDomain";
const NSErrorUserInfoKey VSErrorInfoKeyAccountProviderResponse = @"VSErrorInfoKeyAccountProviderResponse";
const NSErrorUserInfoKey VSErrorInfoKeySAMLResponse = @"VSErrorInfoKeySAMLResponse";
const NSErrorUserInfoKey VSErrorInfoKeySAMLResponseStatus = @"VSErrorInfoKeySAMLResponseStatus";
const NSErrorUserInfoKey VSErrorInfoKeyUnsupportedProviderIdentifier = @"VSErrorInfoKeyUnsupportedProviderIdentifier";
