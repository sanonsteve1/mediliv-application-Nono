import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/utils/currency_format.dart';
import 'package:mediliv/features/order/domain/models/payment_status.dart';
import 'package:mediliv/features/payment/presentation/providers/payment_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Checkout YengaPay : page intégrée sur mobile, navigateur ailleurs.
class YengaPayCheckoutPage extends ConsumerStatefulWidget {
  const YengaPayCheckoutPage({super.key});

  @override
  ConsumerState<YengaPayCheckoutPage> createState() =>
      _YengaPayCheckoutPageState();
}

class _YengaPayCheckoutPageState extends ConsumerState<YengaPayCheckoutPage> {
  WebViewController? _controller;
  bool _pageLoading = true;
  bool _checking = false;
  bool _active = true;
  bool _finished = false;
  String? _message;
  bool _pending = false;

  bool get _embedded =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    final session = ref.read(paymentProvider);
    final url = session.checkoutUrl;
    if (_embedded && url != null && url.isNotEmpty) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(AppColors.white)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (_) {
              if (mounted) setState(() => _pageLoading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _pageLoading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(url));
    } else if (url != null && url.isNotEmpty) {
      _openExternal(url);
    }
    _poll();
  }

  @override
  void dispose() {
    _active = false;
    super.dispose();
  }

  Future<void> _openExternal(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _poll() async {
    final paiementId = ref.read(paymentProvider).paiementId;
    if (paiementId == null) return;
    setState(() {
      _checking = true;
      _message = null;
      _pending = false;
    });
    final status = await ref.read(yengaPayServiceProvider).pollStatus(
          paiementId,
          maxAttempts: 40,
          interval: const Duration(seconds: 3),
        );
    if (!mounted || !_active) return;
    await _apply(status);
  }

  Future<void> _checkOnce() async {
    final paiementId = ref.read(paymentProvider).paiementId;
    if (paiementId == null || _checking) return;
    setState(() {
      _checking = true;
      _message = null;
    });
    PaymentStatus? status;
    try {
      status = await ref.read(yengaPayServiceProvider).checkStatus(paiementId);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _message = 'Vérification impossible. Réessayez dans un instant.';
        _pending = true;
      });
      return;
    }
    if (!mounted) return;
    await _apply(status);
  }

  Future<void> _apply(PaymentStatus? status) async {
    if (!_active || _finished || !mounted) return;
    if (status == PaymentStatus.paye) {
      final order =
          await ref.read(paymentProvider.notifier).finalizeGatewayPayment();
      if (!mounted) return;
      if (order != null) {
        _finished = true;
        Navigator.of(context).pop(true);
        return;
      }
      setState(() {
        _checking = false;
        _message = ref.read(paymentProvider).message;
        _pending = false;
      });
      return;
    }
    if (status == PaymentStatus.echec) {
      ref.read(paymentProvider.notifier).markGatewayFailed();
      if (!mounted) return;
      setState(() {
        _checking = false;
        _message = 'Le paiement a été refusé. Vous pouvez réessayer.';
        _pending = false;
      });
      return;
    }
    setState(() {
      _checking = false;
      _pending = true;
      _message = status == null
          ? 'La confirmation prend plus de temps que prévu. Si vous avez déjà payé, vérifiez le statut.'
          : 'Paiement en cours de confirmation.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final payment = ref.watch(paymentProvider);
    final amount = payment.checkoutAmount;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Paiement YengaPay',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Montant ${amount == null ? '' : formatFcfa(amount)}'.trim(),
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (_embedded && _pageLoading)
            const LinearProgressIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.primaryLight,
              minHeight: 3,
            ),
          Expanded(child: _body(payment.checkoutUrl)),
          _footer(payment.checkoutUrl),
        ],
      ),
    );
  }

  Widget _body(String? url) {
    if (_embedded && _controller != null) {
      return WebViewWidget(controller: _controller!);
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.open_in_browser, size: 56, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'La page YengaPay s’ouvre dans le navigateur. Revenez ici après le paiement pour confirmer la commande.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(height: 1.45),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: url == null ? null : () => _openExternal(url),
            icon: const Icon(Icons.payment),
            label: const Text('Rouvrir la page de paiement'),
          ),
        ],
      ),
    );
  }

  Widget _footer(String? url) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _message!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: _pending ? AppColors.secondary : AppColors.alert,
                ),
              ),
            ),
          if (_checking)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Vérification du paiement…',
                    style: GoogleFonts.poppins(fontSize: 13),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _checking ? null : _checkOnce,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Vérifier le statut'),
                ),
              ),
              if (_embedded) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: url == null
                      ? null
                      : () => _controller?.loadRequest(Uri.parse(url)),
                  icon: const Icon(Icons.replay),
                  color: AppColors.primary,
                  tooltip: 'Recharger',
                ),
              ],
            ],
          ),
          if (_embedded && url != null)
            TextButton(
              onPressed: () => _openExternal(url),
              child: const Text('Ouvrir dans le navigateur'),
            ),
        ],
      ),
    );
  }
}
