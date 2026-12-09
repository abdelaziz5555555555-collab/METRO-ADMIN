import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/library_config.dart';
import 'models/app_models.dart';
import 'services/supabase_api.dart';

/// كلمة مرور دخول الإدارة الافتراضية
const String kAdminPassword = r'metro2026';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MetroAdminApp());
}

class MetroAdminApp extends StatelessWidget {
  const MetroAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة مكتبة مترو',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: LibraryConfig.olivePrimary,
          primary: LibraryConfig.olivePrimary,
          secondary: LibraryConfig.orangeAccent,
          surface: LibraryConfig.warmBeige,
        ),
        scaffoldBackgroundColor: LibraryConfig.olivePrimary,
        appBarTheme: const AppBarTheme(
          backgroundColor: LibraryConfig.oliveDark,
          foregroundColor: LibraryConfig.pureWhite,
          elevation: 0,
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AdminGate(),
    );
  }
}

class AdminGate extends StatefulWidget {
  const AdminGate({super.key});

  @override
  State<AdminGate> createState() => _AdminGateState();
}

class _AdminGateState extends State<AdminGate> {
  final _passCtrl = TextEditingController();
  bool _loggedIn = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final prefs = await SharedPreferences.getInstance();
    final ok = prefs.getBool('metro_admin_logged_in') ?? false;
    if (mounted) {
      setState(() {
        _loggedIn = ok;
        _checking = false;
      });
    }
  }

  Future<void> _login() async {
    if (_passCtrl.text.trim() == kAdminPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('metro_admin_logged_in', true);
      if (mounted) setState(() => _loggedIn = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('كلمة سر الإدارة غير صحيحة'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('metro_admin_logged_in');
    if (mounted) setState(() => _loggedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: LibraryConfig.orangeAccent),
        ),
      );
    }
    if (_loggedIn) {
      return AdminDashboard(onLogout: _logout);
    }

    return Scaffold(
      backgroundColor: LibraryConfig.olivePrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/metro_logo.png',
                    width: 96,
                    height: 96,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'لوحة إدارة مكتبة مترو',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: LibraryConfig.warmBeige,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: 'كلمة سر الإدارة',
                          prefixIcon: const Icon(Icons.admin_panel_settings),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => _login(),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _login,
                        style: FilledButton.styleFrom(
                          backgroundColor: LibraryConfig.orangeAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text(
                          'دخول لوحة التحكم',
                          style: TextStyle(
                            fontSize: 16,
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
        ),
      ),
    );
  }
}

class AdminDashboard extends StatefulWidget {
  final VoidCallback onLogout;
  const AdminDashboard({super.key, required this.onLogout});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tab = 0;
  bool _loading = true;
  List<OrderRecord> _orders = [];
  List<NoteRecord> _notes = [];
  List<TeacherRecord> _teachers = [];
  List<StudentRecord> _students = [];
  AppSettings _settings = const AppSettings();
  String _pinSearch = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final res = await Future.wait([
        SupabaseApi.select('orders', query: {'order': 'created_at.desc'}),
        SupabaseApi.select('notes', query: {'order': 'created_at.desc'}),
        SupabaseApi.select('teachers', query: {'order': 'created_at.desc'}),
        SupabaseApi.select('students', query: {'order': 'created_at.desc'}),
        SupabaseApi.select('app_settings', query: {'id': 'eq.1'}),
      ]);
      if (!mounted) return;
      setState(() {
        _orders = res[0].map(OrderRecord.fromJson).toList();
        _notes = res[1].map(NoteRecord.fromJson).toList();
        _teachers = res[2].map(TeacherRecord.fromJson).toList();
        _students = res[3].map(StudentRecord.fromJson).toList();
        if (res[4].isNotEmpty) {
          _settings = AppSettings.fromJson(res[4].first);
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في تحميل البيانات: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ==================== 1. ORDERS TAB ====================
  void _showReceiptDialog(String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              url,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Padding(
                padding: EdgeInsets.all(24),
                child: Text('تعذر عرض صورة الإيصال'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );
  }

  void _showApproveOrderDialog(OrderRecord order) {
    final scheduleCtrl = TextEditingController(text: order.pickupSchedule);
    final noteCtrl = TextEditingController(text: order.adminNote);
    String selectedStatus = 'confirmed';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: LibraryConfig.warmBeige,
            title: Text('قبول وتحديد موعد — ${order.orderCode}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'حالة الطلب',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'confirmed',
                        child: Text('تم قبول الطلب وجاري التجهيز'),
                      ),
                      DropdownMenuItem(
                        value: 'ready',
                        child: Text('جاهز للاستلام فورًا'),
                      ),
                      DropdownMenuItem(
                        value: 'delivered',
                        child: Text('تم الاستلام'),
                      ),
                      DropdownMenuItem(
                        value: 'rejected',
                        child: Text('رفض الطلب'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setDlg(() => selectedStatus = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: scheduleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'موعد الاستلام (مثال: غدًا الساعة 4 عصرًا)',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة للطالب (اختياري)',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LibraryConfig.orangeAccent,
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  await SupabaseApi.update(
                    'orders',
                    {
                      'status': selectedStatus,
                      'pickup_schedule': scheduleCtrl.text.trim(),
                      'admin_note': noteCtrl.text.trim(),
                    },
                    matchQuery: {'id': 'eq.${order.id}'},
                  );
                  await _loadAll();
                },
                child: const Text('حفظ وإرسال للطالب'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersTab() {
    final filtered = _orders.where((o) {
      final q = _pinSearch.trim();
      if (q.isEmpty) return true;
      return o.pickupPin.contains(q) ||
          o.studentPhone.contains(q) ||
          o.studentName.contains(q) ||
          o.orderCode.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'ابحث بكود الاستلام PIN أو رقم الطالب...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => _pinSearch = v),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadAll,
            child: filtered.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 100),
                      Center(
                        child: Text(
                          'لا توجد طلبات حتى الآن.',
                          style: TextStyle(color: LibraryConfig.warmBeige),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final o = filtered[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: LibraryConfig.warmBeige,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${o.orderCode} • PIN: ${o.pickupPin}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15.5,
                                    color: LibraryConfig.oliveDark,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    o.arabicStatus,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                  backgroundColor: o.status == 'rejected'
                                      ? Colors.red.shade700
                                      : o.status == 'delivered'
                                          ? Colors.grey.shade700
                                          : LibraryConfig.orangeAccent,
                                ),
                              ],
                            ),
                            Text('الطالب: ${o.studentName} (${o.studentPhone})'),
                            Text(
                              'الإجمالي: ${o.totalAmount.toStringAsFixed(0)} ج.م',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: LibraryConfig.olivePrimary,
                              ),
                            ),
                            if (o.pickupSchedule.isNotEmpty)
                              Text(
                                'موعد الاستلام: ${o.pickupSchedule}',
                                style: const TextStyle(
                                  color: LibraryConfig.orangeAccent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            const SizedBox(height: 6),
                            ...o.items.map(
                              (it) => Text(
                                '• ${it['title']} (×${it['quantity']})',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                if (o.receiptUrl.isNotEmpty)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _showReceiptDialog(o.receiptUrl),
                                      icon: const Icon(Icons.image_outlined,
                                          size: 18),
                                      label: const Text('الإيصال'),
                                    ),
                                  ),
                                if (o.receiptUrl.isNotEmpty)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => _showApproveOrderDialog(o),
                                    icon: const Icon(Icons.edit_calendar,
                                        size: 18),
                                    label: const Text('قبول / موعد'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor:
                                          LibraryConfig.orangeAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // ==================== 2. NOTES TAB ====================
  void _showNoteEditor({NoteRecord? existing}) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final teacherCtrl =
        TextEditingController(text: existing?.teacherName ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(0) : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.stockCount}' : '20',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String subject = existing?.subject ??
        (_settings.subjects.isNotEmpty ? _settings.subjects.first : 'الفيزياء');
    String grade = existing?.grade ??
        (_settings.grades.isNotEmpty
            ? _settings.grades.first
            : 'الصف الثالث الثانوي');
    String currentImageUrl = existing?.imageUrl ?? '';
    String? pickedLocalPath;
    bool saving = false;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: LibraryConfig.warmBeige,
            title: Text(existing == null ? 'إضافة مذكرة جديدة' : 'تعديل مذكرة'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (pickedLocalPath != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(pickedLocalPath!),
                        height: 110,
                        fit: BoxFit.cover,
                      ),
                    )
                  else if (currentImageUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        currentImageUrl,
                        height: 110,
                        fit: BoxFit.cover,
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () async {
                      final f = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 75,
                      );
                      if (f != null) setDlg(() => pickedLocalPath = f.path);
                    },
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('اختيار / تغيير صورة المذكرة'),
                  ),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المذكرة',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _settings.subjects.contains(subject) ? subject : null,
                    decoration: const InputDecoration(
                      labelText: 'المادة',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _settings.subjects
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => subject = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _settings.grades.contains(grade) ? grade : null,
                    decoration: const InputDecoration(
                      labelText: 'المرحلة',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _settings.grades
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => grade = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: teacherCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المدرس',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'السعر (ج.م)',
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'المخزون',
                            filled: true,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'وصف مختصر',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LibraryConfig.orangeAccent,
                ),
                onPressed: saving
                    ? null
                    : () async {
                        setDlg(() => saving = true);
                        String imgUrl = currentImageUrl;
                        if (pickedLocalPath != null) {
                          imgUrl = await SupabaseApi.uploadImage(
                            bucket: 'note-images',
                            file: File(pickedLocalPath!),
                            fileName:
                                'note_${DateTime.now().millisecondsSinceEpoch}.jpg',
                          );
                        }
                        final payload = {
                          'title': titleCtrl.text.trim(),
                          'subject': subject,
                          'grade': grade,
                          'teacher_name': teacherCtrl.text.trim(),
                          'price': double.tryParse(priceCtrl.text.trim()) ?? 0,
                          'stock_count':
                              int.tryParse(stockCtrl.text.trim()) ?? 10,
                          'description': descCtrl.text.trim(),
                          'image_url': imgUrl,
                          'is_available': true,
                        };
                        if (existing == null) {
                          await SupabaseApi.insert('notes', payload);
                        } else {
                          await SupabaseApi.update(
                            'notes',
                            payload,
                            matchQuery: {'id': 'eq.${existing.id}'},
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _loadAll();
                      },
                child: Text(saving ? 'جاري الحفظ...' : 'حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotesTab() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNoteEditor(),
        backgroundColor: LibraryConfig.orangeAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة مذكرة'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: _notes.length,
          itemBuilder: (_, i) {
            final n = _notes[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LibraryConfig.warmBeige,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: n.imageUrl.isNotEmpty
                        ? Image.network(
                            n.imageUrl,
                            width: 56,
                            height: 66,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 56,
                            height: 66,
                            color: LibraryConfig.olivePrimary,
                            child: const Icon(
                              Icons.menu_book,
                              color: LibraryConfig.warmBeige,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${n.price.toStringAsFixed(0)} ج.م • مخزون: ${n.stockCount}',
                          style: const TextStyle(
                            color: LibraryConfig.olivePrimary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: LibraryConfig.oliveDark),
                    onPressed: () => _showNoteEditor(existing: n),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      await SupabaseApi.delete(
                        'notes',
                        matchQuery: {'id': 'eq.${n.id}'},
                      );
                      await _loadAll();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==================== 3. TEACHERS TAB ====================
  void _showTeacherEditor({TeacherRecord? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final scheduleCtrl = TextEditingController(text: existing?.schedule ?? '');
    final centerCtrl = TextEditingController(text: existing?.center ?? '');
    final waCtrl = TextEditingController(
      text: existing?.whatsappNumber ?? _settings.whatsappNumber,
    );
    String subject = existing?.subject ??
        (_settings.subjects.isNotEmpty ? _settings.subjects.first : 'الفيزياء');
    String grade = existing?.grade ??
        (_settings.grades.isNotEmpty
            ? _settings.grades.first
            : 'الصف الثالث الثانوي');

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: LibraryConfig.warmBeige,
            title: Text(existing == null ? 'إضافة مدرس' : 'تعديل مدرس'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم المدرس',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _settings.subjects.contains(subject) ? subject : null,
                    decoration: const InputDecoration(
                      labelText: 'المادة',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _settings.subjects
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => subject = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _settings.grades.contains(grade) ? grade : null,
                    decoration: const InputDecoration(
                      labelText: 'المرحلة',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _settings.grades
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDlg(() => grade = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: scheduleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'المواعيد',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: centerCtrl,
                    decoration: const InputDecoration(
                      labelText: 'السنتر / المكان',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: waCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'واتساب بالصيغة الدولية (2010...)',
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: LibraryConfig.orangeAccent,
                ),
                onPressed: () async {
                  final payload = {
                    'name': nameCtrl.text.trim(),
                    'subject': subject,
                    'grade': grade,
                    'schedule': scheduleCtrl.text.trim(),
                    'center': centerCtrl.text.trim(),
                    'whatsapp_number': waCtrl.text.trim(),
                  };
                  if (existing == null) {
                    await SupabaseApi.insert('teachers', payload);
                  } else {
                    await SupabaseApi.update(
                      'teachers',
                      payload,
                      matchQuery: {'id': 'eq.${existing.id}'},
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  await _loadAll();
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTeachersTab() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTeacherEditor(),
        backgroundColor: LibraryConfig.orangeAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة مدرس'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: _teachers.length,
          itemBuilder: (_, i) {
            final t = _teachers[i];
            return Container(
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
                          t.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${t.subject} • ${t.grade}',
                          style: const TextStyle(
                            color: LibraryConfig.olivePrimary,
                            fontSize: 12.5,
                          ),
                        ),
                        Text(
                          t.schedule,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: LibraryConfig.oliveDark),
                    onPressed: () => _showTeacherEditor(existing: t),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      await SupabaseApi.delete(
                        'teachers',
                        matchQuery: {'id': 'eq.${t.id}'},
                      );
                      await _loadAll();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==================== 4. STUDENTS & SETTINGS TAB ====================
  void _showSettingsDialog() {
    final vcCtrl = TextEditingController(text: _settings.vodafoneCash);
    final waCtrl = TextEditingController(text: _settings.whatsappNumber);
    final annCtrl = TextEditingController(text: _settings.announcement);
    final verCtrl = TextEditingController(text: _settings.latestVersion);
    final urlCtrl = TextEditingController(text: _settings.updateUrl);
    final gradesCtrl = TextEditingController(text: _settings.grades.join('، '));
    final subjCtrl = TextEditingController(text: _settings.subjects.join('، '));

    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: LibraryConfig.warmBeige,
          title: const Text('إعدادات وتحديثات التطبيق'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: vcCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رقم فودافون كاش',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: waCtrl,
                  decoration: const InputDecoration(
                    labelText: 'واتساب المكتبة (2010...)',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: annCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'إعلان / تنبيه يظهر لكل الطلبة',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subjCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'المواد الدراسية (افصل بينها بفاصلة)',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: gradesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'المراحل الدراسية (افصل بينها بفاصلة)',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: verCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رقم أحدث إصدار (مثال: 2.1.0)',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: urlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رابط تحميل التحديث الجديد (APK)',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LibraryConfig.orangeAccent,
              ),
              onPressed: () async {
                final grades = gradesCtrl.text
                    .split(RegExp(r'[,،]'))
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                final subjects = subjCtrl.text
                    .split(RegExp(r'[,،]'))
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                await SupabaseApi.update(
                  'app_settings',
                  {
                    'vodafone_cash': vcCtrl.text.trim(),
                    'whatsapp_number': waCtrl.text.trim(),
                    'announcement': annCtrl.text.trim(),
                    'latest_version': verCtrl.text.trim(),
                    'update_url': urlCtrl.text.trim(),
                    'grades': grades,
                    'subjects': subjects,
                  },
                  matchQuery: {'id': 'eq.1'},
                );
                if (ctx.mounted) Navigator.pop(ctx);
                await _loadAll();
              },
              child: const Text('حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentsAndSettingsTab() {
    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _showSettingsDialog,
                  icon: const Icon(Icons.tune_rounded),
                  label: const Text('إعدادات وتحديث التطبيق'),
                  style: FilledButton.styleFrom(
                    backgroundColor: LibraryConfig.orangeAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  final csv = StringBuffer('الاسم,الموبايل,المرحلة,الحالة\n');
                  for (final s in _students) {
                    csv.writeln(
                      '${s.name},${s.phone},${s.grade},${s.isActive ? "نشط" : "محظور"}',
                    );
                  }
                  Clipboard.setData(ClipboardData(text: csv.toString()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'تم نسخ جدول الطلاب (CSV) — الصقه مباشرة في Excel!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('نسخ Excel'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LibraryConfig.warmBeige,
                  side: const BorderSide(color: LibraryConfig.warmBeige),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'الطلاب المسجلون (${_students.length})',
            style: const TextStyle(
              color: LibraryConfig.warmBeige,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ..._students.map(
            (s) => Container(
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
                          s.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${s.phone} • ${s.grade}',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      await SupabaseApi.update(
                        'students',
                        {'is_active': !s.isActive},
                        matchQuery: {'id': 'eq.${s.id}'},
                      );
                      await _loadAll();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: s.isActive
                          ? Colors.red.shade700
                          : LibraryConfig.olivePrimary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(s.isActive ? 'حظر' : 'تفعيل'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'إدارة الطلبات',
      'إدارة المذكرات',
      'إدارة المدرسين',
      'الطلاب والتحكم',
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/metro_logo.png',
                width: 34,
                height: 34,
              ),
            ),
            const SizedBox(width: 8),
            Text(titles[_tab], style: const TextStyle(fontSize: 17)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child:
                  CircularProgressIndicator(color: LibraryConfig.orangeAccent),
            )
          : [
              _buildOrdersTab(),
              _buildNotesTab(),
              _buildTeachersTab(),
              _buildStudentsAndSettingsTab(),
            ][_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: LibraryConfig.oliveDark,
        indicatorColor: LibraryConfig.orangeAccent.withAlpha(45),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined,
                color: LibraryConfig.warmBeige),
            selectedIcon:
                Icon(Icons.receipt_long, color: LibraryConfig.orangeAccent),
            label: 'الطلبات',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: LibraryConfig.warmBeige),
            selectedIcon:
                Icon(Icons.menu_book, color: LibraryConfig.orangeAccent),
            label: 'المذكرات',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined, color: LibraryConfig.warmBeige),
            selectedIcon: Icon(Icons.school, color: LibraryConfig.orangeAccent),
            label: 'المدرسين',
          ),
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined,
                color: LibraryConfig.warmBeige),
            selectedIcon: Icon(Icons.admin_panel_settings,
                color: LibraryConfig.orangeAccent),
            label: 'التحكم',
          ),
        ],
      ),
    );
  }
}
