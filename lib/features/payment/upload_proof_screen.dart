import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../shared/models/rental_order.dart';
import '../../shared/providers/app_providers.dart';
import '../../shared/widgets/app_buttons.dart';
import '../../shared/widgets/app_shell.dart';
import '../../shared/widgets/app_status_badge.dart';
import '../../shared/widgets/qris_widget.dart';
import '../../shared/widgets/section_card.dart';

/// Halaman Upload Bukti Pembayaran adaptif:
/// - Mobile: `upload_bukti_pembayaran`
/// - Desktop: `pembayaran_upload_bukti_desktop` (lengkap dengan pemilihan QRIS/BRI + upload + ringkasan)
class UploadProofScreen extends ConsumerStatefulWidget {
  const UploadProofScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<UploadProofScreen> createState() => _UploadProofScreenState();
}

class _UploadProofScreenState extends ConsumerState<UploadProofScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _pickedBytes;
  String? _fileName;
  String? _fileSizeLabel;
  bool _useSampleAsset = false;
  bool _isUploading = false;
  String? _errorText;
  int _countdownSeconds = 14 * 60 + 52;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_countdownSeconds > 0) {
        setState(() => _countdownSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        setState(() {
          _errorText =
              'Ukuran file terlalu besar. Maksimal ukuran foto adalah 5 MB.';
        });
        return;
      }
      final mb = (bytes.lengthInBytes / (1024 * 1024)).toStringAsFixed(1);
      setState(() {
        _pickedBytes = bytes;
        _fileName = file.name;
        _fileSizeLabel = '$mb MB';
        _useSampleAsset = false;
        _errorText = null;
      });
    } catch (_) {
      setState(() {
        _errorText =
            'Tidak dapat membuka kamera/galeri di perangkat ini. Gunakan foto contoh di bawah untuk simulasi.';
      });
    }
  }

  void _useDemoProof() {
    setState(() {
      _pickedBytes = null;
      _useSampleAsset = true;
      _fileName = 'bukti-transfer-${widget.orderId.toLowerCase()}.jpg';
      _fileSizeLabel = '1,4 MB';
      _errorText = null;
    });
  }

  void _clearFile() {
    setState(() {
      _pickedBytes = null;
      _useSampleAsset = false;
      _fileName = null;
      _fileSizeLabel = null;
      _errorText = null;
    });
  }

  Future<void> _submitProof(RentalOrder order) async {
    if (_pickedBytes == null && !_useSampleAsset) {
      setState(() {
        _errorText = 'Pilih foto bukti pembayaran terlebih dahulu.';
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _errorText = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    ref.read(appStateProvider.notifier).uploadPaymentProof(
          orderId: order.id,
          proofBase64:
              _pickedBytes != null ? base64Encode(_pickedBytes!) : null,
          proofAsset: AppAssets.buktiTransferSample,
          fileName: _fileName ?? 'bukti-transfer.jpg',
        );

    setState(() => _isUploading = false);
    context.go('/pembayaran/menunggu/${order.id}');
  }

  void _copy(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke papan klip.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final order = state.findOrder(widget.orderId) ??
        (state.orders.isNotEmpty ? state.orders.first : null);
    final isDesktop = AppResponsive.isDesktop(context);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Upload Bukti')),
        body: const Center(child: Text('Pesanan tidak ditemukan.')),
      );
    }

    return CustomerShellScaffold(
      currentIndex: -1,
      showBottomNavOnMobile: false,
      mobileAppBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Upload Bukti', style: AppTextStyles.titleMd()),
            Text(order.id, style: AppTextStyles.bodySm()),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal:
              isDesktop ? AppSpacing.desktopPageMargin : AppSpacing.pageMargin,
          vertical: AppSpacing.lg,
        ),
        child: isDesktop
            ? _buildDesktopLayout(order)
            : _buildMobileLayout(order),
      ),
    );
  }

  Widget _buildDesktopLayout(RentalOrder order) {
    final isQris = order.paymentMethod == PaymentMethod.qris;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pembayaran & Upload Bukti',
                  style: AppTextStyles.headlineMd(),
                ),
                Text(
                  'Pesanan ${order.id} • Selesaikan sebelum ${AppFormatters.countdown(_countdownSeconds)}',
                  style: AppTextStyles.bodySm(),
                ),
              ],
            ),
            AppStatusBadge(
              label: 'Batas waktu: ${AppFormatters.countdown(_countdownSeconds)}',
              tone: BadgeTone.warning,
              icon: Icons.schedule,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Column(
                children: [
                  // 1. Pilih metode
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Pilih Metode Pembayaran',
                          style: AppTextStyles.titleSm(),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _MethodToggleTile(
                                title: 'QRIS',
                                subtitle: 'GoPay, OVO, Dana, m-Banking',
                                icon: Icons.qr_code_2,
                                selected: isQris,
                                onTap: () => ref
                                    .read(appStateProvider.notifier)
                                    .updateOrderPaymentMethod(
                                      order.id,
                                      PaymentMethod.qris,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _MethodToggleTile(
                                title: 'Transfer Bank BRI',
                                subtitle: AppConstants.bankAccountNumber,
                                icon: Icons.account_balance_outlined,
                                selected: !isQris,
                                onTap: () => ref
                                    .read(appStateProvider.notifier)
                                    .updateOrderPaymentMethod(
                                      order.id,
                                      PaymentMethod.briTransfer,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Instruksi QRIS atau BRI
                  SectionCard(
                    child: isQris
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '2. Scan atau Simpan QRIS Toko',
                                    style: AppTextStyles.titleSm(),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _copy(
                                      order.totalAmount.toString(),
                                      'Nominal',
                                    ),
                                    icon: const Icon(Icons.content_copy,
                                        size: 15),
                                    label: Text(
                                      'Salin ${AppFormatters.rupiah(order.totalAmount)}',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  QrisVisualWidget(
                                    seed: '${order.id}-${order.totalAmount}',
                                    size: 168,
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppConstants.qrisMerchantName,
                                          style: AppTextStyles.titleMd(),
                                        ),
                                        Text(
                                          AppConstants.qrisNmid,
                                          style: AppTextStyles.bodySm(),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          '1. Buka aplikasi e-wallet atau m-banking.\n2. Scan gambar QRIS dan pastikan penerima Cibo Outdoor.\n3. Masukkan nominal tepat ${AppFormatters.rupiah(order.totalAmount)}.\n4. Unggah tangkapan layar bukti transaksi di bawah.',
                                          style: AppTextStyles.bodySm(
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '2. Transfer ke Rekening Bank BRI',
                                style: AppTextStyles.titleSm(),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Nomor Rekening BRI (${AppConstants.bankAccountHolder})',
                                          style: AppTextStyles.bodySm(),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppConstants.bankAccountNumber,
                                          style: AppTextStyles.priceLg(),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _copy(
                                      AppConstants.bankAccountNumber,
                                      'Nomor rekening',
                                    ),
                                    icon: const Icon(Icons.content_copy,
                                        size: 15),
                                    label: const Text('Salin'),
                                  ),
                                ],
                              ),
                              const Divider(height: 22),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Transfer',
                                          style: AppTextStyles.bodySm(),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppFormatters.rupiah(
                                            order.totalAmount,
                                          ),
                                          style: AppTextStyles.priceLg(
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _copy(
                                      order.totalAmount.toString(),
                                      'Nominal transfer',
                                    ),
                                    icon: const Icon(Icons.content_copy,
                                        size: 15),
                                    label: const Text('Salin'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Upload Bukti
                  _buildUploadCard(order, stepPrefix: '3. '),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.lg),

            // Kanan: Ringkasan Pesanan
            Expanded(
              flex: 4,
              child: SectionCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan Pesanan', style: AppTextStyles.titleMd()),
                    const SizedBox(height: 4),
                    Text(order.id, style: AppTextStyles.bodySm()),
                    const Divider(height: 22),
                    Text(
                      'Ambil di Toko ${AppConstants.appName}',
                      style: AppTextStyles.titleSm(),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppConstants.storeAddress,
                      style: AppTextStyles.bodySm(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppFormatters.dateRange(order.startDate, order.endDate)} (${order.rentalDays} hari)',
                      style: AppTextStyles.labelMd(color: AppColors.primary),
                    ),
                    const Divider(height: 22),
                    for (final item in order.items) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}× ${item.productName}',
                                style: AppTextStyles.bodyMd(),
                              ),
                            ),
                            Text(
                              AppFormatters.rupiah(item.subtotal),
                              style: AppTextStyles.priceSm(),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Deposit jaminan', style: AppTextStyles.bodySm()),
                        Text(
                          AppFormatters.rupiah(order.deposit),
                          style: AppTextStyles.priceSm(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total', style: AppTextStyles.titleSm()),
                        Text(
                          AppFormatters.rupiah(order.totalAmount),
                          style: AppTextStyles.priceLg(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Text(
                        AppConstants.storePickupRule,
                        style: AppTextStyles.bodySm(color: AppColors.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileLayout(RentalOrder order) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionCard(
              color: AppColors.surfaceContainerLow,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.paymentMethod.label,
                          style: AppTextStyles.bodySm(),
                        ),
                        Text(
                          AppFormatters.rupiah(order.totalAmount),
                          style: AppTextStyles.priceLg(),
                        ),
                      ],
                    ),
                  ),
                  const AppStatusBadge(
                    label: 'Wajib Bukti',
                    tone: BadgeTone.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildUploadCard(order),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard(RentalOrder order, {String stepPrefix = ''}) {
    final hasFile = _pickedBytes != null || _useSampleAsset;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${stepPrefix}Upload Bukti Pembayaran',
                style: AppTextStyles.titleSm(),
              ),
              Text(
                'JPG / PNG • Maks. 5 MB',
                style: AppTextStyles.bodySm(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppSecondaryButton(
                  label: 'Kamera',
                  icon: Icons.photo_camera_outlined,
                  compact: true,
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppSecondaryButton(
                  label: 'Galeri / File',
                  icon: Icons.photo_library_outlined,
                  compact: true,
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _useDemoProof,
              icon: const Icon(Icons.image_outlined, size: 17),
              label: Text(
                'Gunakan Foto Bukti Contoh (Demo)',
                style: AppTextStyles.labelMd(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (!hasFile)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    size: 36,
                    color: AppColors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada foto dipilih',
                    style: AppTextStyles.titleSm(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pastikan nominal ${AppFormatters.rupiah(order.totalAmount)} dan tanggal transaksi terlihat jelas.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySm(),
                  ),
                ],
              ),
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: Container(
                height: 220,
                width: double.infinity,
                color: AppColors.surfaceContainerLow,
                child: _pickedBytes != null
                    ? Image.memory(_pickedBytes!, fit: BoxFit.cover)
                    : Image.asset(
                        AppAssets.buktiTransferSample,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.success,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fileName ?? 'bukti-transfer.jpg',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd(),
                      ),
                      Text(
                        '${_fileSizeLabel ?? '1,4 MB'} • Siap dikirim',
                        style: AppTextStyles.bodySm(color: AppColors.success),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  child: const Text('Ganti'),
                ),
                TextButton(
                  onPressed: _clearFile,
                  child: Text(
                    'Hapus',
                    style: AppTextStyles.labelMd(color: AppColors.error),
                  ),
                ),
              ],
            ),
          ],
          if (_errorText != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.errorSurface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 18,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorText!,
                      style: AppTextStyles.bodySm(color: AppColors.error),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          AppPrimaryButton(
            label: _isUploading ? 'Mengunggah bukti...' : 'Kirim Bukti',
            isLoading: _isUploading,
            onPressed: hasFile ? () => _submitProof(order) : null,
          ),
        ],
      ),
    );
  }
}

class _MethodToggleTile extends StatelessWidget {
  const _MethodToggleTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      borderColor: selected ? AppColors.primary : AppColors.outlineVariant,
      color: selected
          ? AppColors.primaryContainer.withValues(alpha: 0.25)
          : AppColors.surfaceContainerLowest,
      child: Row(
        children: [
          Icon(
            icon,
            color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleSm(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySm(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: selected ? AppColors.primary : AppColors.outline,
          ),
        ],
      ),
    );
  }
}
