import 'package:flutter/material.dart';
import '../config/library_config.dart';
import '../services/storage_service.dart';

class AuthScreen extends StatefulWidget {
  final void Function(StudentAccount account) onAuthenticated;

  const AuthScreen({super.key, required this.onAuthenticated});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _storage = StorageService();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = true;
  bool _obscurePassword = true;
  bool _loading = false;
  String _selectedGrade = 'الصف الثالث الثانوي';

  static const List<String> _grades = [
    'الصف الثالث الثانوي',
    'الصف الثاني الثانوي',
    'الصف الأول الثانوي',
    'المرحلة الإعدادية',
    'الجامعة',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (_isRegisterMode && name.length < 3) {
      _showError('من فضلك اكتب اسم الطالب بشكل صحيح.');
      return;
    }
    if (phone.length < 11 || !phone.startsWith('01')) {
      _showError('من فضلك اكتب رقم موبايل مصري صحيح (11 رقم يبدأ بـ 01).');
      return;
    }
    if (password.length < 4) {
      _showError('كلمة السر لازم تكون 4 أرقام أو حروف على الأقل.');
      return;
    }

    setState(() => _loading = true);

    if (_isRegisterMode) {
      final account = StudentAccount(
        name: name,
        phone: phone,
        grade: _selectedGrade,
        password: password,
      );
      final err = await _storage.registerAccount(account);
      if (!mounted) return;
      setState(() => _loading = false);
      if (err != null) {
        _showError(err);
        return;
      }
      widget.onAuthenticated(account);
    } else {
      final account = await _storage.login(phone: phone, password: password);
      if (!mounted) return;
      setState(() => _loading = false);
      if (account == null) {
        _showError('رقم الموبايل أو كلمة السر غير صحيحة.');
        return;
      }
      widget.onAuthenticated(account);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LibraryConfig.olivePrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: LibraryConfig.oliveDark,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: LibraryConfig.orangeAccent.withAlpha(180),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(60),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/images/metro_logo.png',
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  LibraryConfig.libraryName,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: LibraryConfig.pureWhite,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  LibraryConfig.librarySubtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: LibraryConfig.warmBeige,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: LibraryConfig.warmBeige,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(45),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: LibraryConfig.olivePrimary.withAlpha(24),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _isRegisterMode = true),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _isRegisterMode
                                        ? LibraryConfig.olivePrimary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Text(
                                    'حساب جديد',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _isRegisterMode
                                          ? LibraryConfig.pureWhite
                                          : LibraryConfig.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _isRegisterMode = false),
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: !_isRegisterMode
                                        ? LibraryConfig.olivePrimary
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Text(
                                    'تسجيل الدخول',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: !_isRegisterMode
                                          ? LibraryConfig.pureWhite
                                          : LibraryConfig.textDark,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (_isRegisterMode) ...[
                        TextField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'اسم الطالب ثلاثي',
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                              color: LibraryConfig.olivePrimary,
                            ),
                            filled: true,
                            fillColor: LibraryConfig.pureWhite,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedGrade,
                          decoration: InputDecoration(
                            labelText: 'المرحلة الدراسية',
                            prefixIcon: const Icon(
                              Icons.school_outlined,
                              color: LibraryConfig.olivePrimary,
                            ),
                            filled: true,
                            fillColor: LibraryConfig.pureWhite,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(13),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: _grades
                              .map(
                                (g) => DropdownMenuItem<String>(
                                  value: g,
                                  child: Text(g),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedGrade = val);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'رقم الموبايل (واتساب)',
                          hintText: '01XXXXXXXXX',
                          prefixIcon: const Icon(
                            Icons.phone_android_rounded,
                            color: LibraryConfig.olivePrimary,
                          ),
                          filled: true,
                          fillColor: LibraryConfig.pureWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'كلمة السر',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: LibraryConfig.olivePrimary,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: LibraryConfig.textMuted,
                            ),
                          ),
                          filled: true,
                          fillColor: LibraryConfig.pureWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: _loading ? null : _submit,
                        icon: Icon(
                          _isRegisterMode
                              ? Icons.person_add_alt_1_rounded
                              : Icons.login_rounded,
                        ),
                        label: Text(
                          _loading
                              ? 'جاري الدخول...'
                              : (_isRegisterMode
                                  ? 'إنشاء الحساب والدخول'
                                  : 'تسجيل الدخول'),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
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
