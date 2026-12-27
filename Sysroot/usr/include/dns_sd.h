/*
 * Finding services on the network, and saying what this machine offers: DNS
 * as RFC 6762 and RFC 6763 use it. See "DNS Service Discovery C" in Apple's
 * documentation. A request gives a reference and is answered by calls of the
 * program's function, on the queue DNSServiceSetDispatchQueue() names or
 * from DNSServiceProcessResult(), until the reference is deallocated.
 */
#ifndef _SYSROOT_DNS_SD_H
#define _SYSROOT_DNS_SD_H

#include <dispatch/dispatch.h>
#include <stddef.h>
#include <stdint.h>
#include <sys/cdefs.h>
#include <sys/types.h>

/* The version of the interface, for a program to compare. */
#define _DNS_SD_H 3111060012
#define _DNS_SD_LIBDISPATCH 1
#define DNSSD_API /* how a callback is called: as any other function */

struct sockaddr;

/* A request, a record that one made, and the socket of a connection. */
typedef struct _DNSServiceRef_t *DNSServiceRef;
typedef struct _DNSRecordRef_t *DNSRecordRef;
typedef int dnssd_sock_t;

typedef uint32_t DNSServiceFlags;
typedef uint32_t DNSServiceProtocol;
typedef int32_t DNSServiceErrorType;

/* Flags. Some are for requests, some for replies, and some mean one thing
 * in each. */
enum {
    /* Of a reply: another is ready, and this adds something rather than
     * taking it away. */
    kDNSServiceFlagsMoreComing = 0x1,
    kDNSServiceFlagsAdd = 0x2,
    kDNSServiceFlagsDefault = 0x4,

    /* Of a request on a shared connection: keep it until more are made. */
    kDNSServiceFlagsQueueRequest = 0x1,
    kDNSServiceFlagsAutoTrigger = 0x1,

    /* Of what is registered: its name must not change, others may have
     * records of that name too, or none may. */
    kDNSServiceFlagsNoAutoRename = 0x8,
    kDNSServiceFlagsShared = 0x10,
    kDNSServiceFlagsUnique = 0x20,
    kDNSServiceFlagsForce = 0x800,
    kDNSServiceFlagsKnownUnique = 0x800,
    kDNSServiceFlagsAllowRemoteQuery = 0x200,

    /* Which domains to list. */
    kDNSServiceFlagsBrowseDomains = 0x40,
    kDNSServiceFlagsRegistrationDomains = 0x80,

    /* How to ask: until told to stop, by multicast in any domain, telling of
     * aliases met on the way, for a limited time, for a unicast answer, and
     * only what can be reached. */
    kDNSServiceFlagsLongLivedQuery = 0x100,
    kDNSServiceFlagsForceMulticast = 0x400,
    kDNSServiceFlagsReturnIntermediates = 0x1000,
    kDNSServiceFlagsShareConnection = 0x4000,
    kDNSServiceFlagsSuppressUnusable = 0x8000,
    kDNSServiceFlagsTimeout = 0x10000,
    kDNSServiceFlagsUnicastResponse = 0x400000,
    kDNSServiceFlagsWakeOnResolve = 0x40000,
    kDNSServiceFlagsBackgroundTrafficClass = 0x80000,
    kDNSServiceFlagsWakeOnlyService = 0x1000000,

    /* Between nearby devices too, without a network. */
    kDNSServiceFlagsIncludeP2P = 0x20000,
    kDNSServiceFlagsIncludeAWDL = 0x100000,

    /* DNSSEC: ask for it, and what came of it. */
    kDNSServiceFlagsEnableDNSSEC = 0x200000,
    kDNSServiceFlagsValidate = 0x200000,
    kDNSServiceFlagsValidateOptional = 0x800000,
    kDNSServiceFlagsSecure = 0x200010,
    kDNSServiceFlagsInsecure = 0x200020,
    kDNSServiceFlagsBogus = 0x200040,
    kDNSServiceFlagsIndeterminate = 0x200080,

    /* Tell only that there are some, not each. */
    kDNSServiceFlagsThresholdOne = 0x2000000,
    kDNSServiceFlagsThresholdReached = 0x2000000,
    kDNSServiceFlagsThresholdFinder = 0x4000000,

    /* Answers the system had already, and those past their time. */
    kDNSServiceFlagAnsweredFromCache = 0x40000000,
    kDNSServiceFlagsAllowExpiredAnswers = 0x80000000,
    kDNSServiceFlagsExpiredAnswer = 0x80000000
};

/* Kinds of address to look up, and of port to map. */
enum {
    kDNSServiceProtocol_IPv4 = 0x1,
    kDNSServiceProtocol_IPv6 = 0x2,
    kDNSServiceProtocol_UDP = 0x10,
    kDNSServiceProtocol_TCP = 0x20
};

/* Records' class and types, by the numbers IANA gives them. */
enum {
    kDNSServiceClass_IN = 1
};
enum {
    kDNSServiceType_A = 1,
    kDNSServiceType_NS = 2,
    kDNSServiceType_MD = 3,
    kDNSServiceType_MF = 4,
    kDNSServiceType_CNAME = 5,
    kDNSServiceType_SOA = 6,
    kDNSServiceType_MB = 7,
    kDNSServiceType_MG = 8,
    kDNSServiceType_MR = 9,
    kDNSServiceType_NULL = 10,
    kDNSServiceType_WKS = 11,
    kDNSServiceType_PTR = 12,
    kDNSServiceType_HINFO = 13,
    kDNSServiceType_MINFO = 14,
    kDNSServiceType_MX = 15,
    kDNSServiceType_TXT = 16,
    kDNSServiceType_RP = 17,
    kDNSServiceType_AFSDB = 18,
    kDNSServiceType_X25 = 19,
    kDNSServiceType_ISDN = 20,
    kDNSServiceType_RT = 21,
    kDNSServiceType_NSAP = 22,
    kDNSServiceType_NSAP_PTR = 23,
    kDNSServiceType_SIG = 24,
    kDNSServiceType_KEY = 25,
    kDNSServiceType_PX = 26,
    kDNSServiceType_GPOS = 27,
    kDNSServiceType_AAAA = 28,
    kDNSServiceType_LOC = 29,
    kDNSServiceType_NXT = 30,
    kDNSServiceType_EID = 31,
    kDNSServiceType_NIMLOC = 32,
    kDNSServiceType_SRV = 33,
    kDNSServiceType_ATMA = 34,
    kDNSServiceType_NAPTR = 35,
    kDNSServiceType_KX = 36,
    kDNSServiceType_CERT = 37,
    kDNSServiceType_A6 = 38,
    kDNSServiceType_DNAME = 39,
    kDNSServiceType_SINK = 40,
    kDNSServiceType_OPT = 41,
    kDNSServiceType_APL = 42,
    kDNSServiceType_DS = 43,
    kDNSServiceType_SSHFP = 44,
    kDNSServiceType_IPSECKEY = 45,
    kDNSServiceType_RRSIG = 46,
    kDNSServiceType_NSEC = 47,
    kDNSServiceType_DNSKEY = 48,
    kDNSServiceType_DHCID = 49,
    kDNSServiceType_NSEC3 = 50,
    kDNSServiceType_NSEC3PARAM = 51,
    kDNSServiceType_HIP = 55,
    kDNSServiceType_SVCB = 64,
    kDNSServiceType_HTTPS = 65,
    kDNSServiceType_SPF = 99,
    kDNSServiceType_UINFO = 100,
    kDNSServiceType_UID = 101,
    kDNSServiceType_GID = 102,
    kDNSServiceType_UNSPEC = 103,
    kDNSServiceType_TKEY = 249,
    kDNSServiceType_TSIG = 250,
    kDNSServiceType_IXFR = 251,
    kDNSServiceType_AXFR = 252,
    kDNSServiceType_MAILB = 253,
    kDNSServiceType_MAILA = 254,
    kDNSServiceType_ANY = 255
};

/* Errors; there is none numbered -65546. */
enum {
    kDNSServiceErr_NoError = 0,
    kDNSServiceErr_Unknown = -65537,
    kDNSServiceErr_NoSuchName = -65538,
    kDNSServiceErr_NoMemory = -65539,
    kDNSServiceErr_BadParam = -65540,
    kDNSServiceErr_BadReference = -65541,
    kDNSServiceErr_BadState = -65542,
    kDNSServiceErr_BadFlags = -65543,
    kDNSServiceErr_Unsupported = -65544,
    kDNSServiceErr_NotInitialized = -65545,
    kDNSServiceErr_AlreadyRegistered = -65547,
    kDNSServiceErr_NameConflict = -65548,
    kDNSServiceErr_Invalid = -65549,
    kDNSServiceErr_Firewall = -65550,
    kDNSServiceErr_Incompatible = -65551,
    kDNSServiceErr_BadInterfaceIndex = -65552,
    kDNSServiceErr_Refused = -65553,
    kDNSServiceErr_NoSuchRecord = -65554,
    kDNSServiceErr_NoAuth = -65555,
    kDNSServiceErr_NoSuchKey = -65556,
    kDNSServiceErr_NATTraversal = -65557,
    kDNSServiceErr_DoubleNAT = -65558,
    kDNSServiceErr_BadTime = -65559,
    kDNSServiceErr_BadSig = -65560,
    kDNSServiceErr_BadKey = -65561,
    kDNSServiceErr_Transient = -65562,
    kDNSServiceErr_ServiceNotRunning = -65563,
    kDNSServiceErr_NATPortMappingUnsupported = -65564,
    kDNSServiceErr_NATPortMappingDisabled = -65565,
    kDNSServiceErr_NoRouter = -65566,
    kDNSServiceErr_PollingMode = -65567,
    kDNSServiceErr_Timeout = -65568,
    kDNSServiceErr_DefunctConnection = -65569,
    kDNSServiceErr_PolicyDenied = -65570,
    kDNSServiceErr_NotPermitted = -65571,
    kDNSServiceErr_StaleData = -65572,
    kDNSServiceErr_AWDLTimeout = -65573
};

/* Room for a service's name, and for a full name with its escapes; each
 * with the zero at the end. */
#define kDNSServiceMaxServiceName 64
#define kDNSServiceMaxDomainName 1009

/* Which interface: one by its index (if_nametoindex(3)), or one of these. */
#define kDNSServiceInterfaceIndexAny 0
#define kDNSServiceInterfaceIndexLocalOnly ((uint32_t)-1)
#define kDNSServiceInterfaceIndexUnicast ((uint32_t)-2)
#define kDNSServiceInterfaceIndexP2P ((uint32_t)-3)
#define kDNSServiceInterfaceIndexBLE ((uint32_t)-4)
#define kDNSServiceInterfaceIndexInfra ((uint32_t)-5)

/* What a program can ask of the system's responder: its version. */
#define kDNSServiceProperty_DaemonVersion "DaemonVersion"

/* A TXT record being made; its bytes are the library's. */
typedef union _TXTRecordRef_t {
    char PrivateData[16];
    char *ForceNaturalAlignment;
} TXTRecordRef;

/* What calls back. The last argument is what the request was given. */
typedef void (*DNSServiceDomainEnumReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                          const char *domain, void *);
typedef void (*DNSServiceRegisterReply)(DNSServiceRef, DNSServiceFlags, DNSServiceErrorType, const char *name,
                                        const char *type, const char *domain, void *);
typedef void (*DNSServiceBrowseReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                      const char *name, const char *type, const char *domain, void *);
typedef void (*DNSServiceResolveReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                       const char *full_name, const char *host, uint16_t network_port,
                                       uint16_t text_length, const unsigned char *text, void *);
typedef void (*DNSServiceQueryRecordReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                           const char *full_name, uint16_t type, uint16_t record_class,
                                           uint16_t length, const void *data, uint32_t lifetime, void *);
typedef void (*DNSServiceGetAddrInfoReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                           const char *host, const struct sockaddr *, uint32_t lifetime, void *);
typedef void (*DNSServiceRegisterRecordReply)(DNSServiceRef, DNSRecordRef, DNSServiceFlags, DNSServiceErrorType, void *);
typedef void (*DNSServiceNATPortMappingReply)(DNSServiceRef, DNSServiceFlags, uint32_t interface, DNSServiceErrorType,
                                              uint32_t network_address, DNSServiceProtocol, uint16_t inner_port,
                                              uint16_t outer_port, uint32_t lifetime, void *);
typedef void (*DNSServiceSleepKeepaliveReply)(DNSServiceRef, DNSServiceErrorType, void *);

/* What a request can have beside its arguments; and what to do about IPv6
 * addresses when a host has none. */
typedef struct DNSServiceAttribute_s DNSServiceAttribute;
typedef DNSServiceAttribute *DNSServiceAttributeRef;
typedef enum __attribute__((__enum_extensibility__(open))) : uint32_t {
    kDNSServiceAAAAPolicyNone = 0,
    kDNSServiceAAAAPolicyFallback = 1
} DNSServiceAAAAPolicy;

__BEGIN_DECLS

DNSServiceErrorType DNSServiceGetProperty(const char *property, void *result, uint32_t *size);

/* A request's reference: where its replies come, and its end. */
dnssd_sock_t DNSServiceRefSockFD(DNSServiceRef);
DNSServiceErrorType DNSServiceProcessResult(DNSServiceRef);
DNSServiceErrorType DNSServiceSetDispatchQueue(DNSServiceRef, dispatch_queue_t);
void DNSServiceRefDeallocate(DNSServiceRef);

/* A connection for several requests to share. */
DNSServiceErrorType DNSServiceCreateConnection(DNSServiceRef *);
DNSServiceErrorType DNSServiceSendQueuedRequests(DNSServiceRef _Nullable);

/* Domains, and the services in one. */
DNSServiceErrorType DNSServiceEnumerateDomains(DNSServiceRef *, DNSServiceFlags, uint32_t interface,
                                               DNSServiceDomainEnumReply, void *);
DNSServiceErrorType DNSServiceBrowse(DNSServiceRef *, DNSServiceFlags, uint32_t interface, const char *type,
                                     const char *domain, DNSServiceBrowseReply, void *);
DNSServiceErrorType DNSServiceResolve(DNSServiceRef *, DNSServiceFlags, uint32_t interface, const char *name,
                                      const char *type, const char *domain, DNSServiceResolveReply, void *);

/* Offering a service. */
DNSServiceErrorType DNSServiceRegister(DNSServiceRef *, DNSServiceFlags, uint32_t interface, const char *name,
                                       const char *type, const char *domain, const char *host, uint16_t network_port,
                                       uint16_t text_length, const void *text, DNSServiceRegisterReply, void *);

/* Records: more of a service's, a changed one, and any a program likes. */
DNSServiceErrorType DNSServiceAddRecord(DNSServiceRef, DNSRecordRef *, DNSServiceFlags, uint16_t type, uint16_t length,
                                        const void *data, uint32_t lifetime);
DNSServiceErrorType DNSServiceUpdateRecord(DNSServiceRef, DNSRecordRef, DNSServiceFlags, uint16_t length,
                                           const void *data, uint32_t lifetime);
DNSServiceErrorType DNSServiceRemoveRecord(DNSServiceRef, DNSRecordRef, DNSServiceFlags);
DNSServiceErrorType DNSServiceRegisterRecord(DNSServiceRef, DNSRecordRef *, DNSServiceFlags, uint32_t interface,
                                             const char *full_name, uint16_t type, uint16_t record_class,
                                             uint16_t length, const void *data, uint32_t lifetime,
                                             DNSServiceRegisterRecordReply, void *);

/* Looking up records and addresses, and doubting an answer. */
DNSServiceErrorType DNSServiceQueryRecord(DNSServiceRef *, DNSServiceFlags, uint32_t interface, const char *full_name,
                                          uint16_t type, uint16_t record_class, DNSServiceQueryRecordReply, void *);
DNSServiceErrorType DNSServiceGetAddrInfo(DNSServiceRef *, DNSServiceFlags, uint32_t interface, DNSServiceProtocol,
                                          const char *host, DNSServiceGetAddrInfoReply, void *);
DNSServiceErrorType DNSServiceReconfirmRecord(DNSServiceFlags, uint32_t interface, const char *full_name, uint16_t type,
                                              uint16_t record_class, uint16_t length, const void *data);

/* Reaching this machine through a router, and while it sleeps. */
DNSServiceErrorType DNSServiceNATPortMappingCreate(DNSServiceRef *, DNSServiceFlags, uint32_t interface,
                                                   DNSServiceProtocol, uint16_t inner_port, uint16_t outer_port,
                                                   uint32_t lifetime, DNSServiceNATPortMappingReply, void *);
DNSServiceErrorType DNSServiceSleepKeepalive(DNSServiceRef *, DNSServiceFlags, int socket, unsigned int timeout,
                                             DNSServiceSleepKeepaliveReply, void *);

/* Ends the link that a request with kDNSServiceFlagsIncludeP2P made. */
DNSServiceErrorType PeerConnectionRelease(DNSServiceFlags, const char *name, const char *type, const char *domain);

/* A full name from its parts, escaped, in kDNSServiceMaxDomainName bytes. */
DNSServiceErrorType DNSServiceConstructFullName(char *const full_name, const char *const name, const char *const type,
                                                const char *const domain);

/* Making the data of a TXT record: keys with values. */
void TXTRecordCreate(TXTRecordRef *, uint16_t size, void *buffer);
void TXTRecordDeallocate(TXTRecordRef *);
DNSServiceErrorType TXTRecordSetValue(TXTRecordRef *, const char *key, uint8_t length, const void *value);
DNSServiceErrorType TXTRecordRemoveValue(TXTRecordRef *, const char *key);
uint16_t TXTRecordGetLength(const TXTRecordRef *);
const void *TXTRecordGetBytesPtr(const TXTRecordRef *);

/* Reading such data. */
int TXTRecordContainsKey(uint16_t size, const void *text, const char *key);
const void *TXTRecordGetValuePtr(uint16_t size, const void *text, const char *key, uint8_t *length);
uint16_t TXTRecordGetCount(uint16_t size, const void *text);
DNSServiceErrorType TXTRecordGetItemAtIndex(uint16_t size, const void *text, uint16_t index, uint16_t key_size, char *key,
                                            uint8_t *length, const void **value);

/* Attributes, and the requests that take them. */
extern const DNSServiceAttribute kDNSServiceAttributeAAAAFallback;
DNSServiceAttributeRef _Nullable DNSServiceAttributeCreate(void);
void DNSServiceAttributeDeallocate(DNSServiceAttributeRef _Nonnull);
DNSServiceErrorType DNSServiceAttributeSetAAAAPolicy(DNSServiceAttributeRef _Nonnull, DNSServiceAAAAPolicy);
DNSServiceErrorType DNSServiceAttributeSetTimestamp(DNSServiceAttributeRef _Nonnull, uint32_t);
DNSServiceErrorType DNSServiceAttributeSetHostKeyHash(DNSServiceAttributeRef _Nonnull, uint32_t);
DNSServiceErrorType DNSServiceQueryRecordWithAttribute(DNSServiceRef _Nonnull *_Nullable, DNSServiceFlags,
                                                       uint32_t interface, const char *_Nullable full_name,
                                                       uint16_t type, uint16_t record_class,
                                                       const DNSServiceAttribute *_Nullable,
                                                       DNSServiceQueryRecordReply _Nullable, void *_Nullable);
DNSServiceErrorType DNSServiceRegisterWithAttribute(DNSServiceRef _Nonnull *_Nullable, DNSServiceFlags,
                                                    uint32_t interface, const char *_Nullable name,
                                                    const char *_Nullable type, const char *_Nullable domain,
                                                    const char *_Nullable host, uint16_t network_port,
                                                    uint16_t text_length, const void *_Nullable text,
                                                    DNSServiceAttributeRef _Nullable const,
                                                    DNSServiceRegisterReply _Nullable, void *_Nullable);
DNSServiceErrorType DNSServiceRegisterRecordWithAttribute(DNSServiceRef _Nullable, DNSRecordRef _Nonnull *_Nullable,
                                                          DNSServiceFlags, uint32_t interface,
                                                          const char *_Nullable full_name, uint16_t type,
                                                          uint16_t record_class, uint16_t length,
                                                          const void *_Nullable data, uint32_t lifetime,
                                                          DNSServiceAttributeRef _Nullable const,
                                                          DNSServiceRegisterRecordReply _Nullable, void *_Nullable);
DNSServiceErrorType DNSServiceUpdateRecordWithAttribute(DNSServiceRef _Nullable, DNSRecordRef _Nullable,
                                                        DNSServiceFlags, uint16_t length, const void *_Nullable data,
                                                        uint32_t lifetime, DNSServiceAttributeRef _Nullable const);

__END_DECLS

#endif
