// Placeholder bodies for what SpeechRecognition declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SpeechRecognition/SpeechRecognition.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SpeechRecognition: %s is not implemented\n", name);
    abort();
}

void DisposeSRCallBackUPP(SRCallBackUPP userUPP) { Stop(__func__); }
void InvokeSRCallBackUPP(SRCallBackStruct *param, SRCallBackUPP userUPP) { Stop(__func__); }
SRCallBackUPP NewSRCallBackUPP(SRCallBackProcPtr userRoutine) { Stop(__func__); }
OSErr SRAddLanguageObject(SRLanguageObject base, SRLanguageObject addon) { Stop(__func__); }
OSErr SRAddText(SRLanguageObject base, const void *text, SInt32 textLength, SRefCon refCon) { Stop(__func__); }
OSErr SRCancelRecognition(SRRecognizer recognizer) { Stop(__func__); }
OSErr SRChangeLanguageObject(SRLanguageObject languageObject, const void *text, SInt32 textLength) { Stop(__func__); }
OSErr SRCloseRecognitionSystem(SRRecognitionSystem system) { Stop(__func__); }
OSErr SRContinueRecognition(SRRecognizer recognizer) { Stop(__func__); }
OSErr SRCountItems(SRSpeechObject container, long *count) { Stop(__func__); }
OSErr SRDrawRecognizedText(SRRecognizer recognizer, const void *dispText, SInt32 dispLength) { Stop(__func__); }
OSErr SRDrawText(SRRecognizer recognizer, const void *dispText, SInt32 dispLength) { Stop(__func__); }
OSErr SREmptyLanguageObject(SRLanguageObject languageObject) { Stop(__func__); }
OSErr SRGetIndexedItem(SRSpeechObject container, SRSpeechObject *item, long index) { Stop(__func__); }
OSErr SRGetLanguageModel(SRRecognizer recognizer, SRLanguageModel *languageModel) { Stop(__func__); }
OSErr SRGetProperty(SRSpeechObject srObject, OSType selector, void *property, Size *propertyLen) { Stop(__func__); }
OSErr SRGetReference(SRSpeechObject srObject, SRSpeechObject *newObjectRef) { Stop(__func__); }
OSErr SRIdle(void) { Stop(__func__); }
OSErr SRNewLanguageModel(SRRecognitionSystem system, SRLanguageModel *model, const void *name, SInt32 nameLength) { Stop(__func__); }
OSErr SRNewLanguageObjectFromDataFile(SRRecognitionSystem system, SRLanguageObject *languageObject, short fRefNum) { Stop(__func__); }
OSErr SRNewLanguageObjectFromHandle(SRRecognitionSystem system, SRLanguageObject *languageObject, Handle lObjHandle) { Stop(__func__); }
OSErr SRNewPath(SRRecognitionSystem system, SRPath *path) { Stop(__func__); }
OSErr SRNewPhrase(SRRecognitionSystem system, SRPhrase *phrase, const void *text, SInt32 textLength) { Stop(__func__); }
OSErr SRNewRecognizer(SRRecognitionSystem system, SRRecognizer *recognizer, OSType sourceID) { Stop(__func__); }
OSErr SRNewWord(SRRecognitionSystem system, SRWord *word, const void *text, SInt32 textLength) { Stop(__func__); }
OSErr SROpenRecognitionSystem(SRRecognitionSystem *system, OSType systemID) { Stop(__func__); }
OSErr SRProcessBegin(SRRecognizer recognizer, Boolean failed) { Stop(__func__); }
OSErr SRProcessEnd(SRRecognizer recognizer, Boolean failed) { Stop(__func__); }
OSErr SRPutLanguageObjectIntoDataFile(SRLanguageObject languageObject, short fRefNum) { Stop(__func__); }
OSErr SRPutLanguageObjectIntoHandle(SRLanguageObject languageObject, Handle lobjHandle) { Stop(__func__); }
OSErr SRReleaseObject(SRSpeechObject srObject) { Stop(__func__); }
OSErr SRRemoveIndexedItem(SRSpeechObject container, long index) { Stop(__func__); }
OSErr SRRemoveLanguageObject(SRLanguageObject base, SRLanguageObject toRemove) { Stop(__func__); }
OSErr SRSetIndexedItem(SRSpeechObject container, SRSpeechObject item, long index) { Stop(__func__); }
OSErr SRSetLanguageModel(SRRecognizer recognizer, SRLanguageModel languageModel) { Stop(__func__); }
OSErr SRSetProperty(SRSpeechObject srObject, OSType selector, const void *property, Size propertyLen) { Stop(__func__); }
OSErr SRSpeakAndDrawText(SRRecognizer recognizer, const void *text, SInt32 textLength) { Stop(__func__); }
OSErr SRSpeakText(SRRecognizer recognizer, const void *speakText, SInt32 speakLength) { Stop(__func__); }
Boolean SRSpeechBusy(SRRecognizer recognizer) { Stop(__func__); }
OSErr SRStartListening(SRRecognizer recognizer) { Stop(__func__); }
OSErr SRStopListening(SRRecognizer recognizer) { Stop(__func__); }
OSErr SRStopSpeech(SRRecognizer recognizer) { Stop(__func__); }
