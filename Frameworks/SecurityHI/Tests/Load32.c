// Opens the 32-bit Linux SecurityHI as a loader would, by its path, and calls
// the URL Access Manager and the Keychain Manager's calls that it has,
// neither of which is there: the first says it isn't available and takes no
// URL reference as one, the second says it isn't loaded.
// Then the certificate panels, which end as if the user cancelled them.
#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>

enum { urlNotAvailable = -30787, urlInvalidReference = -30770, keychainNotAvailable = -25291 };

static int failures = 0;
static void *library;

static void check(int passed, const char *what) {
    if (passed) return;
    printf("FAIL %s\n", what);
    failures++;
}

static void *find(const char *name) {
    void *found = dlsym(library, name);
    if (found == NULL) {
        printf("FAIL %s: not found\n", name);
        failures++;
    }
    return found;
}

static const char *const exports[] = {
    "URLGetURLAccessVersion", "URLSimpleDownload", "URLDownload", "URLSimpleUpload", "URLUpload", "URLNewReference", "URLDisposeReference", "URLOpen",
    "URLAbort", "URLGetDataAvailable", "URLGetBuffer", "URLReleaseBuffer", "URLGetProperty", "URLGetPropertySize", "URLSetProperty",
    "URLGetCurrentState", "URLGetError", "URLIdle", "URLGetFileInfo", "NewURLNotifyUPP", "NewURLSystemEventUPP", "DisposeURLNotifyUPP",
    "DisposeURLSystemEventUPP", "InvokeURLNotifyUPP", "InvokeURLSystemEventUPP", "KCAddAppleSharePassword", "KCAddInternetPassword",
    "KCAddInternetPasswordWithPath", "KCAddGenericPassword", "KCAddItem", "KCUnlock", "KCCreateKeychain", "KCChangeSettings", "kcunlock",
    "kccreatekeychain", "kcaddapplesharepassword", "kcaddinternetpassword", "kcaddinternetpasswordwithpath", "kcaddgenericpassword",
    "SecChooseIdentity", "SecChooseIdentityAsSheet", "SecDisplayCertificate", "SecDisplayCertificateGroup", "SecEditTrust",
    "SecEditTrustAsSheet",
};

static int32_t notify(void *context, uint32_t event, void *info) { return context != NULL && event == 5 && info != NULL ? 8 : -1; }
static int32_t systemEvent(void *context, void *event) { return context != NULL && event != NULL ? 9 : -1; }

int main(int argc, char **argv) {
    if (argc < 2) return 2;
    library = dlopen(argv[1], RTLD_NOW);
    if (library == NULL) {
        printf("FAIL dlopen: %s\n", dlerror());
        return 1;
    }
    for (unsigned index = 0; index < sizeof exports / sizeof *exports; index++) find(exports[index]);
    check(sizeof exports / sizeof *exports == 45, "the exports' count");
    if (failures) return 1;

    // The URL Access Manager isn't available, which its version call says.
    int32_t (*version)(uint32_t *) = find("URLGetURLAccessVersion");
    int32_t (*newReference)(const char *, void **) = find("URLNewReference"), (*disposeReference)(void *) = find("URLDisposeReference");
    int32_t (*simpleDownload)(const char *, void *, void *, uint32_t, void *, void *) = find("URLSimpleDownload");
    int32_t (*download)(void *, void *, void *, uint32_t, void *, void *) = find("URLDownload");
    int32_t (*open)(void *, void *, uint32_t, void *, uint32_t, void *) = find("URLOpen"), (*abortTransfer)(void *) = find("URLAbort");
    int32_t (*dataAvailable)(void *, long *) = find("URLGetDataAvailable"), (*getBuffer)(void *, void **, long *) = find("URLGetBuffer");
    int32_t (*getProperty)(void *, const char *, void *, long) = find("URLGetProperty"), (*propertySize)(void *, const char *, long *) = find("URLGetPropertySize");
    int32_t (*currentState)(void *, uint32_t *) = find("URLGetCurrentState"), (*getError)(void *, int32_t *) = find("URLGetError");
    int32_t (*idle)(void) = find("URLIdle"), (*fileInfo)(unsigned char *, uint32_t *, uint32_t *) = find("URLGetFileInfo");
    int thing = 0;
    uint32_t number = 7, type = 7, creator = 7;
    void *made = &thing;
    long size = 7;
    int32_t error = 7;
    check(version(&number) == urlNotAvailable && number == 0 && version(NULL) == urlNotAvailable, "URLGetURLAccessVersion");
    check(newReference("http://example.com/", &made) == urlNotAvailable && made == NULL, "URLNewReference");
    check(simpleDownload("http://example.com/", NULL, NULL, 0, NULL, NULL) == urlNotAvailable && idle() == urlNotAvailable, "URLSimpleDownload, URLIdle");
    check(fileInfo((unsigned char *)"\005a.txt", &type, &creator) == urlNotAvailable && type == 0 && creator == 0, "URLGetFileInfo");

    // Any address given as a URL reference isn't one.
    check(disposeReference(&thing) == urlInvalidReference && download(&thing, NULL, NULL, 0, NULL, NULL) == urlInvalidReference
          && open(&thing, NULL, 0, NULL, 0, NULL) == urlInvalidReference && abortTransfer(&thing) == urlInvalidReference, "a URL reference's calls");
    check(dataAvailable(&thing, &size) == urlInvalidReference && size == 0, "URLGetDataAvailable");
    made = &thing;
    size = 7;
    check(getBuffer(&thing, &made, &size) == urlInvalidReference && made == NULL && size == 0, "URLGetBuffer");
    size = 7;
    number = 7;
    check(getProperty(&thing, "URLString", &number, 4) == urlInvalidReference && number == 7
          && propertySize(&thing, "URLString", &size) == urlInvalidReference && size == 0, "a URL's properties");
    check(currentState(&thing, &number) == urlInvalidReference && number == 0 && getError(&thing, &error) == urlInvalidReference && error == 0,
          "URLGetCurrentState, URLGetError");

    // Universal procedure pointers are their procedures.
    void *(*newNotify)(void *) = find("NewURLNotifyUPP"), *(*newSystemEvent)(void *) = find("NewURLSystemEventUPP");
    void (*disposeNotify)(void *) = find("DisposeURLNotifyUPP"), (*disposeSystemEvent)(void *) = find("DisposeURLSystemEventUPP");
    int32_t (*invokeNotify)(void *, uint32_t, void *, void *) = find("InvokeURLNotifyUPP");
    int32_t (*invokeSystemEvent)(void *, void *, void *) = find("InvokeURLSystemEventUPP");
    void *notifyUPP = newNotify(notify), *systemEventUPP = newSystemEvent(systemEvent);
    check(notifyUPP == (void *)notify && systemEventUPP == (void *)systemEvent, "the procedure pointers");
    check(invokeNotify(&thing, 5, &thing, notifyUPP) == 8 && invokeNotify(&thing, 5, &thing, NULL) == -50, "InvokeURLNotifyUPP");
    check(invokeSystemEvent(&thing, &thing, systemEventUPP) == 9 && invokeSystemEvent(&thing, &thing, NULL) == -50, "InvokeURLSystemEventUPP");
    disposeNotify(notifyUPP);
    disposeSystemEvent(systemEventUPP);

    // The Keychain Manager isn't loaded.
    int32_t (*addGeneric)(unsigned char *, unsigned char *, uint32_t, const void *, void **) = find("KCAddGenericPassword");
    int32_t (*addGenericC)(const char *, const char *, uint32_t, const void *, void **) = find("kcaddgenericpassword");
    int32_t (*addInternet)(unsigned char *, unsigned char *, unsigned char *, uint16_t, uint32_t, uint32_t, uint32_t, const void *, void **)
        = find("KCAddInternetPassword");
    int32_t (*addItem)(void *) = find("KCAddItem"), (*changeSettings)(void *) = find("KCChangeSettings");
    int32_t (*unlock)(void *, unsigned char *) = find("KCUnlock"), (*unlockC)(void *, const char *) = find("kcunlock");
    int32_t (*createKeychain)(unsigned char *, void **) = find("KCCreateKeychain");
    made = &thing;
    check(addGeneric((unsigned char *)"\001s", (unsigned char *)"\001a", 2, "pw", &made) == keychainNotAvailable && made == NULL
          && addGeneric((unsigned char *)"\001s", (unsigned char *)"\001a", 2, "pw", NULL) == keychainNotAvailable, "KCAddGenericPassword");
    made = &thing;
    check(addGenericC("s", "a", 2, "pw", &made) == keychainNotAvailable && made == NULL, "kcaddgenericpassword");
    made = &thing;
    check(addInternet((unsigned char *)"\001s", NULL, (unsigned char *)"\001a", 80, 'http', 'dflt', 2, "pw", &made) == keychainNotAvailable && made == NULL,
          "KCAddInternetPassword");
    check(addItem(&thing) == keychainNotAvailable && changeSettings(NULL) == keychainNotAvailable && unlock(NULL, NULL) == keychainNotAvailable
          && unlockC(NULL, "pw") == keychainNotAvailable, "KCAddItem, KCChangeSettings, KCUnlock");
    // The keychain to create is also given in, and is left as it was.
    made = &thing;
    check(createKeychain(NULL, &made) == keychainNotAvailable && made == &thing, "KCCreateKeychain");

    // The certificate panels: each ends as if the user cancelled it.
    int32_t (*chooseIdentity)(void *, void *, void **) = find("SecChooseIdentity");
    int32_t (*chooseIdentitySheet)(void *, void *, void *, void *) = find("SecChooseIdentityAsSheet");
    int32_t (*displayCertificate)(void *, void *) = find("SecDisplayCertificate"), (*displayGroup)(void *, void *) = find("SecDisplayCertificateGroup");
    int32_t (*editTrust)(void *, void *) = find("SecEditTrust"), (*editTrustSheet)(void *, void *, void *, void *) = find("SecEditTrustAsSheet");
    if (failures) return 1;
    void *chosen = &thing;
    check(chooseIdentity(NULL, &thing, &chosen) == -128 && chosen == NULL && chooseIdentity(NULL, NULL, NULL) == -128, "SecChooseIdentity");
    check(chooseIdentitySheet(&thing, &thing, NULL, &thing) == -128 && displayCertificate(&thing, NULL) == -128
          && displayGroup(&thing, NULL) == -128 && editTrust(NULL, &thing) == -128 && editTrustSheet(&thing, &thing, NULL, &thing) == -128,
          "the certificate panels");

    if (failures) return 1;
    printf("SecurityHI: the URL Access Manager, the keychain calls and the certificate panels passed\n");
    return 0;
}
