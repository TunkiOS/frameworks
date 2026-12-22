// Placeholder bodies for what SpeechSynthesis declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SpeechSynthesis/SpeechSynthesis.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SpeechSynthesis: %s is not implemented\n", name);
    abort();
}

OSErr ContinueSpeech(SpeechChannel _Nonnull chan) { Stop(__func__); }
OSErr CopyPhonemesFromText(SpeechChannel _Nonnull chan, CFStringRef _Nonnull text, CFStringRef _Nullable *phonemes) { Stop(__func__); }
OSErr CopySpeechProperty(SpeechChannel _Nonnull chan, CFStringRef _Nonnull property, CFTypeRef _Nullable *object) { Stop(__func__); }
OSErr CountVoices(SInt16 * _Nonnull numVoices) { Stop(__func__); }
OSErr DisposeSpeechChannel(SpeechChannel _Nonnull chan) { Stop(__func__); }
void DisposeSpeechDoneUPP(SpeechDoneUPP _Nonnull userUPP) { Stop(__func__); }
void DisposeSpeechErrorUPP(SpeechErrorUPP _Nonnull userUPP) { Stop(__func__); }
void DisposeSpeechPhonemeUPP(SpeechPhonemeUPP _Nonnull userUPP) { Stop(__func__); }
void DisposeSpeechSyncUPP(SpeechSyncUPP _Nonnull userUPP) { Stop(__func__); }
void DisposeSpeechTextDoneUPP(SpeechTextDoneUPP _Nonnull userUPP) { Stop(__func__); }
void DisposeSpeechWordUPP(SpeechWordUPP _Nonnull userUPP) { Stop(__func__); }
OSErr GetIndVoice(SInt16 index, VoiceSpec * _Nonnull voice) { Stop(__func__); }
OSErr GetSpeechInfo(SpeechChannel _Nonnull chan, OSType selector, void * _Nonnull speechInfo) { Stop(__func__); }
OSErr GetSpeechPitch(SpeechChannel _Nonnull chan, Fixed * _Nonnull pitch) { Stop(__func__); }
OSErr GetSpeechRate(SpeechChannel _Nonnull chan, Fixed * _Nonnull rate) { Stop(__func__); }
OSErr GetVoiceDescription(const VoiceSpec * _Nullable voice, VoiceDescription * _Nullable info, long infoLength) { Stop(__func__); }
OSErr GetVoiceInfo(const VoiceSpec * _Nullable voice, OSType selector, void * _Nonnull voiceInfo) { Stop(__func__); }
void InvokeSpeechDoneUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, SpeechDoneUPP _Nonnull userUPP) { Stop(__func__); }
void InvokeSpeechErrorUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, OSErr theError, long bytePos, SpeechErrorUPP _Nonnull userUPP) { Stop(__func__); }
void InvokeSpeechPhonemeUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, SInt16 phonemeOpcode, SpeechPhonemeUPP _Nonnull userUPP) { Stop(__func__); }
void InvokeSpeechSyncUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, OSType syncMessage, SpeechSyncUPP _Nonnull userUPP) { Stop(__func__); }
void InvokeSpeechTextDoneUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, const void * _Nullable * _Nullable nextBuf, unsigned long * _Nonnull byteLen, SInt32 * _Nonnull controlFlags, SpeechTextDoneUPP _Nonnull userUPP) { Stop(__func__); }
void InvokeSpeechWordUPP(SpeechChannel _Nonnull chan, SRefCon _Nonnull refCon, unsigned long wordPos, UInt16 wordLen, SpeechWordUPP _Nonnull userUPP) { Stop(__func__); }
OSErr MakeVoiceSpec(OSType creator, OSType id, VoiceSpec * _Nonnull voice) { Stop(__func__); }
OSErr NewSpeechChannel(VoiceSpec * _Nullable voice, SpeechChannel _Nullable * _Nonnull chan) { Stop(__func__); }
SpeechDoneUPP _Nonnull NewSpeechDoneUPP(SpeechDoneProcPtr _Nonnull userRoutine) { Stop(__func__); }
SpeechErrorUPP _Nonnull NewSpeechErrorUPP(SpeechErrorProcPtr _Nonnull userRoutine) { Stop(__func__); }
SpeechPhonemeUPP _Nonnull NewSpeechPhonemeUPP(SpeechPhonemeProcPtr _Nonnull userRoutine) { Stop(__func__); }
SpeechSyncUPP _Nonnull NewSpeechSyncUPP(SpeechSyncProcPtr _Nonnull userRoutine) { Stop(__func__); }
SpeechTextDoneUPP _Nonnull NewSpeechTextDoneUPP(SpeechTextDoneProcPtr _Nonnull userRoutine) { Stop(__func__); }
SpeechWordUPP _Nonnull NewSpeechWordUPP(SpeechWordProcPtr _Nonnull userRoutine) { Stop(__func__); }
OSErr PauseSpeechAt(SpeechChannel _Nonnull chan, SInt32 whereToPause) { Stop(__func__); }
OSErr SetSpeechInfo(SpeechChannel _Nonnull chan, OSType selector, const void * _Nullable speechInfo) { Stop(__func__); }
OSErr SetSpeechPitch(SpeechChannel _Nonnull chan, Fixed pitch) { Stop(__func__); }
OSErr SetSpeechProperty(SpeechChannel _Nonnull chan, CFStringRef _Nonnull property, CFTypeRef _Nullable object) { Stop(__func__); }
OSErr SetSpeechRate(SpeechChannel _Nonnull chan, Fixed rate) { Stop(__func__); }
OSErr SpeakBuffer(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes, SInt32 controlFlags) { Stop(__func__); }
OSErr SpeakCFString(SpeechChannel _Nonnull chan, CFStringRef _Nonnull aString, CFDictionaryRef _Nullable options) { Stop(__func__); }
OSErr SpeakString(ConstStr255Param _Nonnull textToBeSpoken) { Stop(__func__); }
OSErr SpeakText(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes) { Stop(__func__); }
SInt16 SpeechBusy(void) { Stop(__func__); }
SInt16 SpeechBusySystemWide(void) { Stop(__func__); }
NumVersion SpeechManagerVersion(void) { Stop(__func__); }
OSErr SpeechSynthesisRegisterModuleURL(CFURLRef _Nonnull url) { Stop(__func__); }
OSErr SpeechSynthesisUnregisterModuleURL(CFURLRef _Nonnull url) { Stop(__func__); }
OSErr StopSpeech(SpeechChannel _Nonnull chan) { Stop(__func__); }
OSErr StopSpeechAt(SpeechChannel _Nonnull chan, SInt32 whereToStop) { Stop(__func__); }
OSErr TextToPhonemes(SpeechChannel _Nonnull chan, const void * _Nonnull textBuf, unsigned long textBytes, Handle _Nonnull phonemeBuf, long * _Nonnull phonemeBytes) { Stop(__func__); }
OSErr UseDictionary(SpeechChannel _Nonnull chan, Handle _Nonnull dictionary) { Stop(__func__); }
OSErr UseSpeechDictionary(SpeechChannel _Nonnull chan, CFDictionaryRef _Nonnull speechDictionary) { Stop(__func__); }
