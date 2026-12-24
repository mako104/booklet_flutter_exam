import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/app_localizations.dart';

/// Бесплатное чтение книги из открытого доступа (Internet Archive) прямо в приложении.
class OnlineReaderScreen extends StatefulWidget {
  const OnlineReaderScreen({super.key, required this.onlineId, required this.title});

  final String onlineId;
  final String title;

  @override
  State<OnlineReaderScreen> createState() => _OnlineReaderScreenState();
}

class _OnlineReaderScreenState extends State<OnlineReaderScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;
  String _errorInfo = '';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) {
          if (mounted) setState(() => _loading = false);
        },
        onWebResourceError: (e) {
          if (mounted && (e.isForMainFrame ?? true)) {
            setState(() {
              _failed = true;
              _errorInfo = '${e.errorCode}: ${e.description}';
            });
          }
        },
      ))
      ..loadRequest(Uri.parse('https://archive.org/embed/${widget.onlineId}'));
  }

  void _reload() {
    setState(() {
      _failed = false;
      _errorInfo = '';
      _loading = true;
    });
    _controller.loadRequest(Uri.parse('https://archive.org/embed/${widget.onlineId}'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 56),
                    const SizedBox(height: 12),
                    Text(context.tr('err_network'), textAlign: TextAlign.center),
                    if (_errorInfo.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_errorInfo,
                            textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _reload, child: Text(context.tr('retry'))),
                  ],
                ),
              ),
            )
          : Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_loading) const Center(child: CircularProgressIndicator()),
              ],
            ),
    );
  }
}
