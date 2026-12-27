#pragma once
#include <os/availability.h>
#include <ATSUI/ATSUnicodeTypes.h>
#include <AvailabilityMacros.h>

typedef OSStatus (*ATSQuadraticNewPathProcPtr)(void *);
typedef ATSQuadraticNewPathProcPtr ATSQuadraticNewPathUPP;
typedef OSStatus (*ATSQuadraticLineProcPtr)(const Float32Point *, const Float32Point *, void *);
typedef ATSQuadraticLineProcPtr ATSQuadraticLineUPP;
typedef OSStatus (*ATSQuadraticCurveProcPtr)(const Float32Point *, const Float32Point *, const Float32Point *, void *);
typedef ATSQuadraticCurveProcPtr ATSQuadraticCurveUPP;
typedef OSStatus (*ATSQuadraticClosePathProcPtr)(void *);
typedef ATSQuadraticClosePathProcPtr ATSQuadraticClosePathUPP;
typedef OSStatus (*ATSCubicMoveToProcPtr)(const Float32Point *, void *);
typedef ATSCubicMoveToProcPtr ATSCubicMoveToUPP;
typedef OSStatus (*ATSCubicLineToProcPtr)(const Float32Point *, void *);
typedef ATSCubicLineToProcPtr ATSCubicLineToUPP;
typedef OSStatus (*ATSCubicCurveToProcPtr)(const Float32Point *, const Float32Point *, const Float32Point *, void *);
typedef ATSCubicCurveToProcPtr ATSCubicCurveToUPP;
typedef OSStatus (*ATSCubicClosePathProcPtr)(void *);
typedef ATSCubicClosePathProcPtr ATSCubicClosePathUPP;
