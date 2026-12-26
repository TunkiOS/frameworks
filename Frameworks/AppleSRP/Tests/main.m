// Signs in with a made-up name to a server that is written here. Compiled with -DSYSTEM it runs against Apple's library, on macOS 27.0.
#import <AppleSRP/AppleSRP.h>
#import <CommonCrypto/CommonDigest.h>
#import <Foundation/Foundation.h>

static int checks, failures;
#define CHECK(condition) do { checks++; if (!(condition)) { failures++; printf("FAIL %s:%d %s\n", __FILE__, __LINE__, #condition); } } while (0)

// MARK: - Numbers, slow and simple

enum { words = 34 };
typedef struct { uint32_t word[words]; } number;  // the lowest first

static number from_bytes(NSData *data) {
    number out = {0};
    const uint8_t *bytes = data.bytes;
    for (NSUInteger index = 0; index < data.length; index++) out.word[index / 4] |= (uint32_t)bytes[data.length - 1 - index] << (index % 4 * 8);
    return out;
}
static NSData *to_bytes(number value, NSUInteger width) {
    NSMutableData *out = [NSMutableData dataWithLength:words * 4];
    uint8_t *bytes = out.mutableBytes;
    for (int index = 0; index < words * 4; index++) bytes[words * 4 - 1 - index] = (uint8_t)(value.word[index / 4] >> (index % 4 * 8));
    NSUInteger start = 0;
    while (start < out.length - width && bytes[start] == 0) start++;
    return [out subdataWithRange:NSMakeRange(start, out.length - start)];
}
static number plus(number a, number b, const number *modulus) {
    number sum, less;
    uint64_t carry = 0;
    int64_t borrow = 0;
    for (int index = 0; index < words; index++) carry += (uint64_t)a.word[index] + b.word[index], sum.word[index] = (uint32_t)carry, carry >>= 32;
    for (int index = 0; index < words; index++) borrow += (int64_t)sum.word[index] - modulus->word[index], less.word[index] = (uint32_t)borrow, borrow >>= 32;
    return borrow ? sum : less;
}
static number times(number a, number b, const number *modulus) {
    number out = {0};
    for (int bit = words * 32 - 1; bit >= 0; bit--) {
        out = plus(out, out, modulus);
        if (b.word[bit / 32] >> (bit % 32) & 1) out = plus(out, a, modulus);
    }
    return out;
}
static number power(number a, number b, const number *modulus) {
    number out = {{1}};
    int bit = words * 32 - 1;
    while (bit >= 0 && !(b.word[bit / 32] >> (bit % 32) & 1)) bit--;
    for (; bit >= 0; bit--) {
        out = times(out, out, modulus);
        if (b.word[bit / 32] >> (bit % 32) & 1) out = times(out, a, modulus);
    }
    return out;
}

// MARK: - The server

static NSData *text(NSString *string) { return [string dataUsingEncoding:NSUTF8StringEncoding]; }
static NSData *hash(NSArray<NSData *> *parts) {
    NSMutableData *all = [NSMutableData data], *out = [NSMutableData dataWithLength:CC_SHA1_DIGEST_LENGTH];
    for (NSData *part in parts) [all appendData:part];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    CC_SHA1(all.bytes, (CC_LONG)all.length, out.mutableBytes);
#pragma clang diagnostic pop
    return out;
}
static NSData *hex(const char *digits) {
    NSMutableData *out = [NSMutableData data];
    for (; digits[0] && digits[1]; digits += 2) [out appendBytes:&(uint8_t){(uint8_t)strtoul((char[]){digits[0], digits[1], 0}, NULL, 16)} length:1];
    return out;
}
static NSData *zeros(NSUInteger count, NSData *data) {
    NSMutableData *out = [NSMutableData dataWithLength:count];
    [out appendData:data];
    return out;
}
static NSData *contents(cstr *string) { return string ? [NSData dataWithBytes:string->data length:string->length] : nil; }

/// The group of 1024 bits of RFC 5054.
static NSData *large(void) {
    return hex("EEAF0AB9ADB38DD69C33F80AFA8FC5E86072618775FF3C0B9EA2314C9C256576D674DF7496EA81D3383B4813D692C6E0E0D5D8E250B98BE48E495C1D6089DAD15DC7D7B46154D6B6CE8EF4AD69B15D49"
               "82559B297BCF1885C529F566660E57EC68EDBC3C05726CC02FD4CBF4976EAA9AFD5138FE8376435B9FC61D2FC0EB06E3");
}
/// 2^512 - 569.
static NSData *small(void) {
    NSMutableData *out = [NSMutableData dataWithLength:64];
    memset(out.mutableBytes, 0xFF, 64);
    ((uint8_t *)out.mutableBytes)[62] = 0xFD, ((uint8_t *)out.mutableBytes)[63] = 0xC7;
    return out;
}

static SRP *session(NSData *modulus, NSData *generator, NSData *salt, NSString *user, NSString *password) {
    SRP *srp = SRP_new(SRP6a_client_method());
    CHECK(srp != NULL);
    CHECK(SRP_set_username(srp, user.UTF8String) == 0);
    CHECK(SRP_set_params(srp, modulus.bytes, (int)modulus.length, generator.bytes, (int)generator.length, salt.bytes, (int)salt.length) == 0);
    CHECK(SRP_set_auth_password(srp, password.UTF8String) == 0);
    return srp;
}

/// Signs in, and says whether some numbers were short: 1 for the client's, 2 for the server's, 4 for the shared one.
static int sign_in(NSData *given, NSData *generator, NSData *salt, NSString *user, NSString *password, NSString *right, BOOL pads, uint32_t seed) {
    number modulus = from_bytes(given), g = from_bytes(generator);
    NSData *short_modulus = to_bytes(modulus, 0);
    NSUInteger width = short_modulus.length;
    SRP *srp = session(given, generator, salt, user, password);
    cstr *mine = NULL, *key = NULL, *proof = NULL;
    CHECK(SRP_gen_pub(srp, &mine) == 0);
    NSData *a = contents(mine);

    NSData *k = hash(@[short_modulus, to_bytes(g, width)]), *x = hash(@[salt, hash(@[text(user), text(@":"), text(right)])]);
    number verifier = power(g, from_bytes(x), &modulus), b = {{seed, 0x9E3779B9, seed * 7, 1}};
    number theirs = plus(times(from_bytes(k), verifier, &modulus), power(g, b, &modulus), &modulus);
    NSData *sent = to_bytes(theirs, pads ? width : 0), *u = hash(@[to_bytes(from_bytes(a), width), to_bytes(theirs, width)]);
    number secret = power(times(from_bytes(a), power(verifier, from_bytes(u), &modulus), &modulus), b, &modulus);
    NSData *shared = to_bytes(secret, 0);
    NSMutableData *expected = [hash(@[shared, hex("00000000")]) mutableCopy];
    [expected appendData:hash(@[shared, hex("00000001")])];

    CHECK(SRP_compute_key(srp, &key, sent.bytes, (int)sent.length) == 0);
    CHECK([contents(key) isEqual:expected] == [right isEqual:password]);
    CHECK(SRP_respond(srp, &proof) == 0);
    NSMutableData *group = [hash(@[given]) mutableCopy];
    for (int index = 0; index < 20; index++) ((uint8_t *)group.mutableBytes)[index] ^= ((const uint8_t *)hash(@[generator]).bytes)[index];
    NSData *client = hash(@[group, hash(@[text(user)]), salt, a, sent, expected]);
    CHECK([contents(proof) isEqual:client] == [right isEqual:password]);

    NSMutableData *answer = [hash(@[a, client, expected]) mutableCopy];
    CHECK((SRP_verify(srp, answer.bytes, 20) == 0) == [right isEqual:password]);
    CHECK(SRP_verify(srp, answer.bytes, 19) == -1);
    ((uint8_t *)answer.mutableBytes)[7] ^= 1;
    CHECK(SRP_verify(srp, answer.bytes, 20) == -1);
    cstr_free(mine), cstr_free(key), cstr_free(proof);
    CHECK(SRP_free(srp) == 0);
    return (a.length < width ? 1 : 0) | (to_bytes(theirs, 0).length < width ? 2 : 0) | (shared.length < width ? 4 : 0);
}

int main(void) {
    @autoreleasepool {
        CHECK(SRP_initialize_library() == 0);
        NSData *two = hex("02"), *salt = text(@"saltsalt");
        sign_in(large(), two, salt, @"user", @"secret", @"secret", NO, 1);
        sign_in(large(), two, salt, @"user", @"guess", @"secret", NO, 2);
        sign_in(large(), two, NSMutableData.data, @"", @"", @"", NO, 3);
        sign_in(large(), two, salt, @"gebrüder", @"pässword", @"pässword", YES, 4);
        // Zeros in front are hashed for the proof.
        sign_in(zeros(1, large()), two, salt, @"user", @"secret", @"secret", NO, 5);
        sign_in(large(), zeros(2, two), salt, @"user", @"secret", @"secret", NO, 6);
        // Until each of the numbers was a short one, which one in 256 is.
        int seen = 0;
        for (uint32_t seed = 1; seed < 4000 && seen != 7; seed++) @autoreleasepool { seen |= sign_in(small(), hex("03"), salt, @"u", @"p", @"p", seed % 2, seed); }
        CHECK(seen == 7);

        // What a server may not send.
        SRP *srp = session(large(), two, salt, @"user", @"secret");
        cstr *result = NULL;
        CHECK(SRP_gen_pub(srp, NULL) == 0);
        NSMutableData *more = [large() mutableCopy];
        ((uint8_t *)more.mutableBytes)[127] += 5;
        for (NSData *bad in @[hex("00"), zeros(127, hex("00")), large(), more, zeros(1, large())]) {
            CHECK(SRP_compute_key(srp, &result, bad.bytes, (int)bad.length) == -1);
            CHECK(result == NULL);
        }
        // A string that is there is used.
        result = cstr_new();
        cstr *before = result;
        CHECK(SRP_gen_pub(srp, &result) == 0);
        CHECK(result == before && result->length > 120 && result->capacity > result->length && result->data[result->length] == 0);
        cstr_free(result);
        SRP_free(srp);

        // The same with lengths.
        srp = SRP_new(SRP6a_client_method());
        CHECK(SRP_set_user_raw(srp, (const unsigned char *)"us\0er", 5) == 0);
        CHECK(SRP_set_params(srp, large().bytes, 128, two.bytes, 1, salt.bytes, 8) == 0);
        CHECK(SRP_set_auth_password_raw(srp, (const unsigned char *)"p\0", 2) == 0);
        CHECK(SRP_set_params(srp, large().bytes, 128, two.bytes, 1, NULL, 0) == -1);
        SRP_free(srp);

        CHECK(SRP_get_modulus_min_bits() == 512);
        srp = SRP_new(SRP6a_client_method());
        CHECK(SRP_set_params(srp, (const unsigned char *)small().bytes + 1, 63, two.bytes, 1, salt.bytes, 8) == -1);
        CHECK(SRP_set_modulus_min_bits(500) == 0 && SRP_get_modulus_min_bits() == 500);
        CHECK(SRP_set_params(srp, (const unsigned char *)small().bytes + 1, 63, two.bytes, 1, salt.bytes, 8) == 0);
        CHECK(SRP_set_modulus_min_bits(512) == 0);
        SRP_free(srp);

        cstr *string = cstr_new();
        CHECK(string->length == 0 && string->capacity == 0 && string->references == 1 && string->data && string->data[0] == 0);
        CHECK(cstr_setn(string, "ab\0d", 4) == 1);
        CHECK(string->length == 4 && string->capacity == 5 && memcmp(string->data, "ab\0d", 5) == 0);
        CHECK(cstr_set(string, "xyz") == 1);
        CHECK(string->length == 3 && string->capacity == 5 && strcmp(string->data, "xyz") == 0);
        CHECK(cstr_setn(string, "", 0) == 1 && string->length == 0);
        cstr_clear_free(string);
        CHECK(SRP_finalize_library() == 0);
        printf("%d checks, %d failures\n", checks, failures);
        return failures != 0;
    }
}
