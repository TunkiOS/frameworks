# ToneLibrary

The private framework that knows the ringtones and alert sounds of a Mac, and plays them. Clock uses it, for one.

| Part | What it does |
|---|---|
| `TLToneManager` | The usual tone of each type of alert, and the name and file of a tone. |
| `TLAlertConfiguration` | What an alert sounds like. |
| `TLAlert` | Plays a tone or a sound file with AVFAudio, once or over and over, and tells how that ended. |
| `ToneLibraryPrivate` | The types and their tones, the search for a tone's file, and the course of playing, without the Objective-C runtime. |

The sounds are Apple's, and aren't here. Tones are looked for in this framework's resources, in the folders `Ringtones` and `AlertTones`,
and then in those of the system's ToneLibrary. Without any, no tone is valid, an alert falls back to the tone of its type, and playing it
ends with `TLAlertPlaybackCompletionTypeFailed`.

## Not here

- Choosing another tone for a type, which Apple's keeps in the preferences of a service.
- Tones from the iTunes Store or the media library, tones as strings of data, and vibrations.
- An alert that plays a file has no `toneIdentifier`. Apple's makes one up for it.
- Apple's other classes, and most of its constants.
