abstract final class MoYoungMessageTypes {
  static const int incomingCall = 0;
  static const int sms = 1;
  static const int missedCall = 45;
  static const int other = 128;

  static const Map<String, int> byPackage = {
    'com.whatsapp': 4,
    'com.instagram.android': 6,
    'com.twitter.android': 131,
    'com.facebook.katana': 130,
    'com.facebook.lite': 130,
    'com.facebook.orca': 12,
    'com.facebook.mlite': 12,
    'com.tencent.mm': 5,
    'jp.naver.line.android': 9,
    'com.kakao.talk': 8,
    'com.google.android.gm': 17,
    'org.telegram.messenger': 14,
    'org.telegram.messenger.web': 14,
    'Uxpp.UC': 16,
    'com.viber.voip': 15,
    'com.zing.zalo': 13,
    'com.flipkart.android': 36,
    'com.google.android.calendar': 18,
    'com.microsoft.office.outlook': 20,
    'com.eterno': 19,
    'com.phonepe.app': 23,
    'com.nis.app': 22,
    'in.swiggy.android': 26,
    'com.application.zomato': 27,
    'com.olacabs.customer': 29,
    'com.ubercab': 28,
    'com.titan.fastrack.reflex': 30,
    'com.snapchat.android': 31,
    'com.google.android.youtube': 33,
    'com.linkedin.android': 34,
    'net.one97.paytm': 25,
    'cn.amazon.mShop.android': 35,
    'com.netflix.mediaclient': 37,
    'com.google.android.apps.nbu.paisa.user': 24,
    'com.yahoo.mobile.client.android.mail': 21,
    'com.google.android.apps.dynamite': 40,
    'com.amazon.avod.thirdpartyclient': 39,
    'com.google.android.apps.youtube.music': 32,
    'in.startv.hotstar': 38,
    'com.bsbportal.music': 41,
    'com.google.android.apps.docs': 42,
    'com.dunzo.user': 43,
    'com.gaana': 44,
    'com.whatsapp.w4b': 46,
    'com.alibaba.android.rimet': 47,
    'com.ss.android.ugc.trill': 48,
    'me.lyft.android': 49,
    'com.google.android.apps.maps': 51,
    'com.Slack': 52,
    'com.microsoft.teams': 53,
    'br.com.grupotechnos.mormaiismartwatches': 54,
    'com.reddit.frontpage': 55,
    'com.discord': 56,
    'com.gojek.app': 58,
    'com.ss.android.lark': 59,
    'com.grabtaxi.passenger': 60,
    'com.tokopedia.tkpd': 62,
    'com.instagram.barcelona': 63,
    'com.smartgoods': 64,
    'com.vkontakte.android': 65,
    'ru.oneme.app': 66,
  };

  static int logicalType({
    required String packageName,
    required bool isSmsApp,
  }) {
    if (isSmsApp) {
      return sms;
    }
    final exact = byPackage[packageName];
    if (exact != null) {
      return exact;
    }
    if (packageName.startsWith('com.skype')) {
      return 7;
    }
    if (packageName.startsWith('com.shopee')) {
      return 61;
    }
    if (packageName.contains('email')) {
      return 11;
    }
    if (packageName.contains('calendar')) {
      return 57;
    }
    return other;
  }

  static int wireType({required int logical, required int firmwareCode}) {
    if (firmwareCode < 161) {
      return switch (logical) {
        130 => 2,
        131 => 3,
        _ => logical,
      };
    }
    return switch (logical) {
      4 => 8,
      5 => 2,
      8 => 10,
      130 => 4,
      131 => 5,
      _ => logical,
    };
  }

  static int resolve({
    required String packageName,
    required bool isSmsApp,
    required int firmwareCode,
    required Set<int> supported,
  }) {
    final wire = wireType(
      logical: logicalType(packageName: packageName, isSmsApp: isSmsApp),
      firmwareCode: firmwareCode,
    );
    return supported.isEmpty || supported.contains(wire) ? wire : other;
  }
}
