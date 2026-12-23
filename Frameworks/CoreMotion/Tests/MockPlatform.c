/*
 * A platform library for the tests: a device that lies on its back until mockTilt turns it. Its sensors send a reading in each
 * pumpEvents while they run, a hundredth of a second apart. mockInterval says how often one was asked for, or 0.
 */
#include <math.h>
#include <string.h>
#include "TKP.h"
#include "TKPInput.h"

static const TKPInputHandler *handler;
static double interval[5], tilt, now;

void mockTilt(double angle) { tilt = angle; }
double mockInterval(int kind) { return interval[kind]; }

static TKPStatus start(const TKPInputHandler *given) {
    handler = given;
    return kTKPStatusSuccess;
}
static bool hasSensor(TKPSensorKind kind) { return kind != kTKPSensorMagnetometer && kind != kTKPSensorAmbientLight; }
static TKPStatus startSensor(TKPSensorKind kind, double given) {
    if (!hasSensor(kind)) return kTKPStatusUnsupported;
    interval[kind] = given;
    return kTKPStatusSuccess;
}
static void stopSensor(TKPSensorKind kind) { interval[kind] = 0; }
static const TKPInputInterface input = {
    .size = sizeof input, .version = kTKPInputVersion, .start = start, .hasSensor = hasSensor, .startSensor = startSensor, .stopSensor = stopSensor};

static TKPStatus initialize(const TKPHost *host) { return kTKPStatusSuccess; }

static void send(TKPSensorKind kind, double x, double y, double z) {
    if (interval[kind]) handler->sensorReading(handler->context, &(TKPSensorReading){sizeof(TKPSensorReading), kind, now, x, y, z});
}
static size_t pumpEvents(double timeout) {
    now += 0.01;
    send(kTKPSensorGyroscope, 0, 0, 0);
    send(kTKPSensorAccelerometer, -9.80665 * sin(tilt), 0, 9.80665 * cos(tilt));
    send(kTKPSensorPressure, now < 0.05 ? 1013.25 : 1001.2, 0, 0);
    return 0;
}

static const void *extension(const char *name, uint32_t version) { return strcmp(name, kTKPInputExtension) == 0 ? &input : NULL; }

const TKPInterface *TKPGetInterface(uint32_t version) {
    static TKPInterface table = {
        .size = sizeof table, .version = kTKPVersion, .name = "mock", .initialize = initialize, .pumpEvents = pumpEvents, .extension = extension};
    return &table;
}
