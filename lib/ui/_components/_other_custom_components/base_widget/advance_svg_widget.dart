import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;

import '../../../../../core/utilities/functions/logger_func.dart';
import '../../../../ui/_components/media/media_widgets.dart';

final Map<String, String> _svgNetworkCache = {};

class SafeSvgNetworkWidget extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ColorFilter? colorFilter;
  final Widget? onError;

  const SafeSvgNetworkWidget({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.colorFilter,
    this.onError,
  });

  @override
  State<SafeSvgNetworkWidget> createState() => _SafeSvgNetworkWidgetState();
}

class _SafeSvgNetworkWidgetState extends State<SafeSvgNetworkWidget> {
  late Future<String?> _svgFuture;

  @override
  void initState() {
    super.initState();
    _svgFuture = _fetchSvg(widget.url);
  }

  @override
  void didUpdateWidget(covariant SafeSvgNetworkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _svgFuture = _fetchSvg(widget.url);
    }
  }

  static Future<String?> _fetchSvg(String url) async {
    if (url.trim().isEmpty || !url.contains('http')) return null;
    if (_svgNetworkCache.containsKey(url)) {
      return _svgNetworkCache[url];
    }
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 && response.body.isNotEmpty && response.body.contains('<svg')) {
        _svgNetworkCache[url] = response.body;
        return response.body;
      }
    } catch (e) {
      clog('Terjadi masalah ketika fetching network SVG ($url): $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final fallback = widget.onError ??
      Container(
        height: widget.height ?? 100,
        width: widget.width ?? double.infinity,
        color: Colors.transparent,
        child: Center(child: loadDefaultAppLogoSVG(sizeLogo: widget.height ?? 40)),
      );

    return FutureBuilder<String?>(
      future: _svgFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            width: widget.width ?? 20,
            height: widget.height ?? 20,
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return SvgPicture.string(
            snapshot.data!,
            width: widget.width ?? 20,
            height: widget.height ?? 20,
            fit: widget.fit,
            colorFilter: widget.colorFilter,
            errorBuilder: (context, e, s) {
              clog('Terjadi masalah ketika parsing SvgPicture.string: $e\n$s');
              return fallback;
            },
          );
        }
        return fallback;
      },
    );
  }
}