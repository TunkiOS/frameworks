# MetalPerformanceShaders

The public C and Objective-C interface of MetalPerformanceShaders for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 4 functions (`Sources/Placeholders.m`).
- It re-exports MPSBenchmarkLoop, MPSCore, MPSFunctions, MPSHost, MPSImage, MPSMatrix, MPSNDArray, MPSNeuralNetwork, MPSRayIntersector, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MetalPerformanceShaders .build/scaffolds/MetalPerformanceShaders
Scripts/check-scaffold.py MetalPerformanceShaders
```
