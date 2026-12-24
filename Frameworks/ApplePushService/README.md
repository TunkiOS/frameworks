# ApplePushService

The private framework that connects a program to Apple's push service. It has no public header or documentation; only the names of the service's
environments are here, which programs compare with the value of their entitlement.

## Layout

- `include/ApplePushService`: a header written for this project. The names are in the SDK's list of exports.
- `Sources`: the three names.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Not implemented

Connections to the push service, their delegates, messages and tokens, and all other names, classes and functions of the framework. Nothing here
talks to a push service.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ApplePushService
```
