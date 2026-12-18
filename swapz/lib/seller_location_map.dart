import 'package:flutter/widgets.dart';

import 'seller_location_map_native.dart'
    if (dart.library.html) 'seller_location_map_web.dart'
    as platform;

class SellerLocationMap extends StatelessWidget {
  const SellerLocationMap({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return platform.SellerLocationMap(location: location);
  }
}
