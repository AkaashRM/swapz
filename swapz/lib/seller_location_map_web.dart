import 'dart:html' as html;
import 'dart:ui_web' as ui;

import 'package:flutter/material.dart';

import 'seller_map_uri.dart';

class SellerLocationMap extends StatefulWidget {
  const SellerLocationMap({super.key, required this.location});

  final String location;

  @override
  State<SellerLocationMap> createState() => _SellerLocationMapState();
}

class _SellerLocationMapState extends State<SellerLocationMap> {
  static int _nextViewId = 0;
  late final String _viewType;
  bool _registered = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'seller-location-map-${_nextViewId++}';
  }

  @override
  Widget build(BuildContext context) {
    if (!_registered) {
      ui.platformViewRegistry.registerViewFactory(_viewType, (viewId) {
        return html.IFrameElement()
          ..src = sellerMapUri(widget.location).toString()
          ..title = 'Seller location map'
          ..allowFullscreen = true
          ..style.border = '0'
          ..style.borderRadius = '18px'
          ..style.width = '100%'
          ..style.height = '100%';
      });
      _registered = true;
    }

    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: HtmlElementView(viewType: _viewType),
      ),
    );
  }
}
