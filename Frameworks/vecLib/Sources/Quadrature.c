// Integration of a function over an interval with 15-point Gauss-Kronrod rules: the non-adaptive integrator
// tries the whole interval, then its halves, then its quarters; the adaptive ones bisect the piece with the
// largest error estimate until the tolerance is met or the pieces run out. Infinite bounds are mapped onto
// (0, 1] by x = a + (1 - t) / t and its mirror images.

#include <vecLib/Quadrature/Quadrature.h>

#include <float.h>
#include <math.h>
#include <stdlib.h>

static const double kronrod_nodes[8] = {
    0.991455371120812639206854697526329, 0.949107912342758524526189684047851, 0.864864423359769072789712788640926,
    0.741531185599394439863864773280788, 0.586087235467691130294144845693013, 0.405845151377397166906606412076961,
    0.207784955007898467600689403773245, 0.0,
};
static const double kronrod_weights[8] = {
    0.022935322010529224963732008058970, 0.063092092629978553290700663189204, 0.104790010322250183839876322541518,
    0.140653259715525918745189590510238, 0.169004726639267902826583426598550, 0.190350578064785409913256402421014,
    0.204432940075298892414161999234649, 0.209482141084727828012999174891714,
};
// The 7-point Gauss rule's weights, at the odd Kronrod nodes and the centre.
static const double gauss_weights[4] = {
    0.129484966168869693270611432679082, 0.279705391489276667901467771423780, 0.381830050505118944950369775488975,
    0.417959183673469387755102040816327,
};

typedef struct integrand {
    const quadrature_integrate_function *f;
    int mapping; // 0 finite; 1 [a, +inf); 2 (-inf, b]; 3 (-inf, +inf)
    double bound;
} integrand;

/// The 15 values of the integrand at t's nodes, mapped as `g` says.
static void evaluate(const integrand *g, const double *t, double *y, size_t n) {
    double x[15];
    for (size_t i = 0; i < n; i++) {
        double u = t[i];
        switch (g->mapping) {
        case 1: x[i] = g->bound + (1 - u) / u; break;
        case 2: x[i] = g->bound - (1 - u) / u; break;
        case 3: x[i] = (1 - u) / u; break;
        default: x[i] = u; break;
        }
    }
    g->f->fun(g->f->fun_arg, n, x, y);
    for (size_t i = 0; i < n; i++) {
        double u = t[i];
        if (g->mapping) y[i] /= u * u;
    }
    if (g->mapping == 3) {
        // f(x) + f(-x) over (0, 1]: evaluate the mirror image too.
        double m[15], z[15];
        for (size_t i = 0; i < n; i++) m[i] = -x[i];
        g->f->fun(g->f->fun_arg, n, m, z);
        for (size_t i = 0; i < n; i++) y[i] += z[i] / (t[i] * t[i]);
    }
}

/// One Gauss-Kronrod step over [a, b]: the estimate and its error.
static double rule(const integrand *g, double a, double b, double *error) {
    double centre = (a + b) / 2, half = (b - a) / 2, t[15], y[15];
    for (int i = 0; i < 7; i++) { t[2 * i] = centre - half * kronrod_nodes[i]; t[2 * i + 1] = centre + half * kronrod_nodes[i]; }
    t[14] = centre;
    evaluate(g, t, y, 15);
    double kronrod = y[14] * kronrod_weights[7], gauss = y[14] * gauss_weights[3];
    for (int i = 0; i < 7; i++) {
        double pair = y[2 * i] + y[2 * i + 1];
        kronrod += pair * kronrod_weights[i];
        if (i & 1) gauss += pair * gauss_weights[i / 2];
    }
    *error = fabs((kronrod - gauss) * half);
    return kronrod * half;
}

typedef struct piece { double a, b, value, error; } piece;

static int met(double error, double total, const quadrature_integrate_options *options) {
    return error <= fmax(options->abs_tolerance, options->rel_tolerance * fabs(total));
}

/// Fills in what the caller asked to be told and gives the result back.
static double finish(double result, quadrature_status outcome, double error, quadrature_status *status, double *abs_error) {
    if (status) *status = outcome;
    if (abs_error) *abs_error = error;
    return result;
}

__attribute__((visibility("default")))
double quadrature_integrate(const quadrature_integrate_function *f, double a, double b, const quadrature_integrate_options *options,
                            quadrature_status *status, double *abs_error, size_t workspace_size, void *restrict workspace) {
    // QUIRK: the refusals below were observed on macOS 27.0 by calling quadrature_integrate with each option out
    // of range in turn: an unknown integrator gives QUADRATURE_ERROR and leaves the error estimate alone; the rest
    // give QUADRATURE_INVALID_ARG_ERROR, 0 and an error estimate of 0. Pinned by "refusals" in Tests/main.m.
    quadrature_integrator kind = options->integrator;
    if (kind != QUADRATURE_INTEGRATE_QNG && kind != QUADRATURE_INTEGRATE_QAG && kind != QUADRATURE_INTEGRATE_QAGS) {
        if (status) *status = QUADRATURE_ERROR;
        return 0;
    }
    int adaptive = kind != QUADRATURE_INTEGRATE_QNG, unbounded = isinf(a) || isinf(b);
    size_t points = options->qag_points_per_interval, limit = options->max_intervals;
    size_t each = kind == QUADRATURE_INTEGRATE_QAG ? QUADRATURE_INTEGRATE_QAG_WORKSPACE_PER_INTERVAL
                                                   : QUADRATURE_INTEGRATE_QAGS_WORKSPACE_PER_INTERVAL;
    int refused =
        // No tolerance at all: neither an absolute one nor a relative one the arithmetic can reach.
        (options->abs_tolerance <= 0 && options->rel_tolerance < fmax(50 * DBL_EPSILON, 0.5e-28)) ||
        (!adaptive && unbounded) ||
        (adaptive && limit == 0) ||
        (kind == QUADRATURE_INTEGRATE_QAG && points != 0 && points != 15 && points != 21 && points != 31 && points != 41 &&
         points != 51 && points != 61) ||
        (adaptive && workspace && workspace_size < limit * each);
    if (refused) return finish(0, QUADRATURE_INVALID_ARG_ERROR, 0, status, abs_error);
    // QUIRK: observed on macOS 27.0: QUADRATURE_INTEGRATE_QAG has no mapping for an infinite bound and answers
    // NaN, with QUADRATURE_INTEGRATE_MAX_EVAL_ERROR when both bounds are infinite and
    // QUADRATURE_INTEGRATE_BAD_BEHAVIOUR_ERROR when one is. Pinned by "infinite bounds" in Tests/main.m.
    if (kind == QUADRATURE_INTEGRATE_QAG && unbounded)
        return finish(NAN, isinf(a) && isinf(b) ? QUADRATURE_INTEGRATE_MAX_EVAL_ERROR : QUADRATURE_INTEGRATE_BAD_BEHAVIOUR_ERROR,
                      NAN, status, abs_error);

    double sign = 1;
    if (a > b) { double t = a; a = b; b = t; sign = -1; }
    integrand g = {f, 0, 0};
    double lo = a, hi = b;
    if (unbounded) {
        if (isinf(a) && isinf(b)) g.mapping = 3;
        else if (isinf(b)) { g.mapping = 1; g.bound = a; }
        else { g.mapping = 2; g.bound = b; }
        lo = 0; hi = 1;
    }

    if (!adaptive) {
        // The whole interval, then 2 and 4 equal pieces of it.
        double total = 0, error = 0;
        for (int pieces = 1; pieces <= 4; pieces *= 2) {
            total = 0; error = 0;
            for (int i = 0; i < pieces; i++) {
                double e, width = (hi - lo) / pieces;
                total += rule(&g, lo + i * width, i + 1 == pieces ? hi : lo + (i + 1) * width, &e);
                error += e;
            }
            if (met(error, total, options)) return finish(sign * total, QUADRATURE_SUCCESS, error, status, abs_error);
        }
        return finish(sign * total, QUADRATURE_INTEGRATE_MAX_EVAL_ERROR, error, status, abs_error);
    }

    piece *pieces = malloc(limit * sizeof(piece));
    if (!pieces) return finish(0, QUADRATURE_ALLOC_ERROR, 0, status, abs_error);
    size_t count = 1;
    pieces[0].a = lo; pieces[0].b = hi;
    pieces[0].value = rule(&g, lo, hi, &pieces[0].error);
    double total = pieces[0].value, error = pieces[0].error;
    quadrature_status outcome = QUADRATURE_SUCCESS;
    // QUIRK: observed on macOS 27.0: with one interval allowed, QUADRATURE_INTEGRATE_QAGS reports
    // QUADRATURE_INTEGRATE_MAX_EVAL_ERROR beside a result that met the tolerance; QUADRATURE_INTEGRATE_QAG reports
    // success. Pinned by "one interval" in Tests/main.m.
    if (kind == QUADRATURE_INTEGRATE_QAGS && limit == 1) outcome = QUADRATURE_INTEGRATE_MAX_EVAL_ERROR;
    while (!met(error, total, options)) {
        if (count >= limit || isnan(error) || isnan(total)) { outcome = QUADRATURE_INTEGRATE_MAX_EVAL_ERROR; break; }
        size_t worst = 0;
        for (size_t i = 1; i < count; i++) if (pieces[i].error > pieces[worst].error) worst = i;
        piece p = pieces[worst];
        double middle = (p.a + p.b) / 2, e1, e2;
        double v1 = rule(&g, p.a, middle, &e1), v2 = rule(&g, middle, p.b, &e2);
        pieces[worst] = (piece){p.a, middle, v1, e1};
        pieces[count++] = (piece){middle, p.b, v2, e2};
        total = 0; error = 0;
        for (size_t i = 0; i < count; i++) { total += pieces[i].value; error += pieces[i].error; }
    }
    free(pieces);
    return finish(sign * total, outcome, error, status, abs_error);
}
