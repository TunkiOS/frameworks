// The constants GLUT exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <GLUT/copy.h>
#import <GLUT/extrude.h>
#import <GLUT/glsmap.h>
#import <GLUT/glsmapint.h>
#import <GLUT/glut.h>
#import <GLUT/glutbitmap.h>
#import <GLUT/glutf90.h>
#import <GLUT/glutstroke.h>
#import <GLUT/gutil.h>
#import <GLUT/intersect.h>
#import <GLUT/port.h>
#import <GLUT/rot.h>
#import <GLUT/segment.h>
#import <GLUT/tube.h>
#import <GLUT/tube_gc.h>
#import <GLUT/vvector.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

gleGC *_gle_gc;
void *glutBitmap8By13;
void *glutBitmap9By15;
void *glutBitmapHelvetica10;
void *glutBitmapHelvetica12;
void *glutBitmapHelvetica18;
void *glutBitmapTimesRoman10;
void *glutBitmapTimesRoman24;
void *glutStrokeMonoRoman;
void *glutStrokeRoman;
