import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';


class InterstitialAdScreen {

  InterstitialAd? _interstitialAd;
  final String adUnitId = Platform.isAndroid
  // Use this ad unit on Android...
  //     ? 'ca-app-pub-5939292662878493/2803495332' // real
      ? 'ca-app-pub-3940256099942544/1033173712' // test
  // ... or this one on iOS.
      : 'ca-app-pub-5939292662878493/7864250329';

  InterstitialAdScreen(){
    _loadInterstitialAd();
  }

  final List<Function> _func = [];

  // TODO: Implement _loadInterstitialAd()
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              _func[0]();
              ad.dispose();
            },
            onAdFailedToShowFullScreenContent: (ad, err){
              ad.dispose();
            }
          );
        },
        onAdFailedToLoad: (err) {
          print('Failed to load an interstitial ad: ${err.message}');
        },
      ),
    );
  }

  void start([Function? function]){
    if (_interstitialAd != null) {
      _func.clear();
      function == null ? null :_func.add(function);
      _interstitialAd!.show();
      _interstitialAd = null; // prevent reusing
      _loadInterstitialAd();  // load another for next time
    } else {
      print("Ad not loaded yet!");
    }
  }

  void dispose() => _interstitialAd?.dispose();
}
