#pragma once
#include <os/availability.h>
#include <sys/ioctl.h>
#include <sys/types.h>
#include <IOKit/storage/IOBDTypes.h>

typedef struct {
    uint8_t format;
    uint8_t reserved0008[3];
    uint32_t address;
    uint8_t grantID;
    uint8_t layer;
    uint8_t reserved0080[4];
    uint16_t bufferLength;
    void *buffer;
} dk_bd_read_structure_t;

typedef struct {
    uint8_t format;
    uint8_t keyClass;
    uint8_t blockCount;
    uint8_t reserved0024[1];
    uint32_t address;
    uint8_t grantID;
    uint8_t reserved0072[5];
    uint16_t bufferLength;
    void *buffer;
} dk_bd_report_key_t;

typedef struct {
    uint8_t format;
    uint8_t keyClass;
    uint8_t reserved0016[6];
    uint8_t grantID;
    uint8_t reserved0072[5];
    uint16_t bufferLength;
    void *buffer;
} dk_bd_send_key_t;

typedef struct {
    uint8_t reserved0000[14];
    uint16_t bufferLength;
    void *buffer;
} dk_bd_read_disc_info_t;

typedef struct {
    uint8_t reserved0000[4];
    uint32_t address;
    uint8_t addressType;
    uint8_t reserved0072[5];
    uint16_t bufferLength;
    void *buffer;
} dk_bd_read_track_info_t;
