# RunningBoardServices

The private framework that programs ask to keep a process running, through the service that suspends and ends processes on Apple's systems. It has no
public header or documentation, so only the part is here that programs need which hold an assertion for themselves while they work.

## Layout

- `include/RunningBoardServices`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0,
  and the error domains are in the SDK's list of exports.
- `Private/Sources/RunningBoardServicesPrivate`: what a target names and how an assertion is taken and ended. It builds on Linux.
- `Sources`: `RBSTarget`, `RBSAttribute`, `RBSDomainAttribute` and `RBSAssertion`, and the error domains.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Behavior

- Nothing suspends or ends processes here, so an assertion about the process that asks is taken at once, whatever attributes it names. Which domains
  and names Apple's service knows isn't known, so none is refused.
- An assertion about another process, or about the system, is refused with code 2 of `RBSAssertionErrorDomain`: there is no service to ask.
- An assertion that has ended, or was refused, can't be taken again (code 1), as with Apple's.

## Differences

- Apple's service refuses attributes that it has no definition for, and asks for entitlements. This one does neither.
- Taking an assertion that is held already works again here. What Apple's does wasn't seen, because none could be taken in a test.

## Not implemented

Identifiers and descriptors of assertions, their state, observers and handlers for when they end, legacy and other attributes, process handles,
states, predicates and monitors, launching and ending processes, coding, and all other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh RunningBoardServices
swift test --filter RunningBoardServicesPrivateTests
```
