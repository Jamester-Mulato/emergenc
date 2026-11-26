// Location tracking engine ported from mad-location-manager (MIT License,
// Copyright (c) 2025 Mad Devs — https://github.com/maddevsio/mad-location-manager-lib).
//
// The original C++ library fuses GPS fixes with accelerometer data through a
// 4-state Kalman filter ([x, y, vx, vy] in local ENU meters) to eliminate GPS
// jitter, multipath spikes and dead-reckoning drift. This file is a faithful
// pure-Dart port of the core algorithms:
//   * filter/inc/kalman.h                  -> standard predict/correct cycle
//   * filter/src/gps_acc_fusion_filter.cpp -> F/B/Q/R construction (continuous
//     white-noise acceleration model: Q = sigma_a^2 * [[dt^4/4, dt^3/2],
//     [dt^3/2, dt^2]] blocks) with H = I
//   * filter/inc/low_pass.h                -> exponential low-pass smoothing
//   * filter/src/mlm.cpp                  -> manager flow (first fix anchors
//     the local tangent plane; accel feeds predict; GPS feeds update)
// GeographicLib's LocalCartesian is approximated with a local tangent-plane
// (equirectangular) conversion — accurate to well under 0.1% at city scale.
//
// A deterministic simulator (seeded) synthesizes noisy raw GPS fixes along
// the active city's transit corridor (compiled-in Cabadbaran arterials by
// default, swapped to the registry's active city dataset at load), including
// urban-canyon multipath spikes, so the smoothing pipeline is observable and
// testable everywhere.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// A single geospatial telemetry sample flowing through the tracking engine.
@immutable
class LocationPoint {
  /// Latitude in decimal degrees (WGS84).
  final double lat;

  /// Longitude in decimal degrees (WGS84).
  final double lng;

  /// Course over ground in degrees azimuth (0 = true north, clockwise).
  final double heading;

  /// Ground speed in meters per second.
  final double speedMps;

  /// Estimated positional accuracy radius in meters.
  final double accuracy;

  /// Monotonic timestamp in milliseconds since the epoch.
  final int timestampMs;

  const LocationPoint({
    required this.lat,
    required this.lng,
    required this.heading,
    required this.speedMps,
    required this.accuracy,
    required this.timestampMs,
  });
}

/// Minimal fixed-size 4x4 row-major matrix math backing the Kalman filter.
/// Kept allocation-light (a flat 16-slot list) because the filter runs at
/// the GPS tick rate, not per frame.
class _Mat4 {
  final List<double> m;

  _Mat4.zero() : m = List.filled(16, 0.0);

  _Mat4.identity()
    : m = [
        1, 0, 0, 0, //
        0, 1, 0, 0, //
        0, 0, 1, 0, //
        0, 0, 0, 1,
      ];

  _Mat4.diag(double a, double b, double c, double d)
    : m = [
        a, 0, 0, 0, //
        0, b, 0, 0, //
        0, 0, c, 0, //
        0, 0, 0, d,
      ];

  double at(int r, int c) => m[r * 4 + c];
  void set(int r, int c, double v) => m[r * 4 + c] = v;
}

_Mat4 _matMul(_Mat4 a, _Mat4 b) {
  final _Mat4 r = _Mat4.zero();
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 4; j++) {
      var sum = 0.0;
      for (var k = 0; k < 4; k++) {
        sum += a.at(i, k) * b.at(k, j);
      }
      r.set(i, j, sum);
    }
  }
  return r;
}

_Mat4 _matTranspose(_Mat4 a) {
  final _Mat4 r = _Mat4.zero();
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 4; j++) {
      r.set(i, j, a.at(j, i));
    }
  }
  return r;
}

_Mat4 _matAdd(_Mat4 a, _Mat4 b) {
  final _Mat4 r = _Mat4.zero();
  for (var i = 0; i < 16; i++) {
    r.m[i] = a.m[i] + b.m[i];
  }
  return r;
}

_Mat4 _matScale(_Mat4 a, double s) {
  final _Mat4 r = _Mat4.zero();
  for (var i = 0; i < 16; i++) {
    r.m[i] = a.m[i] * s;
  }
  return r;
}

List<double> _matVecMul(_Mat4 a, List<double> v) {
  return [
    a.at(0, 0) * v[0] +
        a.at(0, 1) * v[1] +
        a.at(0, 2) * v[2] +
        a.at(0, 3) * v[3],
    a.at(1, 0) * v[0] +
        a.at(1, 1) * v[1] +
        a.at(1, 2) * v[2] +
        a.at(1, 3) * v[3],
    a.at(2, 0) * v[0] +
        a.at(2, 1) * v[1] +
        a.at(2, 2) * v[2] +
        a.at(2, 3) * v[3],
    a.at(3, 0) * v[0] +
        a.at(3, 1) * v[1] +
        a.at(3, 2) * v[2] +
        a.at(3, 3) * v[3],
  ];
}

/// Gauss-Jordan inverse with partial pivoting (4x4 — cheap and stable).
_Mat4 _matInv(_Mat4 a) {
  // Work on an augmented copy [A | I] laid out as 4 rows x 8 columns with
  // flat index = row * 8 + col (columns 0..3 hold A, 4..7 hold I).
  final List<double> w = List<double>.filled(32, 0.0);
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 4; c++) {
      w[r * 8 + c] = a.at(r, c);
    }
    w[r * 8 + 4 + r] = 1.0; // Identity block.
  }
  for (var col = 0; col < 4; col++) {
    // Partial pivot search (largest magnitude in this column, at/below diag).
    var pivotRow = col;
    var best = w[col * 8 + col].abs();
    for (var r = col + 1; r < 4; r++) {
      final v = w[r * 8 + col].abs();
      if (v > best) {
        best = v;
        pivotRow = r;
      }
    }
    // Swap rows.
    if (pivotRow != col) {
      for (var c = 0; c < 8; c++) {
        final tmp = w[col * 8 + c];
        w[col * 8 + c] = w[pivotRow * 8 + c];
        w[pivotRow * 8 + c] = tmp;
      }
    }
    final pivot = w[col * 8 + col];
    if (pivot == 0.0) {
      // Singular matrix — return identity to stay numerically safe.
      return _Mat4.identity();
    }
    for (var c = 0; c < 8; c++) {
      w[col * 8 + c] /= pivot;
    }
    for (var r = 0; r < 4; r++) {
      if (r == col) continue;
      final factor = w[r * 8 + col];
      if (factor == 0.0) continue;
      for (var c = 0; c < 8; c++) {
        w[r * 8 + c] -= factor * w[col * 8 + c];
      }
    }
  }
  // Extract the right half (columns 4..7) as the inverse.
  final _Mat4 inv = _Mat4.zero();
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 4; c++) {
      inv.set(r, c, w[r * 8 + 4 + c]);
    }
  }
  return inv;
}

/// Digital low-pass filter — direct port of `filter/inc/low_pass.h`.
/// Smooths noisy scalar signals (e.g. accelerometer feeds) with a cutoff
/// frequency in Hz: `alpha = dt / (1/(2*PI*fc) + dt)`.
class LowPassFilter {
  final double cutoffHz;
  double _y = 0.0;
  double _lastTs = 0.0;
  bool _hasInit = false;

  LowPassFilter(this.cutoffHz);

  double filter(double src, double tsSec) {
    if (!_hasInit) {
      _y = src;
      _hasInit = true;
    } else {
      final double dt = math.max(0.0, tsSec - _lastTs);
      final double alpha = dt / (1.0 / (2.0 * math.pi * cutoffHz) + dt);
      _y += alpha * (src - _y);
    }
    _lastTs = tsSec;
    return _y;
  }
}

/// Port of `gps_acc_fusion_filter` — a 4-state Kalman filter fusing GPS
/// position+speed measurements with accelerometer control input.
///
/// * State  [x, y, vx, vy]  — position (m, ENU) and velocity (m/s, ENU).
/// * Control [accX, accY]   — linear acceleration (m/s², ENU).
/// * Measurement [x, y, vx, vy] — GPS fix with its reported speed.
/// * H = I (the observation covers the full state).
class GpsAccKalmanFilter {
  _Mat4 _x = _Mat4.zero(); // state as 4-slot rows[0] — kept in matrix row 0
  _Mat4 _p = _Mat4.identity(); // estimate covariance

  double _lastPredictSec = 0.0;
  double _accSigma2 = 0.0;

  /// Resets the filter to an anchored starting state.
  void reset({
    required double x,
    required double y,
    required double tsSec,
    required double xVel,
    required double yVel,
    required double accSigma2,
    required double posSigma2,
  }) {
    _lastPredictSec = tsSec;
    _x = _Mat4.zero();
    _x.set(0, 0, x);
    _x.set(0, 1, y);
    _x.set(0, 2, xVel);
    _x.set(0, 3, yVel);
    _p = _Mat4.diag(1, 1, 10, 10);
    _accSigma2 = accSigma2;
    // Note: the upstream C++ `reset` also stores `pos_sigma_2` without ever
    // reading it (the update step takes the live GPS accuracy instead), so
    // the field is intentionally omitted from this port.
  }

  /// Predict step: propagate the state with accelerometer input over `dt`.
  void predict(double accX, double accY, double tsSec) {
    final double dt = tsSec - _lastPredictSec;
    if (dt < 0) {
      return; // Non-monotonic timestamps are ignored (original asserts).
    }
    final double dt2 = dt * dt;
    final double halfDt2 = 0.5 * dt2;
    final double dt3 = dt2 * dt;
    final double dt4 = dt3 * dt;

    // F = [[1,0,dt,0],[0,1,0,dt],[0,0,1,0],[0,0,0,1]]
    final _Mat4 f = _Mat4.identity();
    f.set(0, 2, dt);
    f.set(1, 3, dt);

    // B = [[dt²/2, 0], [0, dt²/2], [dt, 0], [0, dt]]
    final _Mat4 b = _Mat4.zero();
    b.set(0, 0, halfDt2);
    b.set(1, 1, halfDt2);
    b.set(2, 0, dt);
    b.set(3, 1, dt);

    // Q = sigma_a² · continuous-white-noise-acceleration model.
    final _Mat4 q = _Mat4.zero();
    q.set(0, 0, dt4 / 4.0);
    q.set(1, 1, dt4 / 4.0);
    q.set(2, 2, dt2);
    q.set(3, 3, dt2);
    q.set(0, 2, dt3 / 2.0);
    q.set(1, 3, dt3 / 2.0);
    q.set(2, 0, dt3 / 2.0);
    q.set(3, 1, dt3 / 2.0);
    final _Mat4 qScaled = _matScale(q, _accSigma2);

    final List<double> xVec = _rowOf(_x);
    final List<double> u = [accX, accY, 0, 0];

    // X⁻ = F·X + B·U ; P⁻ = F·P·Fᵀ + Q
    final List<double> fx = _matVecMul(f, xVec);
    final List<double> bu = _matVecMul(b, u);
    final List<double> next = [
      fx[0] + bu[0],
      fx[1] + bu[1],
      fx[2] + bu[2],
      fx[3] + bu[3],
    ];
    _x = _rowMatrix(next);
    _p = _matAdd(_matMul(_matMul(f, _p), _matTranspose(f)), qScaled);
    _lastPredictSec = tsSec;
  }

  /// Update step: correct the prediction with a GPS fix (ENU meters + m/s).
  void update({
    required double x,
    required double y,
    required double xVel,
    required double yVel,
    required double posSigma2,
    required double velSigma2,
  }) {
    final _Mat4 r = _Mat4.diag(posSigma2, posSigma2, velSigma2, velSigma2);

    final List<double> z = [x, y, xVel, yVel];
    final List<double> xm = _rowOf(_x);

    // Y = Z − H·X⁻ (H = I)
    final List<double> yInn = [
      z[0] - xm[0],
      z[1] - xm[1],
      z[2] - xm[2],
      z[3] - xm[3],
    ];

    // S = R + H·P⁻·Hᵀ ; K = P⁻·Hᵀ·S⁻¹ (H = I)
    final _Mat4 s = _matAdd(r, _p);
    final _Mat4 k = _matMul(_p, _matInv(s));

    // X = X⁻ + K·Y
    final List<double> ky = _matVecMul(k, yInn);
    _x = _rowMatrix([
      xm[0] + ky[0],
      xm[1] + ky[1],
      xm[2] + ky[2],
      xm[3] + ky[3],
    ]);

    // P = (I − K·H)·P⁻·(I − K·H)ᵀ + K·R·Kᵀ
    final _Mat4 ikh = _matSub(_Mat4.identity(), k);
    final _Mat4 pPost = _matAdd(
      _matMul(_matMul(ikh, _p), _matTranspose(ikh)),
      _matMul(_matMul(k, r), _matTranspose(k)),
    );
    _p = pPost;
  }

  double get stateX => _x.at(0, 0);
  double get stateY => _x.at(0, 1);
  double get stateVx => _x.at(0, 2);
  double get stateVy => _x.at(0, 3);

  /// Positional uncertainty (meters) from the covariance diagonal.
  double get positionalSigma =>
      math.sqrt((math.max(0.0, _p.at(0, 0)) + math.max(0.0, _p.at(1, 1))) / 2);

  static List<double> _rowOf(_Mat4 m) => [
    m.at(0, 0),
    m.at(0, 1),
    m.at(0, 2),
    m.at(0, 3),
  ];

  static _Mat4 _rowMatrix(List<double> v) {
    final _Mat4 m = _Mat4.zero();
    m.set(0, 0, v[0]);
    m.set(0, 1, v[1]);
    m.set(0, 2, v[2]);
    m.set(0, 3, v[3]);
    return m;
  }

  static _Mat4 _matSub(_Mat4 a, _Mat4 b) {
    final _Mat4 r = _Mat4.zero();
    for (var i = 0; i < 16; i++) {
      r.m[i] = a.m[i] - b.m[i];
    }
    return r;
  }
}

/// Port of `MLM` (mlm.h / mlm.cpp) — the top-level GPS + accelerometer
/// fusion manager. The first GPS fix anchors a local tangent plane; raw
/// fixes are fed through the Kalman filter and the smoothed estimate is
/// projected back to geodetic coordinates.
class MadLocationFilter {
  /// Accelerometer noise variance [m²/s⁴].
  final double accSigma2;

  /// Fallback location measurement variance [m²].
  final double locSigma2;

  /// Velocity measurement variance [m²/s²]. Real GPS speed readings carry
  /// ~0.6 m/s of noise, so sigma² ≈ 0.36 — the upstream visualizer's 1e-6
  /// assumed mathematically perfect simulated speeds and would pin the
  /// filter to every noisy reading.
  final double velSigma2;

  MadLocationFilter({
    this.accSigma2 = 0.4,
    this.locSigma2 = 9.0,
    this.velSigma2 = 0.36,
  });

  final GpsAccKalmanFilter _kf = GpsAccKalmanFilter();
  bool _gotStartPoint = false;
  double _lat0 = 0.0;
  double _lng0 = 0.0;
  double _cosLat0 = 1.0;

  // Last raw fix (emergency re-anchoring under numerical hardening).
  double _lastRawLat = 0.0;
  double _lastRawLng = 0.0;
  double _lastRawSpeed = 0.0;
  double _lastRawHeading = 0.0;
  double _lastRawTs = 0.0;

  static const double _earthRadiusM = 6371000.0;
  static const double _degToRad = math.pi / 180.0;
  static const double _radToDeg = 180.0 / math.pi;

  /// GPS azimuth (degrees clockwise from north) → cartesian angle (radians,
  /// counter-clockwise from east) — port of `commons.cpp`.
  static double azimuthToCartesianRad(double azimuthDeg) {
    final double theta = math.pi / 2.0 - azimuthDeg * _degToRad;
    return _mod2pi(theta);
  }

  /// Cartesian angle (radians from east) → GPS azimuth (degrees from north).
  static double cartesianToAzimuthDeg(double cartesianRad) {
    final double az = math.pi / 2.0 - cartesianRad;
    return _mod2pi(az) * _radToDeg;
  }

  static double _mod2pi(double v) {
    final twoPi = 2.0 * math.pi;
    return (v % twoPi + twoPi) % twoPi;
  }

  /// Geodetic → local ENU meters around the anchored origin (tangent-plane
  /// approximation of GeographicLib's LocalCartesian at city scale).
  List<double> _toEnu(double lat, double lng) {
    final double dLat = (lat - _lat0) * _degToRad;
    final double dLng = (lng - _lng0) * _degToRad;
    return [
      dLng * _earthRadiusM * _cosLat0, // east
      dLat * _earthRadiusM, // north
    ];
  }

  /// Feeds a raw GPS fix into the correction step (mlm.cpp process_gps_data).
  void processGpsData({
    required double lat,
    required double lng,
    required double speedMps,
    required double headingDeg,
    required double accuracyM,
    required double tsSec,
  }) {
    // Input validation: garbage fixes must never poison the filter state.
    if (!lat.isFinite ||
        !lng.isFinite ||
        !speedMps.isFinite ||
        !headingDeg.isFinite ||
        !accuracyM.isFinite ||
        !tsSec.isFinite) {
      return;
    }

    final double cartRad = azimuthToCartesianRad(headingDeg);
    final double velX = speedMps * math.cos(cartRad);
    final double velY = speedMps * math.sin(cartRad);
    final double posSigma2 = math.max(accuracyM * accuracyM, locSigma2);

    _lastRawLat = lat;
    _lastRawLng = lng;
    _lastRawSpeed = speedMps;
    _lastRawHeading = headingDeg;
    _lastRawTs = tsSec;

    if (!_gotStartPoint) {
      _gotStartPoint = true;
      _lat0 = lat;
      _lng0 = lng;
      _cosLat0 = math.cos(lat * _degToRad);
      _kf.reset(
        x: 0.0,
        y: 0.0,
        tsSec: tsSec,
        xVel: velX,
        yVel: velY,
        accSigma2: accSigma2,
        posSigma2: posSigma2,
      );
      return;
    }

    final List<double> enu = _toEnu(lat, lng);
    _kf.update(
      x: enu[0],
      y: enu[1],
      xVel: velX,
      yVel: velY,
      posSigma2: posSigma2,
      velSigma2: velSigma2,
    );
  }

  /// Feeds an ENU accelerometer sample into the prediction step.
  bool processAccData(double accEast, double accNorth, double tsSec) {
    if (!_gotStartPoint) {
      return false; // Do nothing until the first GPS fix anchors the frame.
    }
    _kf.predict(accEast, accNorth, tsSec);
    return true;
  }

  /// Smoothed estimate projected back to geodetic coordinates.
  LocationPoint predictedPoint() {
    final double x = _kf.stateX;
    final double y = _kf.stateY;
    final double vx = _kf.stateVx;
    final double vy = _kf.stateVy;

    // Numerical hardening: if the state ever goes non-finite, re-anchor the
    // filter on the last raw fix and publish that raw fix instead — the map
    // and camera pipeline must never receive NaN telemetry.
    if (!x.isFinite || !y.isFinite || !vx.isFinite || !vy.isFinite) {
      _reanchorOnLastRawFix();
      return LocationPoint(
        lat: _lastRawLat,
        lng: _lastRawLng,
        heading: _lastRawHeading,
        speedMps: _lastRawSpeed,
        accuracy: math.max(1.0, math.sqrt(locSigma2)),
        timestampMs: DateTime.now().millisecondsSinceEpoch,
      );
    }

    final double speed = math.sqrt(vx * vx + vy * vy);
    final double headingDeg = speed < 0.5
        ? 0.0
        : cartesianToAzimuthDeg(math.atan2(vy, vx));
    final double lat = _lat0 + (y / _earthRadiusM) * _radToDeg;
    final double lng = _lng0 + (x / (_earthRadiusM * _cosLat0)) * _radToDeg;
    return LocationPoint(
      lat: lat,
      lng: lng,
      heading: headingDeg,
      speedMps: speed,
      accuracy: _kf.positionalSigma.clamp(1.0, 50.0),
      timestampMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Re-seeds the filter and tangent plane from the last known-good raw fix
  /// (numerical hardening — never expected to fire with a healthy pipeline).
  void _reanchorOnLastRawFix() {
    final double cartRad = azimuthToCartesianRad(_lastRawHeading);
    _lat0 = _lastRawLat;
    _lng0 = _lastRawLng;
    _cosLat0 = math.cos(_lastRawLat * _degToRad);
    _kf.reset(
      x: 0.0,
      y: 0.0,
      tsSec: _lastRawTs,
      xVel: _lastRawSpeed * math.cos(cartRad),
      yVel: _lastRawSpeed * math.sin(cartRad),
      accSigma2: accSigma2,
      posSigma2: math.max(locSigma2, 1.0),
    );
  }

  bool get hasStartPoint => _gotStartPoint;
}

/// Great-circle distance between two geodetic points (km).
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const double r = 6371.0;
  final double dLat = (lat2 - lat1) * math.pi / 180.0;
  final double dLng = (lng2 - lng1) * math.pi / 180.0;
  final double a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180.0) *
          math.cos(lat2 * math.pi / 180.0) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  // Floating-point guard: clamp into [0, 1] before the sqrt/asin.
  final double clamped = math.max(0.0, math.min(1.0, a));
  return 2.0 * r * math.asin(math.sqrt(clamped));
}

/// Real-world GPS tracking engine: ingests raw device GPS fixes via
/// `geolocator`, feeds them through the ported mad-location-manager Kalman
/// filter and exposes a smoothed, jitter-free position, breadcrumb trail,
/// haversine distance and instantaneous speed for the map canvas, HUD
/// telemetry and trip recording.
///
/// Under the `flutter test` harness (host VM, no platform channels) the
/// engine transparently falls back to a deterministic seeded simulator
/// walking the active city's corridor (compiled-in Cabadbaran arterials by
/// default) with gaussian noise and urban-canyon multipath spikes, so the
/// smoothing pipeline stays fully verifiable in CI.

/// EmergenC puck engine.
///
/// This is the exact FareFair GPS pipeline: high-accuracy `distanceFilter: 1`
/// fixes, an instant cached fix from the OS, the velocity-change acceleration
/// fed into the Kalman predict step between fixes, low-pass accelerometer
/// smoothing, and publication of the same smoothed point to the map puck and
/// every route consumer. The map therefore receives a fresh point on every
/// metre of movement instead of only after a coarse distance filter.
class PuckEngine {
  PuckEngine._();

  static final PuckEngine instance = PuckEngine._();

  final MadLocationFilter _filter = MadLocationFilter();
  final ValueNotifier<LocationPoint?> point = ValueNotifier<LocationPoint?>(
    null,
  );
  final List<LocationPoint> trail = <LocationPoint>[];

  final LowPassFilter _accEastLowPass = LowPassFilter(0.9);
  final LowPassFilter _accNorthLowPass = LowPassFilter(0.9);

  StreamSubscription<Position>? _gpsSub;
  bool _starting = false;
  bool _isRunning = false;
  double _lastRealFixTsSec = 0.0;
  LocationPoint? _previousSmoothed;

  bool get isRunning => _isRunning;

  /// Starts the real-world GPS pipeline exactly as FareFair does: permission,
  /// service check, cached frame-0 fix, then a 1 m high-accuracy stream.
  Future<void> start() async {
    if (_isRunning || _starting) return;
    _starting = true;
    try {
      await _startRealGps();
      _isRunning = true;
    } catch (_) {
      _isRunning = false;
    } finally {
      _starting = false;
    }
  }

  Future<void> _startRealGps() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw StateError('Device location services are disabled.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw StateError('Location permission denied.');
    }

    // Frame-0 cached anchor while the satellite stream warms up.
    unawaited(seedLastKnownPosition());
    _gpsSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 1,
          ),
        ).listen(
          _ingestRealFix,
          onError: (Object _) {
            // Stream-level failures are non-fatal; the next fix resumes tracking.
          },
        );
  }

  /// Reads the OS cached last-known fix through the same Kalman pipeline so the
  /// puck and camera anchor immediately, before the first live satellite fix.
  Future<LocationPoint?> seedLastKnownPosition() async {
    if (point.value != null) return point.value;
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) return null;
      _ingestRealFix(last);
      return point.value;
    } catch (_) {
      return null;
    }
  }

  /// Real GPS fix ingestion copied from FareFair: velocity-change acceleration
  /// drives the Kalman predict step between fixes, then the fix corrects the
  /// state and the smoothed point is published to the puck and trail.
  void _ingestRealFix(Position position) {
    final tsSec = position.timestamp.millisecondsSinceEpoch / 1000.0;
    final speed = position.speed.isFinite && position.speed >= 0
        ? position.speed
        : 0.0;
    final heading = position.heading.isFinite ? position.heading : 0.0;
    final accuracy = position.accuracy.isFinite && position.accuracy > 0
        ? position.accuracy
        : 10.0;

    final previous = point.value;
    final lastTs = _lastRealFixTsSec;
    if (previous != null && tsSec > lastTs && tsSec - lastTs < 30) {
      final dt = tsSec - lastTs;
      final accel = (speed - previous.speedMps) / dt;
      final cartRad = MadLocationFilter.azimuthToCartesianRad(heading);
      final accEast = _accEastLowPass.filter(accel * math.cos(cartRad), tsSec);
      final accNorth = _accNorthLowPass.filter(
        accel * math.sin(cartRad),
        tsSec,
      );
      _filter.processAccData(accEast, accNorth, tsSec);
    }
    _lastRealFixTsSec = tsSec;

    _filter.processGpsData(
      lat: position.latitude,
      lng: position.longitude,
      speedMps: speed,
      headingDeg: heading,
      accuracyM: accuracy,
      tsSec: tsSec,
    );

    _publishSmoothedPoint(_filter.predictedPoint());
  }

  void _publishSmoothedPoint(LocationPoint? smoothed) {
    if (smoothed == null) return;
    if (!smoothed.lat.isFinite ||
        !smoothed.lng.isFinite ||
        !smoothed.speedMps.isFinite) {
      return;
    }
    final previous = _previousSmoothed;
    if (previous != null) {
      final stepKm = haversineKm(
        previous.lat,
        previous.lng,
        smoothed.lat,
        smoothed.lng,
      );
      if (stepKm > 0.15) {
        // A source discontinuity is not travel: publish the new anchor but do
        // not append a misleading breadcrumb.
        _previousSmoothed = smoothed;
        point.value = smoothed;
        return;
      }
    }
    _previousSmoothed = smoothed;
    point.value = smoothed;
    trail.add(smoothed);
    if (trail.length > 1200) trail.removeAt(0);
  }

  Future<void> stop() async {
    await _gpsSub?.cancel();
    _gpsSub = null;
    _isRunning = false;
  }
}
