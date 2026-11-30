import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';

/// AdMob interstitial controller (issue #77).
///
/// Loads one interstitial ahead of time and shows it when an explanation
/// starts. Ads are best-effort: when loading/initialization fails the app
/// continues without an ad.
class AdService {
  AdService._();

  static final AdService instance = AdService._();

  InterstitialAd? _interstitial;
  Completer<void>? _loadCompleter;
  bool _initialized = false;
  bool _initializing = false;

  bool get isEnabled => AppConfig.adsEnabled;

  /// Initialize the Mobile Ads SDK once and start preloading an interstitial.
  Future<void> initialize() async {
    if (!isEnabled || _initialized || _initializing) return;
    _initializing = true;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      debugPrint('[AdMob] initialized');
      _load();
    } catch (error) {
      // Ads are optional; the explanation flow must still work.
      debugPrint('[AdMob] initialization failed: $error');
    } finally {
      _initializing = false;
    }
  }

  /// Preload when the cast-result screen becomes visible.
  ///
  /// Ads are only active after [initialize] (called from `main`) succeeds.
  /// This also keeps widget tests from touching the ads plugin.
  Future<void> preload() async {
    if (!isEnabled || !_initialized) return;
    _load();
  }

  /// Show the loaded interstitial.
  ///
  /// If a preload is still in flight, wait briefly for it so the first
  /// explanation click can show an ad. The explanation itself is already
  /// running underneath; a missing/failed ad never blocks it.
  Future<void> showInterstitial() async {
    if (!isEnabled || !_initialized) {
      debugPrint('[AdMob] show skipped: enabled=$isEnabled '
          'initialized=$_initialized');
      return;
    }
    if (_interstitial == null) {
      debugPrint('[AdMob] show waiting for preload');
      _load();
      final pending = _loadCompleter;
      if (pending != null) {
        try {
          await pending.future.timeout(const Duration(seconds: 5));
        } catch (_) {
          // No ad this time; the explanation continues.
        }
      }
    }

    final ad = _interstitial;
    if (ad == null) {
      debugPrint('[AdMob] show skipped: no loaded ad');
      return;
    }
    _interstitial = null;
    try {
      debugPrint('[AdMob] showing interstitial');
      await ad.show();
    } catch (error) {
      debugPrint('[AdMob] show failed: $error');
      ad.dispose();
      _load();
    }
  }

  void _load() {
    if (!isEnabled || _interstitial != null || _loadCompleter != null) return;
    _loadCompleter = Completer<void>();
    try {
      InterstitialAd.load(
        adUnitId: AppConfig.admobInterstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            debugPrint('[AdMob] interstitial loaded');
            _interstitial = ad;
            _completeLoad();
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                debugPrint('[AdMob] interstitial dismissed');
                ad.dispose();
                _interstitial = null;
                _load();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint('[AdMob] interstitial failed to show: $error');
                ad.dispose();
                _interstitial = null;
                _load();
              },
            );
          },
          onAdFailedToLoad: (error) {
            debugPrint('[AdMob] interstitial failed to load: ${error.code} '
                '${error.message}');
            _interstitial = null;
            _completeLoad();
          },
        ),
      );
    } catch (error) {
      debugPrint('[AdMob] load threw: $error');
      _completeLoad();
    }
  }

  void _completeLoad() {
    final completer = _loadCompleter;
    _loadCompleter = null;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void dispose() {
    _interstitial?.dispose();
    _interstitial = null;
    _completeLoad();
  }
}


