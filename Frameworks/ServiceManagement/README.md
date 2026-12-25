# ServiceManagement

The public C and Objective-C interface of ServiceManagement for 64-bit macOS. The functions for jobs have
behavior; the rest stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- The four functions for jobs, in Swift: `SMJobSubmit`, `SMJobRemove`, `SMJobCopyDictionary` and
  `SMCopyAllJobDictionaries`. The portable part is the `ServiceManagementPrivate` module
  (`Private/Sources/ServiceManagementPrivate`), which uses nothing of the system and builds on Linux:
  - `Job.swift`: a job read from its dictionary, what is executed, and its environment.
  - `JobTable.swift`: the jobs of a domain by label, their processes, and what is answered of them.
  - `JobError.swift`: the numbers of the errors, their domain, and the names of the two domains.
- `Sources/Jobs.swift` runs the programs and keeps the jobs. `Sources/Functions.swift` has the C functions.
- Placeholders for 1 class and 2 functions (`Sources/Placeholders.m`).
- 6 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## Behavior

- A job is a dictionary with a `Label` and a `Program` or `ProgramArguments`. Its program is run when the
  job is submitted, by the process that submits it, with the job's `EnvironmentVariables` over that
  process's environment and in the job's `WorkingDirectory`. With no `Program`, the first argument is looked
  for in the directories of `PATH`.
- A job is found by its label until it is removed, also after its program has ended. Its dictionary has the
  `Label`, the `Program` and `ProgramArguments` it named, `PID` while its program runs, and `LastExitStatus`,
  which is the status waiting for the process reports and 0 before the program has ended.
- Removing a job tells its program to end. Waiting, the program has 5 seconds before it is killed. Removing
  a label that names no job succeeds, as the system's does.
- The refusals are the system's: an error of the domain `CFErrorDomainLaunchd` with `kSMErrorInvalidPlist`
  for a dictionary with no label, `kSMErrorInvalidSignature` for something that is no dictionary, and
  `kSMErrorAuthorizationFailure` for the system domain with no authorization.
- The system domain's jobs are kept apart from the user's. With an authorization, which is not looked at,
  they are run as the caller.

## What is not

- launchd: jobs are this process's own. They are not seen by other processes, do not outlive the one that
  submitted them, and the jobs of the system are not listed.
- The other keys of a job: `RunAtLoad`, `KeepAlive`, intervals, sockets, paths for standard input and
  output, and the rest. The program is run once, at once.
- A job that has no program to run is refused with `kSMErrorInvalidPlist`, and a label that is taken with
  `kSMErrorInternalFailure`. What the system answers there was not observed, since it would mean handing
  launchd a job it could take. Both are choices made here.
- `SMJobBless`, `SMLoginItemSetEnabled` and the `SMAppService` class: placeholders.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ServiceManagement .build/framework-tests
swift test --filter ServiceManagementPrivateTests
Scripts/check-scaffold.py ServiceManagement
```
