/*
 * A platform library for the tests: a desktop that opens web links only.
 */
#include <string.h>
#include "TKP.h"
#include "TKPDesktop.h"

static TKPStatus openURL(const char *url) { return strncmp(url, "https:", 6) == 0 ? kTKPStatusSuccess : kTKPStatusUnavailable; }
static const TKPDesktopInterface desktop = {.size = sizeof desktop, .version = kTKPDesktopVersion, .openURL = openURL};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }
static const void *extension(const char *name, uint32_t version) { return strcmp(name, kTKPDesktopExtension) == 0 ? &desktop : NULL; }

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {.size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .extension = extension};
    return &table;
}
