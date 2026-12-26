# OpenCL

OpenCL for 64-bit macOS as a Mac without an OpenCL device has it, written in Swift.

Every Mac has the framework, and programs call it without asking whether it is there. Here it is complete, and says
that there is no platform and no device, so a program falls back to what it does without OpenCL.

## What is here

- 8 headers, with the declarations the SDK fixes, and all 157 functions they declare.
- No platform and no device. As nothing can be made without one, every function that takes an object gives the error
  for one that isn't valid, and leaves results alone. The errors are those the system gives for missing objects.
- Of the functions of `gcl.h` and `gcl_priv.h`, those that need no device: copies of memory, timers and logging, which
  the environment's `CL_LOG_ERRORS` (`stdout`, `stderr` or `console`) turns on.
- `Private/Sources/OpenCLPrivate`: the error names, the checks of calls for lists, copies of boxes and log lines. It
  builds on Linux.

## What is not

- Devices: nothing compiles or runs a kernel.
- Function-like macros: `CL_ALIGNED`, `CL_DEPRECATED`, `_CL_STRINGIFY`, `__CL_STRINGIFY`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
swift test --filter OpenCLPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OpenCL
Scripts/check-scaffold.py OpenCL
```
