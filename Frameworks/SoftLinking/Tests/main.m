// The two functions of SoftLinking, called through this project's header. Every check holds for Apple's SoftLinking on macOS 27.0 too.
#include <SoftLinking/SoftLinking.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int passed, failed;
#define CHECK(condition) do { if (condition) passed++; else { failed++; printf("line %d: %s\n", __LINE__, #condition); } } while (0)

static int lines(const char *text) {
    int count = *text != 0;
    for (; *text; text++) count += *text == '\n' && text[1] != 0;
    return count;
}

int main(void) {
    const char *missing = "/nonexistent/first.dylib", *alsoMissing = "/nonexistent/second.dylib", *present = "/usr/lib/libz.1.dylib";
    char untouched, *error = &untouched;

    // The first library that loads is opened, and the error is left as it was.
    const char *one[] = {present, NULL};
    void *handle = _sl_dlopen(one, &error);
    CHECK(handle != NULL && error == &untouched);
    CHECK(handle && dlsym(handle, "zlibVersion") != NULL);
    // Symbols of other libraries aren't found through the handle.
    CHECK(handle && dlsym(handle, "printf") == NULL);
    const char *second[] = {missing, present, NULL};
    CHECK(_sl_dlopen(second, &error) != NULL && error == &untouched);
    CHECK(_sl_dlopen(second, NULL) != NULL && _sl_dlopen_audited(second) != NULL && _sl_dlopen_audited(one) != NULL);
    const char *leaf[] = {"libz.1.dylib", NULL};
    CHECK(_sl_dlopen(leaf, NULL) != NULL);

    // None loads: one message for each path, in order.
    const char *none[] = {missing, alsoMissing, NULL};
    error = NULL;
    CHECK(_sl_dlopen(none, &error) == NULL && error != NULL);
    if (error) {
        const char *first = strstr(error, missing), *last = strstr(error, alsoMissing);
        CHECK(first && last && first < last && lines(error) == 2 && strncmp(error, "dlopen(", 7) == 0);
        free(error);
    }
    const char *single[] = {missing, NULL};
    error = NULL;
    CHECK(_sl_dlopen(single, &error) == NULL && error && lines(error) == 1 && strstr(error, missing));
    free(error);
    CHECK(_sl_dlopen(none, NULL) == NULL && _sl_dlopen_audited(none) == NULL);

    // An empty list gives an empty message.
    const char *empty[] = {NULL};
    error = NULL;
    CHECK(_sl_dlopen(empty, &error) == NULL && error && *error == 0);
    free(error);
    CHECK(_sl_dlopen_audited(empty) == NULL);

    printf("%d passed, %d failed\n", passed, failed);
    return failed != 0;
}
