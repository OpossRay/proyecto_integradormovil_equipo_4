import 'package:url_launcher/url_launcher.dart';

class MapService {
  Future<bool> openMap(double latitude, double longitude) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });

    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
