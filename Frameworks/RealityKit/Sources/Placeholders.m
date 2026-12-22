// Placeholder bodies for what RealityKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <RealityKit/RealityKit.h>
#import <RealityKit/RealityKitConfig.h>
#import <RealityKit/RealityKitGeometryModifier.h>
#import <RealityKit/RealityKitMaterialParameters.h>
#import <RealityKit/RealityKitSurfaceShader.h>
#import <RealityKit/RealityKitTextures.h>
#import <RealityKit/RealityKitTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "RealityKit: %s is not implemented\n", name);
    abort();
}
