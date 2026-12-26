// AppleSRP is a private framework: Apple publishes no header for it. The names are those that its library exports, and what they take and
// give was observed on macOS 27.0 (see the README).
#pragma once
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Bytes with a length, after which there is a zero that isn't counted.
typedef struct cstr {
    char *data;
    size_t length;
    size_t capacity;
    int references;
} cstr;

/// Makes a string without bytes.
extern cstr *cstr_new(void);
/// Lets go of a string.
extern void cstr_free(cstr *string);
/// Overwrites a string's bytes and lets go of it.
extern void cstr_clear_free(cstr *string);
/// Replaces a string's bytes by others. Gives 1, or a negative number if there is no memory.
extern int cstr_setn(cstr *string, const char *bytes, int length);
/// Replaces a string's bytes by those of a C string.
extern int cstr_set(cstr *string, const char *text);

/// One side of signing in with a password that isn't sent.
typedef struct srp_st SRP;
/// A version of the protocol, and a side.
typedef struct srp_meth_st SRP_METHOD;
/// 0 if something worked, and -1 if not.
typedef int SRP_RESULT;

extern SRP_RESULT SRP_initialize_library(void);
extern SRP_RESULT SRP_finalize_library(void);

/// The client's side of SRP-6a.
extern SRP_METHOD *SRP6a_client_method(void);

extern SRP *SRP_new(SRP_METHOD *method);
extern SRP_RESULT SRP_free(SRP *srp);

extern SRP_RESULT SRP_set_username(SRP *srp, const char *name);
extern SRP_RESULT SRP_set_user_raw(SRP *srp, const unsigned char *name, int length);
/// The modulus, the generator and the salt that the server gave.
extern SRP_RESULT SRP_set_params(SRP *srp, const unsigned char *modulus, int modulus_length, const unsigned char *generator, int generator_length,
                                 const unsigned char *salt, int salt_length);
/// The password, once the name and the salt are known.
extern SRP_RESULT SRP_set_auth_password(SRP *srp, const char *password);
extern SRP_RESULT SRP_set_auth_password_raw(SRP *srp, const unsigned char *password, int length);
/// Makes the client's public number. Here and below, a string is made if there is none.
extern SRP_RESULT SRP_gen_pub(SRP *srp, cstr **result);
/// The key that both sides have, 40 bytes, from the server's public number.
extern SRP_RESULT SRP_compute_key(SRP *srp, cstr **result, const unsigned char *number, int length);
/// The client's proof that it has the key.
extern SRP_RESULT SRP_respond(SRP *srp, cstr **result);
/// Whether the server's proof is right.
extern SRP_RESULT SRP_verify(SRP *srp, const unsigned char *proof, int length);

/// The fewest bits that a modulus may have, at first 512.
extern int SRP_get_modulus_min_bits(void);
extern SRP_RESULT SRP_set_modulus_min_bits(int bits);

#ifdef __cplusplus
}
#endif
