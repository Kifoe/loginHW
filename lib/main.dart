import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Логувальний екран типу йоу я крут домашку зробив',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  static const String nickname = 'kifoe';
  static const String password = 'labubu';

  final _nickController = TextEditingController();
  final _passController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _errorMessage = '';

  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = CurvedAnimation(parent: _shakeController, curve: Curves.linear);
  }

  @override
  void dispose() {
    _nickController.dispose();
    _passController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _submit() {
    final nick = _nickController.text.trim();
    final pass = _passController.text;

    if (nick == nickname && pass == password) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      setState(() {
        _errorMessage = 'Невірний нікнейм або пароль.';
      });
      _passController.clear();
      _shakeController.forward(from: 0.0);
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) {
          setState(() {
            _errorMessage = '';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (context, child) {
              final progress = _shakeAnimation.value;
              final offsetX = math.sin(progress * math.pi * 8) * 8.0;
              return Transform.translate(
                offset: Offset(offsetX, 0),
                child: child,
              );
            },
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: math.min(420, width - 32)),
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 28.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Увійти', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nickController,
                              decoration: const InputDecoration(
                                labelText: 'Нікнейм',
                                border: OutlineInputBorder(),
                              ),
                              textInputAction: TextInputAction.next,
                              validator: (v) => (v == null || v.trim().isEmpty) ? 'Введіть нікнейм' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passController,
                              decoration: const InputDecoration(
                                labelText: 'Пароль',
                                border: OutlineInputBorder(),
                              ),
                              obscureText: true,
                              onFieldSubmitted: (_) => _onLoginPressed(),
                              validator: (v) => (v == null || v.isEmpty) ? 'Введіть пароль' : null,
                            ),
                            const SizedBox(height: 12),
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 250),
                              opacity: _errorMessage.isEmpty ? 0.0 : 1.0,
                              child: _errorMessage.isEmpty
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.error_outline, color: Colors.red, size: 20),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _errorMessage,
                                              style: const TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _onLoginPressed,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Text('Увійти'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Нік: $nickname  •  Пароль: $password',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onLoginPressed() {
    if (_formKey.currentState?.validate() ?? false) {
      _submit();
    } else {
      setState(() {
        _errorMessage = 'Будь ласка, заповніть усі поля.';
      });
      _shakeController.forward(from: 0.0);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() => _errorMessage = '');
        }
      });
    }
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Головна'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Ви успішно увійшли!', style: TextStyle(fontSize: 18)),
      ),
    );
  }
}
