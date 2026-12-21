import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_responsive_login_ui/models/weather_models.dart';
import 'package:geolocator/geolocator.dart';

class LoginHistoryRepository {
  LoginHistoryRepository({FirebaseFirestore? firestore})
    : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const minInterval = Duration(hours: 12);
  static const minDistanceMeters = 5000.0;

  FirebaseFirestore? get _db {
    if (_firestore != null) return _firestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  /// Appends a new entry under `users/{uid}/logins` when any of these holds:
  /// - the user has no previous entry,
  /// - the latest entry is at least [minInterval] (12 hours) old, or
  /// - the user's location has changed since the latest entry.
  ///
  /// Previous entries are never overwritten. Errors are logged rather than
  /// thrown so history logging never blocks authentication.
  Future<void> recordLogin({
    required String uid,
    required String email,
    required String action,
    Place? location,
  }) async {
    final db = _db;
    if (db == null) return;

    final userDoc = db.collection('users').doc(uid);
    final loginsRef = userDoc.collection('logins');

    try {
      final latest = await loginsRef
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (latest.docs.isNotEmpty) {
        final lastData = latest.docs.first.data();
        final lastTimestamp = lastData['timestamp'];
        if (lastTimestamp is Timestamp) {
          final elapsed = DateTime.now().difference(lastTimestamp.toDate());
          if (elapsed < minInterval) {
            final lastLocation = lastData['location'];
            if (!_hasLocationChanged(lastLocation, location)) {
              return;
            }
          }
        }
      }

      final locationMap = location == null
          ? null
          : {
              'name': location.name,
              'subtitle': location.subtitle,
              'latitude': location.latitude,
              'longitude': location.longitude,
            };

      final now = FieldValue.serverTimestamp();

      await userDoc.set({
        'email': email,
        'lastAction': action,
        'lastLoginAt': now,
        'lastLocation': locationMap,
      }, SetOptions(merge: true));

      await loginsRef.add({
        'email': email,
        'action': action,
        'timestamp': now,
        'location': locationMap,
        'locationStatus': location == null ? 'unavailable' : 'captured',
      });
    } catch (e) {
      debugPrint('Failed to record login history: $e');
    }
  }

  bool _hasLocationChanged(dynamic previous, Place? current) {
    if (current == null) return false;
    if (previous is! Map<String, dynamic>) return true;

    final prevName = (previous['name'] as String?)?.trim().toLowerCase() ?? '';
    final currName = current.name.trim().toLowerCase();
    if (prevName.isNotEmpty && currName.isNotEmpty && prevName != currName) {
      return true;
    }

    final prevLat = (previous['latitude'] as num?)?.toDouble();
    final prevLon = (previous['longitude'] as num?)?.toDouble();
    if (prevLat == null || prevLon == null) return true;

    final distance = Geolocator.distanceBetween(
      prevLat,
      prevLon,
      current.latitude,
      current.longitude,
    );
    return distance >= minDistanceMeters;
  }
}
