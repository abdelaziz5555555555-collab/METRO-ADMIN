class Teacher {
  final String id;
  final String name;
  final String subject;
  final String grade;
  final String schedule;
  final String center;
  final String whatsappNumber;

  const Teacher({
    required this.id,
    required this.name,
    required this.subject,
    required this.grade,
    required this.schedule,
    required this.center,
    required this.whatsappNumber,
  });
}

class StudyNote {
  final String id;
  final String title;
  final String subject;
  final String grade;
  final String teacherName;
  final double price;
  final int stockCount;
  final String description;
  final String pagesInfo;

  const StudyNote({
    required this.id,
    required this.title,
    required this.subject,
    required this.grade,
    required this.teacherName,
    required this.price,
    required this.stockCount,
    required this.description,
    required this.pagesInfo,
  });
}

class CartItem {
  final StudyNote note;
  int quantity;

  CartItem({
    required this.note,
    this.quantity = 1,
  });

  double get subtotal => note.price * quantity;
}

class OrderItemSummary {
  final String title;
  final String teacherName;
  final int quantity;
  final double unitPrice;

  const OrderItemSummary({
    required this.title,
    required this.teacherName,
    required this.quantity,
    required this.unitPrice,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'teacherName': teacherName,
        'quantity': quantity,
        'unitPrice': unitPrice,
      };

  factory OrderItemSummary.fromJson(Map<String, dynamic> json) {
    return OrderItemSummary(
      title: json['title'] as String? ?? '',
      teacherName: json['teacherName'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
    );
  }
}

enum OrderStatus {
  pendingReview,
  confirmedPreparing,
  readyForPickup,
  delivered,
}

extension OrderStatusLabel on OrderStatus {
  String get arabicLabel {
    switch (this) {
      case OrderStatus.pendingReview:
        return 'قيد مراجعة الإيصال';
      case OrderStatus.confirmedPreparing:
        return 'تم التأكيد وجاري التجهيز';
      case OrderStatus.readyForPickup:
        return 'جاهز للاستلام من المكتبة';
      case OrderStatus.delivered:
        return 'تم الاستلام';
    }
  }
}

class StudentOrder {
  final String orderCode;
  final String pickupPin;
  final String studentName;
  final String studentPhone;
  final double totalAmount;
  final String? receiptImagePath;
  final String transferPhone;
  final DateTime createdAt;
  final OrderStatus status;
  final List<OrderItemSummary> items;

  const StudentOrder({
    required this.orderCode,
    required this.pickupPin,
    required this.studentName,
    required this.studentPhone,
    required this.totalAmount,
    required this.receiptImagePath,
    required this.transferPhone,
    required this.createdAt,
    required this.status,
    required this.items,
  });

  Map<String, dynamic> toJson() => {
        'orderCode': orderCode,
        'pickupPin': pickupPin,
        'studentName': studentName,
        'studentPhone': studentPhone,
        'totalAmount': totalAmount,
        'receiptImagePath': receiptImagePath,
        'transferPhone': transferPhone,
        'createdAt': createdAt.toIso8601String(),
        'statusIndex': status.index,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory StudentOrder.fromJson(Map<String, dynamic> json) {
    final idx = (json['statusIndex'] as int? ?? 0)
        .clamp(0, OrderStatus.values.length - 1);
    final rawItems = (json['items'] as List<dynamic>? ?? []);
    return StudentOrder(
      orderCode: json['orderCode'] as String? ?? '',
      pickupPin: json['pickupPin'] as String? ?? '0000',
      studentName: json['studentName'] as String? ?? '',
      studentPhone: json['studentPhone'] as String? ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      receiptImagePath: json['receiptImagePath'] as String?,
      transferPhone: json['transferPhone'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      status: OrderStatus.values[idx],
      items: rawItems
          .map((e) => OrderItemSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
  });
}
