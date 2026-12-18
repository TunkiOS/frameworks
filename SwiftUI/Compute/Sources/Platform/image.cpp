#include "platform/image.h"

#if __APPLE__
#include <dlfcn.h>
#include <mach-o/loader.h>
#include <string.h>
#include <uuid/uuid.h>

// Copies the LC_UUID of the Mach-O image mapped at `base` into `out`. Returns
// false, leaving `out` zeroed, for anything that is not a well-formed image of
// this process's own byte order. The layout is the one in <mach-o/loader.h>.
static bool image_uuid(const void *base, uuid_t out) {
    memset(out, 0, sizeof(uuid_t));

    const uint32_t magic = *(const uint32_t *)base;
    size_t header_size;
    if (magic == MH_MAGIC_64) {
        header_size = sizeof(mach_header_64);
    } else if (magic == MH_MAGIC) {
        header_size = sizeof(mach_header);
    } else {
        return false;
    }

    const mach_header *header = (const mach_header *)base;
    const char *cursor = (const char *)base + header_size;
    const char *limit = cursor + header->sizeofcmds;

    for (uint32_t i = 0; i < header->ncmds; i++) {
        if ((size_t)(limit - cursor) < sizeof(load_command)) {
            return false;
        }
        const load_command *command = (const load_command *)cursor;
        if (command->cmdsize < sizeof(load_command) || command->cmdsize > (size_t)(limit - cursor)) {
            return false;
        }
        if (command->cmd == LC_UUID && command->cmdsize >= sizeof(uuid_command)) {
            memcpy(out, ((const uuid_command *)command)->uuid, sizeof(uuid_t));
            return true;
        }
        cursor += command->cmdsize;
    }
    return false;
}
#endif

#include <strings.h>

void platform_image_infos_for_addresses(unsigned count, const void *_Nonnull addresses[_Nonnull],
                                        platform_image_info_t infos[_Nonnull]) {
    for (unsigned i = 0; i < count; i++) {
        const void *addr = addresses[i];
        bzero(&infos[i], sizeof(platform_image_info_t));

#if __APPLE__
        Dl_info dl_info;
        if (dladdr(addr, &dl_info)) {
            infos[i].offset = (uintptr_t)addr - (uintptr_t)dl_info.dli_fbase;
            image_uuid(dl_info.dli_fbase, infos[i].identifier);
        }
#else
        // TODO
#endif
    }
}
