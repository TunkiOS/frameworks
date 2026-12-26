/*
 * The LDAP directory protocol's C interface: RFC 1823 and what became of it
 * for version 3 of the protocol, RFC 4511. See ldap(3) and the pages it
 * names. A request is made with one function and its answer waited for with
 * ldap_result(); the functions that end in _s do both.
 *
 * The connection, the operations, results, names, URLs and paging are here.
 * The extensions for sorting, synchronizing, password policies and the like
 * are not.
 */
#ifndef _SYSROOT_LDAP_H
#define _SYSROOT_LDAP_H

#include <lber.h>
#include <sys/time.h>

#define LDAP_VERSION1 1
#define LDAP_VERSION2 2
#define LDAP_VERSION3 3
#define LDAP_VERSION LDAP_VERSION2
#define LDAP_VERSION_MIN LDAP_VERSION2
#define LDAP_VERSION_MAX LDAP_VERSION3
#define LDAP_API_VERSION 3001
#define LDAP_PORT 389
#define LDAPS_PORT 636

/* A connection, and an answer or several. */
typedef struct ldap LDAP;
typedef struct ldapmsg LDAPMessage;

/* A control: what an operation is asked to do beside the usual. */
typedef struct ldapcontrol {
    char *ldctl_oid;
    struct berval ldctl_value;
    char ldctl_iscritical;
} LDAPControl;
#define LDAP_CONTROL_MANAGEDSAIT "2.16.840.1.113730.3.4.2"
#define LDAP_CONTROL_PAGEDRESULTS "1.2.840.113556.1.4.319"

/* A change to an attribute: what to do, and values, in text or bytes. */
#define LDAP_MOD_ADD 0x0
#define LDAP_MOD_DELETE 0x1
#define LDAP_MOD_REPLACE 0x2
#define LDAP_MOD_INCREMENT 0x3
#define LDAP_MOD_OP 0x7
#define LDAP_MOD_BVALUES 0x80
typedef struct ldapmod {
    int mod_op;
    char *mod_type;
    union mod_vals_u {
        char **modv_strvals;
        struct berval **modv_bvals;
    } mod_vals;
} LDAPMod;
#define mod_values mod_vals.modv_strvals
#define mod_bvalues mod_vals.modv_bvals

/* Which entries to look at, and which attributes to get. */
#define LDAP_SCOPE_DEFAULT ((ber_int_t)-1)
#define LDAP_SCOPE_BASE ((ber_int_t)0)
#define LDAP_SCOPE_BASEOBJECT LDAP_SCOPE_BASE
#define LDAP_SCOPE_ONELEVEL ((ber_int_t)1)
#define LDAP_SCOPE_ONE LDAP_SCOPE_ONELEVEL
#define LDAP_SCOPE_SUBTREE ((ber_int_t)2)
#define LDAP_SCOPE_SUB LDAP_SCOPE_SUBTREE
#define LDAP_SCOPE_SUBORDINATE ((ber_int_t)3)
#define LDAP_SCOPE_CHILDREN LDAP_SCOPE_SUBORDINATE
#define LDAP_ROOT_DSE ""
#define LDAP_NO_ATTRS "1.1"
#define LDAP_ALL_USER_ATTRIBUTES "*"
#define LDAP_ALL_OPERATIONAL_ATTRIBUTES "+"
#define LDAP_NO_LIMIT 0

/* A connection's options, and what the ones that are yes or no take. */
#define LDAP_OPT_API_INFO 0x0000
#define LDAP_OPT_DESC 0x0001
#define LDAP_OPT_DEREF 0x0002
#define LDAP_OPT_SIZELIMIT 0x0003
#define LDAP_OPT_TIMELIMIT 0x0004
#define LDAP_OPT_REFERRALS 0x0008
#define LDAP_OPT_RESTART 0x0009
#define LDAP_OPT_PROTOCOL_VERSION 0x0011
#define LDAP_OPT_SERVER_CONTROLS 0x0012
#define LDAP_OPT_CLIENT_CONTROLS 0x0013
#define LDAP_OPT_HOST_NAME 0x0030
#define LDAP_OPT_RESULT_CODE 0x0031
#define LDAP_OPT_ERROR_NUMBER LDAP_OPT_RESULT_CODE
#define LDAP_OPT_DIAGNOSTIC_MESSAGE 0x0032
#define LDAP_OPT_ERROR_STRING LDAP_OPT_DIAGNOSTIC_MESSAGE
#define LDAP_OPT_MATCHED_DN 0x0033
#define LDAP_OPT_DEBUG_LEVEL 0x5001
#define LDAP_OPT_TIMEOUT 0x5002
#define LDAP_OPT_NETWORK_TIMEOUT 0x5005
#define LDAP_OPT_URI 0x5006
#define LDAP_OPT_DEFBASE 0x5009
#define LDAP_OPT_X_TLS 0x6000
#define LDAP_OPT_X_TLS_CACERTFILE 0x6002
#define LDAP_OPT_X_TLS_CACERTDIR 0x6003
#define LDAP_OPT_X_TLS_CERTFILE 0x6004
#define LDAP_OPT_X_TLS_KEYFILE 0x6005
#define LDAP_OPT_X_TLS_REQUIRE_CERT 0x6006
#define LDAP_OPT_ON ((void *)&ber_pvt_opt_on)
#define LDAP_OPT_OFF ((void *)0)
#define LDAP_OPT_SUCCESS 0
#define LDAP_OPT_ERROR (-1)

/* Whether a server's certificate has to be good. */
#define LDAP_OPT_X_TLS_NEVER 0
#define LDAP_OPT_X_TLS_HARD 1
#define LDAP_OPT_X_TLS_DEMAND 2
#define LDAP_OPT_X_TLS_ALLOW 3
#define LDAP_OPT_X_TLS_TRY 4

/* When to follow an entry that stands for another. */
#define LDAP_DEREF_NEVER 0
#define LDAP_DEREF_SEARCHING 1
#define LDAP_DEREF_FINDING 2
#define LDAP_DEREF_ALWAYS 3

/* How to say who one is. */
#define LDAP_AUTH_NONE ((ber_tag_t)0x00)
#define LDAP_AUTH_SIMPLE ((ber_tag_t)0x80)
#define LDAP_AUTH_SASL ((ber_tag_t)0xa3)
#define LDAP_SASL_SIMPLE ((char *)0)
#define LDAP_SASL_NULL ""

/* Kinds of answer, by their tags, and how many to wait for. */
#define LDAP_RES_BIND ((ber_tag_t)0x61)
#define LDAP_RES_SEARCH_ENTRY ((ber_tag_t)0x64)
#define LDAP_RES_SEARCH_RESULT ((ber_tag_t)0x65)
#define LDAP_RES_MODIFY ((ber_tag_t)0x67)
#define LDAP_RES_ADD ((ber_tag_t)0x69)
#define LDAP_RES_DELETE ((ber_tag_t)0x6b)
#define LDAP_RES_MODDN ((ber_tag_t)0x6d)
#define LDAP_RES_MODRDN LDAP_RES_MODDN
#define LDAP_RES_RENAME LDAP_RES_MODDN
#define LDAP_RES_COMPARE ((ber_tag_t)0x6f)
#define LDAP_RES_SEARCH_REFERENCE ((ber_tag_t)0x73)
#define LDAP_RES_EXTENDED ((ber_tag_t)0x78)
#define LDAP_RES_INTERMEDIATE ((ber_tag_t)0x79)
#define LDAP_RES_ANY (-1)
#define LDAP_RES_UNSOLICITED 0
#define LDAP_MSG_ONE 0x00
#define LDAP_MSG_ALL 0x01
#define LDAP_MSG_RECEIVED 0x02

/* Results, by RFC 4511's numbers. */
#define LDAP_SUCCESS 0x00
#define LDAP_OPERATIONS_ERROR 0x01
#define LDAP_PROTOCOL_ERROR 0x02
#define LDAP_TIMELIMIT_EXCEEDED 0x03
#define LDAP_SIZELIMIT_EXCEEDED 0x04
#define LDAP_COMPARE_FALSE 0x05
#define LDAP_COMPARE_TRUE 0x06
#define LDAP_AUTH_METHOD_NOT_SUPPORTED 0x07
#define LDAP_STRONG_AUTH_NOT_SUPPORTED LDAP_AUTH_METHOD_NOT_SUPPORTED
#define LDAP_STRONG_AUTH_REQUIRED 0x08
#define LDAP_STRONGER_AUTH_REQUIRED LDAP_STRONG_AUTH_REQUIRED
#define LDAP_PARTIAL_RESULTS 0x09
#define LDAP_REFERRAL 0x0a
#define LDAP_ADMINLIMIT_EXCEEDED 0x0b
#define LDAP_UNAVAILABLE_CRITICAL_EXTENSION 0x0c
#define LDAP_CONFIDENTIALITY_REQUIRED 0x0d
#define LDAP_SASL_BIND_IN_PROGRESS 0x0e
#define LDAP_NO_SUCH_ATTRIBUTE 0x10
#define LDAP_UNDEFINED_TYPE 0x11
#define LDAP_INAPPROPRIATE_MATCHING 0x12
#define LDAP_CONSTRAINT_VIOLATION 0x13
#define LDAP_TYPE_OR_VALUE_EXISTS 0x14
#define LDAP_INVALID_SYNTAX 0x15
#define LDAP_NO_SUCH_OBJECT 0x20
#define LDAP_ALIAS_PROBLEM 0x21
#define LDAP_INVALID_DN_SYNTAX 0x22
#define LDAP_IS_LEAF 0x23
#define LDAP_ALIAS_DEREF_PROBLEM 0x24
#define LDAP_INAPPROPRIATE_AUTH 0x30
#define LDAP_INVALID_CREDENTIALS 0x31
#define LDAP_INSUFFICIENT_ACCESS 0x32
#define LDAP_BUSY 0x33
#define LDAP_UNAVAILABLE 0x34
#define LDAP_UNWILLING_TO_PERFORM 0x35
#define LDAP_LOOP_DETECT 0x36
#define LDAP_NAMING_VIOLATION 0x40
#define LDAP_OBJECT_CLASS_VIOLATION 0x41
#define LDAP_NOT_ALLOWED_ON_NONLEAF 0x42
#define LDAP_NOT_ALLOWED_ON_RDN 0x43
#define LDAP_ALREADY_EXISTS 0x44
#define LDAP_NO_OBJECT_CLASS_MODS 0x45
#define LDAP_RESULTS_TOO_LARGE 0x46
#define LDAP_AFFECTS_MULTIPLE_DSAS 0x47
#define LDAP_OTHER 0x50

/* The library's own. */
#define LDAP_SERVER_DOWN (-1)
#define LDAP_LOCAL_ERROR (-2)
#define LDAP_ENCODING_ERROR (-3)
#define LDAP_DECODING_ERROR (-4)
#define LDAP_TIMEOUT (-5)
#define LDAP_AUTH_UNKNOWN (-6)
#define LDAP_FILTER_ERROR (-7)
#define LDAP_USER_CANCELLED (-8)
#define LDAP_PARAM_ERROR (-9)
#define LDAP_NO_MEMORY (-10)
#define LDAP_CONNECT_ERROR (-11)
#define LDAP_NOT_SUPPORTED (-12)
#define LDAP_NO_RESULTS_RETURNED (-14)
#define LDAP_MORE_RESULTS_TO_RETURN (-15)
#define LDAP_CLIENT_LOOP (-16)
#define LDAP_REFERRAL_LIMIT_EXCEEDED (-17)

/* An ldap: URL in its parts (RFC 4516), and what can be wrong with one. */
typedef struct ldap_url_desc {
    struct ldap_url_desc *lud_next;
    char *lud_scheme;
    char *lud_host;
    int lud_port;
    char *lud_dn;
    char **lud_attrs;
    int lud_scope;
    char *lud_filter;
    char **lud_exts;
    int lud_crit_exts;
} LDAPURLDesc;
#define LDAP_URL_SUCCESS 0x00
#define LDAP_URL_ERR_MEM 0x01
#define LDAP_URL_ERR_PARAM 0x02
#define LDAP_URL_ERR_BADSCHEME 0x03
#define LDAP_URL_ERR_BADENCLOSURE 0x04
#define LDAP_URL_ERR_BADURL 0x05
#define LDAP_URL_ERR_BADHOST 0x06
#define LDAP_URL_ERR_BADATTRS 0x07
#define LDAP_URL_ERR_BADSCOPE 0x08
#define LDAP_URL_ERR_BADFILTER 0x09
#define LDAP_URL_ERR_BADEXTS 0x0a

__BEGIN_DECLS

/* What LDAP_OPT_ON is the address of. */
extern char ber_pvt_opt_on;

/* Connecting, with TLS or without, and leaving. */
int ldap_initialize(LDAP **, const char *url);
LDAP *ldap_init(const char *host, int port);
LDAP *ldap_open(const char *host, int port);
int ldap_get_option(LDAP *, int option, void *value);
int ldap_set_option(LDAP *, int option, const void *value);
int ldap_start_tls_s(LDAP *, LDAPControl **, LDAPControl **);
int ldap_unbind(LDAP *);
int ldap_unbind_s(LDAP *);
int ldap_unbind_ext(LDAP *, LDAPControl **, LDAPControl **);
int ldap_unbind_ext_s(LDAP *, LDAPControl **, LDAPControl **);

/* Saying who one is. */
int ldap_sasl_bind(LDAP *, const char *dn, const char *mechanism, struct berval *credentials, LDAPControl **,
                   LDAPControl **, int *message);
int ldap_sasl_bind_s(LDAP *, const char *dn, const char *mechanism, struct berval *credentials, LDAPControl **,
                     LDAPControl **, struct berval **server_credentials);
int ldap_parse_sasl_bind_result(LDAP *, LDAPMessage *, struct berval **server_credentials, int free_message);
int ldap_simple_bind(LDAP *, const char *dn, const char *password);
int ldap_simple_bind_s(LDAP *, const char *dn, const char *password);
int ldap_bind(LDAP *, const char *dn, const char *credentials, int method);
int ldap_bind_s(LDAP *, const char *dn, const char *credentials, int method);

/* Searching. */
int ldap_search_ext(LDAP *, const char *base, int scope, const char *filter, char **attributes, int names_only,
                    LDAPControl **, LDAPControl **, struct timeval *, int size_limit, int *message);
int ldap_search_ext_s(LDAP *, const char *base, int scope, const char *filter, char **attributes, int names_only,
                      LDAPControl **, LDAPControl **, struct timeval *, int size_limit, LDAPMessage **);
int ldap_search(LDAP *, const char *base, int scope, const char *filter, char **attributes, int names_only);
int ldap_search_s(LDAP *, const char *base, int scope, const char *filter, char **attributes, int names_only,
                  LDAPMessage **);
int ldap_search_st(LDAP *, const char *base, int scope, const char *filter, char **attributes, int names_only,
                   struct timeval *, LDAPMessage **);
int ldap_bv2escaped_filter_value(struct berval *, struct berval *);

/* Comparing, adding, changing, renaming and deleting. */
int ldap_compare_ext(LDAP *, const char *dn, const char *attribute, struct berval *, LDAPControl **, LDAPControl **,
                     int *message);
int ldap_compare_ext_s(LDAP *, const char *dn, const char *attribute, struct berval *, LDAPControl **, LDAPControl **);
int ldap_add_ext(LDAP *, const char *dn, LDAPMod **, LDAPControl **, LDAPControl **, int *message);
int ldap_add_ext_s(LDAP *, const char *dn, LDAPMod **, LDAPControl **, LDAPControl **);
int ldap_modify_ext(LDAP *, const char *dn, LDAPMod **, LDAPControl **, LDAPControl **, int *message);
int ldap_modify_ext_s(LDAP *, const char *dn, LDAPMod **, LDAPControl **, LDAPControl **);
int ldap_rename(LDAP *, const char *dn, const char *new_name, const char *new_parent, int delete_old, LDAPControl **,
                LDAPControl **, int *message);
int ldap_rename_s(LDAP *, const char *dn, const char *new_name, const char *new_parent, int delete_old, LDAPControl **,
                  LDAPControl **);
int ldap_delete_ext(LDAP *, const char *dn, LDAPControl **, LDAPControl **, int *message);
int ldap_delete_ext_s(LDAP *, const char *dn, LDAPControl **, LDAPControl **);
void ldap_mods_free(LDAPMod **, int free_array);

/* Operations the protocol has no request of its own for, and giving one up. */
int ldap_extended_operation(LDAP *, const char *oid, struct berval *, LDAPControl **, LDAPControl **, int *message);
int ldap_extended_operation_s(LDAP *, const char *oid, struct berval *, LDAPControl **, LDAPControl **, char **oid_back,
                              struct berval **);
int ldap_parse_extended_result(LDAP *, LDAPMessage *, char **oid, struct berval **, int free_message);
int ldap_abandon_ext(LDAP *, int message, LDAPControl **, LDAPControl **);

/* Waiting for answers, and what they say. */
int ldap_result(LDAP *, int message, int count, struct timeval *, LDAPMessage **);
int ldap_msgtype(LDAPMessage *);
int ldap_msgid(LDAPMessage *);
int ldap_msgfree(LDAPMessage *);
int ldap_parse_result(LDAP *, LDAPMessage *, int *result, char **matched_dn, char **text, char ***referrals,
                      LDAPControl ***, int free_message);
int ldap_parse_reference(LDAP *, LDAPMessage *, char ***referrals, LDAPControl ***, int free_message);
char *ldap_err2string(int);
int ldap_result2error(LDAP *, LDAPMessage *, int free_message);
void ldap_perror(LDAP *, const char *);

/* The messages in an answer, and the entries among them. */
LDAPMessage *ldap_first_message(LDAP *, LDAPMessage *);
LDAPMessage *ldap_next_message(LDAP *, LDAPMessage *);
int ldap_count_messages(LDAP *, LDAPMessage *);
LDAPMessage *ldap_first_entry(LDAP *, LDAPMessage *);
LDAPMessage *ldap_next_entry(LDAP *, LDAPMessage *);
int ldap_count_entries(LDAP *, LDAPMessage *);
LDAPMessage *ldap_first_reference(LDAP *, LDAPMessage *);
LDAPMessage *ldap_next_reference(LDAP *, LDAPMessage *);
int ldap_count_references(LDAP *, LDAPMessage *);

/* An entry: its name, its attributes and their values. */
char *ldap_get_dn(LDAP *, LDAPMessage *);
char *ldap_first_attribute(LDAP *, LDAPMessage *, BerElement **);
char *ldap_next_attribute(LDAP *, LDAPMessage *, BerElement *);
struct berval **ldap_get_values_len(LDAP *, LDAPMessage *, const char *attribute);
int ldap_count_values_len(struct berval **);
void ldap_value_free_len(struct berval **);
char **ldap_get_values(LDAP *, LDAPMessage *, const char *attribute);
int ldap_count_values(char **);
void ldap_value_free(char **);

/* Names, in parts and for reading. */
char **ldap_explode_dn(const char *, int values_only);
char **ldap_explode_rdn(const char *, int values_only);
char *ldap_dn2ufn(const char *);

/* URLs. */
int ldap_is_ldap_url(const char *);
int ldap_is_ldaps_url(const char *);
int ldap_is_ldapi_url(const char *);
int ldap_url_parse(const char *, LDAPURLDesc **);
char *ldap_url_desc2str(LDAPURLDesc *);
void ldap_free_urldesc(LDAPURLDesc *);

/* Controls, and the one for results a page at a time (RFC 2696). */
int ldap_control_create(const char *oid, int critical, struct berval *, int copy, LDAPControl **);
LDAPControl *ldap_control_find(const char *oid, LDAPControl **, LDAPControl ***next);
LDAPControl *ldap_control_dup(const LDAPControl *);
void ldap_control_free(LDAPControl *);
void ldap_controls_free(LDAPControl **);
int ldap_create_page_control(LDAP *, ber_int_t size, struct berval *cookie, int critical, LDAPControl **);
int ldap_parse_pageresponse_control(LDAP *, LDAPControl *, ber_int_t *estimate, struct berval *cookie);

/* The library's memory. */
void *ldap_memalloc(ber_len_t);
void *ldap_memcalloc(ber_len_t, ber_len_t);
void *ldap_memrealloc(void *, ber_len_t);
char *ldap_strdup(const char *);
void ldap_memfree(void *);
void ldap_memvfree(void **);

__END_DECLS

#endif
