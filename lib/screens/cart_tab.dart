import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../config/library_config.dart';
import '../models/app_models.dart';

class CartTab extends StatefulWidget {
  final List<CartItem> cartItems;
  final String studentName;
  final String studentPhone;
  final void Function(String noteId, int delta) onUpdateQty;
  final Future<void> Function({
    required String studentName,
    required String studentPhone,
    required String transferPhone,
    required String? receiptPath,
  }) onSubmitOrder;

  const CartTab({
    super.key,
    required this.cartItems,
    required this.studentName,
    required this.studentPhone,
    required this.onUpdateQty,
    required this.onSubmitOrder,
  });

  @override
  State<CartTab> createState() => _CartTabState();
}

class _CartTabState extends State<CartTab> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _transferPhoneController = TextEditingController();
  final _picker = ImagePicker();
  String? _receiptPath;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.studentName;
    _phoneController.text = widget.studentPhone;
  }

  @override
  void didUpdateWidget(covariant CartTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_nameController.text.isEmpty && widget.studentName.isNotEmpty) {
      _nameController.text = widget.studentName;
    }
    if (_phoneController.text.isEmpty && widget.studentPhone.isNotEmpty) {
      _phoneController.text = widget.studentPhone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _transferPhoneController.dispose();
    super.dispose();
  }

  double get _totalAmount =>
      widget.cartItems.fold(0, (sum, item) => sum + item.subtotal);

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 75);
      if (file != null) {
        setState(() => _receiptPath = file.path);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لم نتمكن من اختيار الصورة، حاول مرة أخرى.'),
          ),
        );
      }
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final transferPhone = _transferPhoneController.text.trim();

    if (name.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك أدخل اسم الطالب ورقم الموبايل بشكل صحيح.'),
        ),
      );
      return;
    }

    if (_receiptPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('من فضلك ارفع صورة إيصال تحويل فودافون كاش أولًا.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    await widget.onSubmitOrder(
      studentName: name,
      studentPhone: phone,
      transferPhone: transferPhone.isEmpty ? phone : transferPhone,
      receiptPath: _receiptPath,
    );
    if (mounted) {
      setState(() {
        _receiptPath = null;
        _transferPhoneController.clear();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cartItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 72,
                color: LibraryConfig.warmBeige.withAlpha(180),
              ),
              const SizedBox(height: 14),
              const Text(
                'سلة الحجز فاضية حاليًا',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: LibraryConfig.pureWhite,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'اختار المذكرات اللي محتاجها من المتجر وارجع هنا لرفع إيصال فودافون كاش.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: LibraryConfig.warmBeige,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text(
          'المذكرات المختارة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: LibraryConfig.warmBeige,
          ),
        ),
        const SizedBox(height: 10),
        ...widget.cartItems.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LibraryConfig.warmBeige,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.note.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: LibraryConfig.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.note.price.toStringAsFixed(0)} ج.م × ${item.quantity} = ${item.subtotal.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          color: LibraryConfig.olivePrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => widget.onUpdateQty(item.note.id, -1),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: LibraryConfig.orangeAccent,
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: LibraryConfig.textDark,
                      ),
                    ),
                    IconButton(
                      onPressed: () => widget.onUpdateQty(item.note.id, 1),
                      icon: const Icon(Icons.add_circle_outline),
                      color: LibraryConfig.olivePrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LibraryConfig.orangeSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: LibraryConfig.orangeAccent.withAlpha(140),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: LibraryConfig.orangeAccent,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'الدفع عبر فودافون كاش',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: LibraryConfig.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'حوّل إجمالي المبلغ (${_totalAmount.toStringAsFixed(0)} ج.م) على الرقم التالي ثم ارفع صورة الإيصال:',
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: LibraryConfig.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: LibraryConfig.pureWhite,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      LibraryConfig.vodafoneCashNumber,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: LibraryConfig.oliveDark,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(
                          const ClipboardData(
                            text: LibraryConfig.vodafoneCashNumber,
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم نسخ رقم فودافون كاش بنجاح'),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: LibraryConfig.orangeAccent,
                      ),
                      label: const Text(
                        'نسخ',
                        style: TextStyle(
                          color: LibraryConfig.orangeAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'بيانات الطالب وإيصال التحويل',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: LibraryConfig.warmBeige,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'اسم الطالب ثلاثي',
            filled: true,
            fillColor: LibraryConfig.pureWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'رقم موبايل الطالب (واتساب)',
            filled: true,
            fillColor: LibraryConfig.pureWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _transferPhoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'الرقم المُحوَّل منه (اختياري)',
            filled: true,
            fillColor: LibraryConfig.pureWhite,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LibraryConfig.warmBeige,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'صورة إيصال التحويل (سكرين شوت أو صورة)',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: LibraryConfig.textDark,
                ),
              ),
              const SizedBox(height: 10),
              if (_receiptPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_receiptPath!),
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickReceipt(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('من المعرض'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LibraryConfig.oliveDark,
                        side: const BorderSide(color: LibraryConfig.olivePrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickReceipt(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('تصوير الإيصال'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LibraryConfig.oliveDark,
                        side: const BorderSide(color: LibraryConfig.olivePrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: const Icon(Icons.check_circle_rounded),
          label: Text(
            _submitting
                ? 'جاري تسجيل الحجز...'
                : 'تأكيد الحجز (${_totalAmount.toStringAsFixed(0)} ج.م)',
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
          ),
          style: FilledButton.styleFrom(
            backgroundColor: LibraryConfig.orangeAccent,
            foregroundColor: LibraryConfig.pureWhite,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }
}
