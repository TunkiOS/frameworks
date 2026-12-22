#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDigiHubEventClass = 'dhub'
};

enum {
    kDigiHubMusicCD = 'aucd',
    kDigiHubPictureCD = 'picd',
    kDigiHubVideoDVD = 'vdvd',
    kDigiHubBlankCD = 'bcd ',
    kDigiHubBlankDVD = 'bdvd'
};

#ifdef __cplusplus
}
#endif
