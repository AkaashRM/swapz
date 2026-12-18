import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'seller_map_uri.dart';

class SellerLocationMap extends StatefulWidget {
  const SellerLocationMap({super.key, required this.location});

  final String location;

  @override
  State<SellerLocationMap> createState() => _SellerLocationMapState();
}

class _SellerLocationMapState extends State<SellerLocationMap> {
  late final WebViewController _controller;
  late final Future<void> _loadMap;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _loadMap = _initializeMap();
  }

  Future<void> _initializeMap() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.setBackgroundColor(Colors.white);
    await _controller.loadRequest(sellerMapUri(widget.location));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: FutureBuilder<void>(
          future: _loadMap,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _MapMessage(
                icon: Icons.map_outlined,
                text: 'Map could not be loaded.',
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const _MapMessage(
                icon: Icons.map_outlined,
                text: 'Loading seller location...',
                loading: true,
              );
            }
            return WebViewWidget(controller: _controller);
          },
        ),
      ),
    );
  }
}

class _MapMessage extends StatelessWidget {
  const _MapMessage({
    required this.icon,
    required this.text,
    this.loading = false,
  });

  final IconData icon;
  final String text;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF4F1F8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(icon, color: const Color(0xFF6B6B7B), size: 24),
            const SizedBox(height: 8),
            Text(text, style: const TextStyle(color: Color(0xFF6B6B7B))),
          ],
        ),
      ),
    );
  }
}
