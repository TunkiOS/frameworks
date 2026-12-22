#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <inttypes.h>
#include <unistd.h>

#define gss_iter_OID gss_OID

typedef uint32_t OM_uint32;
typedef uint64_t OM_uint64;
typedef uint32_t gss_uint32;

#ifdef __cplusplus
extern "C" {
#endif

struct gss_name_t_desc_struct;
typedef struct gss_name_t_desc_struct *gss_name_t;
typedef const struct gss_name_t_desc_struct *gss_const_name_t;
struct gss_ctx_id_t_desc_struct;
typedef struct gss_ctx_id_t_desc_struct *gss_ctx_id_t;
typedef const struct gss_ctx_id_t_desc_struct gss_const_ctx_id_t;
#ifndef __x86_64__

struct gss_OID_desc_struct {
    OM_uint32 length;
    void *elements;
};
#else

#pragma pack(push, 2)
struct gss_OID_desc_struct {
    OM_uint32 length;
    void *elements;
};
#pragma pack(pop)
#endif
typedef struct gss_OID_desc_struct gss_OID_desc;
typedef struct gss_OID_desc_struct *gss_OID;
typedef const gss_OID_desc *gss_const_OID;
#ifndef __x86_64__

struct gss_OID_set_desc_struct {
    size_t count;
    gss_OID elements;
};
#else

#pragma pack(push, 2)
struct gss_OID_set_desc_struct {
    size_t count;
    gss_OID elements;
};
#pragma pack(pop)
#endif
typedef struct gss_OID_set_desc_struct gss_OID_set_desc;
typedef struct gss_OID_set_desc_struct *gss_OID_set;
typedef const gss_OID_set_desc *gss_const_OID_set;
typedef int gss_cred_usage_t;
struct gss_cred_id_t_desc_struct;
typedef struct gss_cred_id_t_desc_struct *gss_cred_id_t;
typedef const struct gss_cred_id_t_desc_struct *gss_const_cred_id_t;
#ifndef __x86_64__

struct gss_buffer_desc_struct {
    size_t length;
    void *value;
};
#else

#pragma pack(push, 2)
struct gss_buffer_desc_struct {
    size_t length;
    void *value;
};
#pragma pack(pop)
#endif
typedef struct gss_buffer_desc_struct gss_buffer_desc;
typedef struct gss_buffer_desc_struct *gss_buffer_t;
typedef const gss_buffer_desc *gss_const_buffer_t;
#ifndef __x86_64__

struct gss_channel_bindings_struct {
    OM_uint32 initiator_addrtype;
    gss_buffer_desc initiator_address;
    OM_uint32 acceptor_addrtype;
    gss_buffer_desc acceptor_address;
    gss_buffer_desc application_data;
};
#else

#pragma pack(push, 2)
struct gss_channel_bindings_struct {
    OM_uint32 initiator_addrtype;
    gss_buffer_desc initiator_address;
    OM_uint32 acceptor_addrtype;
    gss_buffer_desc acceptor_address;
    gss_buffer_desc application_data;
};
#pragma pack(pop)
#endif
typedef struct gss_channel_bindings_struct *gss_channel_bindings_t;
typedef const struct gss_channel_bindings_struct *gss_const_channel_bindings_t;
#ifndef __x86_64__

struct gss_buffer_set_desc_struct {
    size_t count;
    gss_buffer_desc *elements;
};
#else

#pragma pack(push, 2)
struct gss_buffer_set_desc_struct {
    size_t count;
    gss_buffer_desc *elements;
};
#pragma pack(pop)
#endif
typedef struct gss_buffer_set_desc_struct gss_buffer_set_desc;
typedef struct gss_buffer_set_desc_struct *gss_buffer_set_t;
#ifndef __x86_64__

struct gss_iov_buffer_desc_struct {
    OM_uint32 type;
    gss_buffer_desc buffer;
};
#else

#pragma pack(push, 2)
struct gss_iov_buffer_desc_struct {
    OM_uint32 type;
    gss_buffer_desc buffer;
};
#pragma pack(pop)
#endif
typedef struct gss_iov_buffer_desc_struct gss_iov_buffer_desc;
typedef struct gss_iov_buffer_desc_struct *gss_iov_buffer_t;
typedef OM_uint32 gss_qop_t;
typedef OM_uint32 *gss_status_id_t;
struct gss_auth_identity;
typedef struct gss_auth_identity *gss_auth_identity_t;

#define GSS_C_DELEG_FLAG 1
#define GSS_C_MUTUAL_FLAG 2
#define GSS_C_REPLAY_FLAG 4
#define GSS_C_SEQUENCE_FLAG 8
#define GSS_C_CONF_FLAG 16
#define GSS_C_INTEG_FLAG 32
#define GSS_C_ANON_FLAG 64
#define GSS_C_PROT_READY_FLAG 128
#define GSS_C_TRANS_FLAG 256
#define GSS_C_DCE_STYLE 4096
#define GSS_C_IDENTIFY_FLAG 8192
#define GSS_C_EXTENDED_ERROR_FLAG 16384
#define GSS_C_DELEG_POLICY_FLAG 32768
#define GSS_C_BOTH 0
#define GSS_C_INITIATE 1
#define GSS_C_ACCEPT 2
#define GSS_C_OPTION_MASK 0xffff
#define GSS_C_CRED_NO_UI 0x10000
#define GSS_C_GSS_CODE 1
#define GSS_C_MECH_CODE 2
#define GSS_C_AF_UNSPEC 0
#define GSS_C_AF_LOCAL 1
#define GSS_C_AF_INET 2
#define GSS_C_AF_IMPLINK 3
#define GSS_C_AF_PUP 4
#define GSS_C_AF_CHAOS 5
#define GSS_C_AF_NS 6
#define GSS_C_AF_NBS 7
#define GSS_C_AF_ECMA 8
#define GSS_C_AF_DATAKIT 9
#define GSS_C_AF_CCITT 10
#define GSS_C_AF_SNA 11
#define GSS_C_AF_DECnet 12
#define GSS_C_AF_DLI 13
#define GSS_C_AF_LAT 14
#define GSS_C_AF_HYLINK 15
#define GSS_C_AF_APPLETALK 16
#define GSS_C_AF_BSC 17
#define GSS_C_AF_DSS 18
#define GSS_C_AF_OSI 19
#define GSS_C_AF_X25 21
#define GSS_C_AF_INET6 24
#define GSS_C_AF_NULLADDR 255
#define GSS_C_NO_NAME ((gss_name_t) 0)
#define GSS_C_NO_BUFFER ((gss_buffer_t) 0)
#define GSS_C_NO_BUFFER_SET ((gss_buffer_set_t) 0)
#define GSS_C_NO_OID ((gss_OID) 0)
#define GSS_C_NO_OID_SET ((gss_OID_set) 0)
#define GSS_C_NO_CONTEXT ((gss_ctx_id_t) 0)
#define GSS_C_NO_CREDENTIAL ((gss_cred_id_t) 0)
#define GSS_C_NO_CHANNEL_BINDINGS ((gss_channel_bindings_t) 0)
#define GSS_C_NO_IOV_BUFFER ((gss_iov_buffer_t)0)
#define GSS_C_NULL_OID GSS_C_NO_OID
#define GSS_C_NULL_OID_SET GSS_C_NO_OID_SET
#define GSS_C_QOP_DEFAULT 0
#define GSS_KRB5_CONF_C_QOP_DES 0x0100
#define GSS_KRB5_CONF_C_QOP_DES3_KD 0x0200
#define GSS_C_INDEFINITE 0xfffffffful
#define GSS_IOV_BUFFER_TYPE_EMPTY 0
#define GSS_IOV_BUFFER_TYPE_DATA 1
#define GSS_IOV_BUFFER_TYPE_HEADER 2
#define GSS_IOV_BUFFER_TYPE_MECH_PARAMS 3
#define GSS_IOV_BUFFER_TYPE_TRAILER 7
#define GSS_IOV_BUFFER_TYPE_PADDING 9
#define GSS_IOV_BUFFER_TYPE_STREAM 10
#define GSS_IOV_BUFFER_TYPE_SIGN_ONLY 11
#define GSS_IOV_BUFFER_TYPE_FLAG_MASK 0xffff0000
#define GSS_IOV_BUFFER_FLAG_ALLOCATE 0x00010000
#define GSS_IOV_BUFFER_FLAG_ALLOCATED 0x00020000
#define GSS_IOV_BUFFER_TYPE_FLAG_ALLOCATE 0x00010000
#define GSS_IOV_BUFFER_TYPE_FLAG_ALLOCATED 0x00020000

struct krb5_ccache_data;

#ifdef __cplusplus
}
#endif

#include <GSS/gssapi_oid.h>
#include <GSS/gssapi_protos.h>

#define GSS_S_COMPLETE 0
#define GSS_C_CALLING_ERROR_OFFSET 24
#define GSS_C_ROUTINE_ERROR_OFFSET 16
#define GSS_C_SUPPLEMENTARY_OFFSET 0
#define GSS_C_CALLING_ERROR_MASK 0377ul
#define GSS_C_ROUTINE_ERROR_MASK 0377ul
#define GSS_C_SUPPLEMENTARY_MASK 0177777ul
#define GSS_S_CALL_INACCESSIBLE_READ (1ul << GSS_C_CALLING_ERROR_OFFSET)
#define GSS_S_CALL_INACCESSIBLE_WRITE (2ul << GSS_C_CALLING_ERROR_OFFSET)
#define GSS_S_CALL_BAD_STRUCTURE (3ul << GSS_C_CALLING_ERROR_OFFSET)
#define GSS_S_BAD_MECH (1ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_NAME (2ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_NAMETYPE (3ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_BINDINGS (4ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_STATUS (5ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_SIG (6ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_MIC GSS_S_BAD_SIG
#define GSS_S_NO_CRED (7ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_NO_CONTEXT (8ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_DEFECTIVE_TOKEN (9ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_DEFECTIVE_CREDENTIAL (10ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_CREDENTIALS_EXPIRED (11ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_CONTEXT_EXPIRED (12ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_FAILURE (13ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_QOP (14ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_UNAUTHORIZED (15ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_UNAVAILABLE (16ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_DUPLICATE_ELEMENT (17ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_NAME_NOT_MN (18ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_BAD_MECH_ATTR (19ul << GSS_C_ROUTINE_ERROR_OFFSET)
#define GSS_S_CRED_UNAVAIL GSS_S_FAILURE
#define GSS_S_CONTINUE_NEEDED (1ul << (GSS_C_SUPPLEMENTARY_OFFSET + 0))
#define GSS_S_DUPLICATE_TOKEN (1ul << (GSS_C_SUPPLEMENTARY_OFFSET + 1))
#define GSS_S_OLD_TOKEN (1ul << (GSS_C_SUPPLEMENTARY_OFFSET + 2))
#define GSS_S_UNSEQ_TOKEN (1ul << (GSS_C_SUPPLEMENTARY_OFFSET + 3))
#define GSS_S_GAP_TOKEN (1ul << (GSS_C_SUPPLEMENTARY_OFFSET + 4))
#define GSS_C_OPTION_MASK 0xffff
#define GSS_C_CRED_NO_UI 0x10000
#define GSS_C_PRF_KEY_FULL 0
#define GSS_C_PRF_KEY_PARTIAL 1

#ifdef __cplusplus
extern "C" {
#endif

extern gss_buffer_desc __gss_c_attr_local_login_user;

#define kGSSICPassword CFSTR("kGSSICPassword")
#define kGSSICCertificate CFSTR("kGSSICCertificate")
#define kGSSICVerifyCredential CFSTR("kGSSICVerifyCredential")
#define kGSSCredentialUsage CFSTR("kGSSCredentialUsage")
#define kGSS_C_INITIATE CFSTR("kGSS_C_INITIATE")
#define kGSS_C_ACCEPT CFSTR("kGSS_C_ACCEPT")
#define kGSS_C_BOTH CFSTR("kGSS_C_BOTH")
#define kGSSICLKDCHostname CFSTR("kGSSICLKDCHostname")
#define kGSSICKerberosCacheName CFSTR("kGSSICKerberosCacheName")
#define kGSSICSiteName CFSTR("kGSSICSiteName")
#define kGSSICAppIdentifierACL CFSTR("kGSSICAppIdentifierACL")
#define kGSSICVerifyCredentialAcceptorName CFSTR("kGSSICVerifyCredentialAcceptorName")
#define kGSSICCreateNewCredential CFSTR("kGSSICCreateNewCredential")
#define kGSSICAppleSourceApp CFSTR("kGSSICAppleSourceApp")
#define kGSSICAppleSourceAppAuditToken CFSTR("kGSSICAppleSourceAppAuditToken")
#define kGSSICAppleSourceAppPID CFSTR("kGSSICAppleSourceAppPID")
#define kGSSICAppleSourceAppSigningIdentity CFSTR("kGSSICAppleSourceAppSigningIdentity")
#define kGSSICAuthenticationContext CFSTR("kGSSICAuthenticationContext")
#define kGSSChangePasswordOldPassword CFSTR("kGSSChangePasswordOldPassword")
#define kGSSChangePasswordNewPassword CFSTR("kGSSChangePasswordNewPassword")

#ifdef __cplusplus
}
#endif

#include <GSS/gssapi_apple.h>
