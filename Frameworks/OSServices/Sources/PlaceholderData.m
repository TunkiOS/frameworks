// The constants OSServices exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <OSServices/OSServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

const CFStringRef kCSIdentityErrorDomain = CFSTR("CSIdentityErrorDomain");
const CFStringRef kCSIdentityGeneratePosixName = CFSTR("");
CFStringRef kWSDebugIncomingBody = CFSTR("/WSDebugInBody");
CFStringRef kWSDebugIncomingHeaders = CFSTR("/WSDebugInHeaders");
CFStringRef kWSDebugOutgoingBody = CFSTR("/WSDebugOutBody");
CFStringRef kWSDebugOutgoingHeaders = CFSTR("/WSDebugOutHeaders");
CFStringRef kWSFaultCode = CFSTR("/FaultCode");
CFStringRef kWSFaultExtra = CFSTR("/FaultExtra");
CFStringRef kWSFaultString = CFSTR("/FaultString");
CFStringRef kWSHTTPExtraHeaders = CFSTR("/WSHTTPExtraHeaders");
CFStringRef kWSHTTPFollowsRedirects = CFSTR("/WSHTTPFollowsRedirects");
CFStringRef kWSHTTPMessage = CFSTR("/kWSHTTPMessage");
CFStringRef kWSHTTPProxy = CFSTR("/WSHTTPProxy");
CFStringRef kWSHTTPResponseMessage = CFSTR("/kWSHTTPResponseMessage");
CFStringRef kWSHTTPVersion = CFSTR("/WSHTTPVersion");
CFStringRef kWSMethodInvocationResult = CFSTR("/Result");
CFStringRef kWSMethodInvocationResultParameterName = CFSTR("/WSResultParamName");
CFStringRef kWSMethodInvocationTimeoutValue = CFSTR("kWSMethodInvocationTimeoutValue");
CFStringRef kWSNetworkStreamFaultString = CFSTR("/CFStreamFault");
CFStringRef kWSRecordNamespaceURI = CFSTR("/WSRecordNamespaceURI");
CFStringRef kWSRecordParameterOrder = CFSTR("/WSRecordParamOrder");
CFStringRef kWSRecordType = CFSTR("/WSRecordType");
CFStringRef kWSSOAP1999Protocol = CFSTR("SOAP-1999");
CFStringRef kWSSOAP2001Protocol = CFSTR("SOAP-2001");
CFStringRef kWSSOAPBodyEncodingStyle = CFSTR("/WSSOAPBodyEncodingStyle");
CFStringRef kWSSOAPMessageHeaders = CFSTR("/WSHTTPMessageHeaders");
CFStringRef kWSSOAPMethodNamespaceURI = CFSTR("/WSSOAPMethodNamespaceURI");
CFStringRef kWSSOAPStyleDoc = CFSTR("doc");
CFStringRef kWSSOAPStyleRPC = CFSTR("rpc");
CFStringRef kWSStreamErrorDomain = CFSTR("domain");
CFStringRef kWSStreamErrorError = CFSTR("error");
CFStringRef kWSStreamErrorMessage = CFSTR("msg");
CFStringRef kWSXMLRPCProtocol = CFSTR("XML-RPC");
