#pragma once
#include <os/availability.h>
#include <sys/ioctl.h>
#include <IOKit/storage/IOCDTypes.h>

typedef struct {
    uint64_t offset;
    uint8_t sectorArea;
    uint8_t sectorType;
    uint8_t reserved0080[10];
    uint32_t bufferLength;
    void *buffer;
} dk_cd_read_t;

typedef struct {
    CDISRC isrc;
    uint8_t track;
    uint8_t reserved0112[2];
} dk_cd_read_isrc_t;

typedef struct {
    CDMCN mcn;
    uint8_t reserved0112[2];
} dk_cd_read_mcn_t;

typedef struct {
    uint8_t format;
    uint8_t formatAsTime;
    uint8_t reserved0016[5];
    union {
        uint8_t session;
        uint8_t track;
    } address;
    uint8_t reserved0064[6];
    uint16_t bufferLength;
    void *buffer;
} dk_cd_read_toc_t;

typedef struct {
    uint8_t reserved0000[14];
    uint16_t bufferLength;
    void *buffer;
} dk_cd_read_disc_info_t;

typedef struct {
    uint8_t reserved0000[4];
    uint32_t address;
    uint8_t addressType;
    uint8_t reserved0072[5];
    uint16_t bufferLength;
    void *buffer;
} dk_cd_read_track_info_t;
