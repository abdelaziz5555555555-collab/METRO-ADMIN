import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/library_config.dart';
import '../models/app_models.dart';

class OrdersTab extends StatelessWidget {
  final List<StudentOrder> orders;

  const OrdersTab({super.key, required this.orders});

  Future<void> _sendOrderToLibraryWhatsApp(
    BuildContext context,
    StudentOrder order,
  ) async {
    final itemsText = order.items
        .map((e) => '- ${e.title} (الكمية: ${e.quantity})')
        .join('\n');
    final text = Uri.encodeComponent(
      'طلب جديد من تطبيق ${LibraryConfig.libraryName}\n'
      'رقم الطلب: ${order.orderCode}\n'
      'الاسم: ${order.studentName}\n'
      'الموبايل: ${order.studentPhone}\n'
      'الإجمالي: ${order.totalAmount.toStringAsFixed(0)} ج.م\n'
      'كود الاستلام (PIN): ${order.pickupPin}\n'
      'المذكرات:\n$itemsText',
    );
    final url = Uri.parse(
      'https://wa.me/${LibraryConfig.libraryWhatsAppInternational}?text=$text',
    );
    final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح واتساب على جهازك.')),
      );
    }
  }

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingReview:
        return LibraryConfig.orangeAccent;
      case OrderStatus.confirmedPreparing:
        return const Color(0xFF2563EB);
      case OrderStatus.readyForPickup:
        return LibraryConfig.olivePrimary;
      case OrderStatus.delivered:
        return const Color(0xFF475569);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 72,
                color: LibraryConfig.warmBeige.withAlpha(180),
              ),
              const SizedBox(height: 14),
              const Text(
                'لا توجد طلبات مسجلة حتى الآن',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: LibraryConfig.pureWhite,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'أول ما تحجز مذكرة وترفع إيصال الدفع، هتظهر هنا بحالتها وكود الاستلام السري.',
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

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: orders.length,
      itemBuilder: (ctx, index) {
        final order = orders[index];
        final badgeColor = _statusColor(order.status);

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: LibraryConfig.warmBeige,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(36),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'طلب رقم ${order.orderCode}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: LibraryConfig.textDark,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor.withAlpha(28),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.status.arabicLabel,
                      style: TextStyle(
                        color: badgeColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: LibraryConfig.pureWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: LibraryConfig.olivePrimary.withAlpha(70),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'كود الاستلام السري (PIN)',
                          style: TextStyle(
                            fontSize: 12,
                            color: LibraryConfig.olivePrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'امليه للكاشير عند استلام المذكرة',
                          style: TextStyle(
                            fontSize: 11,
                            color: LibraryConfig.textMuted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      order.pickupPin,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                        color: LibraryConfig.orangeAccent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ...order.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '• ${item.title} (×${item.quantity})',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: LibraryConfig.textDark,
                          ),
                        ),
                      ),
                      Text(
                        '${(item.unitPrice * item.quantity).toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: LibraryConfig.oliveDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الإجمالي: ${order.totalAmount.toStringAsFixed(0)} ج.م',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: LibraryConfig.oliveDark,
                    ),
                  ),
                  if (order.receiptImagePath != null &&
                      File(order.receiptImagePath!).existsSync())
                    const Row(
                      children: [
                        Icon(
                          Icons.verified_outlined,
                          size: 16,
                          color: LibraryConfig.olivePrimary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'تم إرفاق الإيصال',
                          style: TextStyle(
                            fontSize: 12,
                            color: LibraryConfig.olivePrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _sendOrderToLibraryWhatsApp(ctx, order),
                  icon: const Icon(Icons.send_rounded, size: 17),
                  label: const Text('إرسال تأكيد الطلب لواتساب المكتبة'),
                  style: FilledButton.styleFrom(
                    backgroundColor: LibraryConfig.orangeAccent,
                    foregroundColor: LibraryConfig.pureWhite,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
