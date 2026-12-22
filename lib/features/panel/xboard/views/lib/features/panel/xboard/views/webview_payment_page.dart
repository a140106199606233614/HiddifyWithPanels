import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class WebviewPaymentPage extends StatefulWidget {
  final String url;
  final String title;

  const WebviewPaymentPage({
    Key? key,
    required this.url,
    this.title = '安全支付',
  }) : super(key: key);

  @override
  State<WebviewPaymentPage> createState() => _WebviewPaymentPageState();
}

class _WebviewPaymentPageState extends State<WebviewPaymentPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    
    // 初始化 WebView 控制器
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      // 设置 User-Agent，防止某些支付网关拦截
      ..setUserAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36")
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _progress = progress;
            });
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          // 处理外部链接跳转（如支付宝/微信跳转）
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.parse(request.url);
            
            // 如果是支付相关的常见域名，允许在内部加载
            // 如果是其他外部链接，可以选择用系统浏览器打开
            if (uri.host.contains('alipay.com') || 
                uri.host.contains('tenpay.com') || 
                uri.host.contains('stripe.com') ||
                uri.host.contains('paypal.com')) {
              return NavigationDecision.navigate;
            }
            
            // 这里可以根据需要添加拦截逻辑，比如支付成功后自动返回
            return NavigationDecision.navigate;
          },
        ),
      )
      // 加载传入的 URL
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          // 刷新按钮
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
          // 在浏览器中打开
          IconButton(
            icon: const Icon(Icons.open_in_browser),
            onPressed: () async {
              if (await canLaunchUrl(Uri.parse(widget.url))) {
                await launchUrl(Uri.parse(widget.url), mode: LaunchMode.externalApplication);
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // WebView 主体
          WebViewWidget(controller: _controller),
          
          // 顶部加载进度条
          if (_isLoading)
            LinearProgressIndicator(
              value: _progress / 100,
              backgroundColor: Colors.grey[200],
              color: Theme.of(context).colorScheme.primary,
            ),
          
          // 加载中的全屏遮罩（可选）
          if (_isLoading && _progress < 30)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
