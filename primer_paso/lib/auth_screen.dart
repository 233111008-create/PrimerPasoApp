import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_repository.dart';
import 'core_theme.dart';
import 'custom_button.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthRepository _auth = AuthRepository();
  final _formKey = GlobalKey<FormState>();
  final _correoCtrl = TextEditingController();
  final _contrasenaCtrl = TextEditingController();
  final _confirmarCtrl = TextEditingController();
  bool _esRegistro = false;
  bool _verContrasena = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _contrasenaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    final correo = _correoCtrl.text.trim();
    final contrasena = _contrasenaCtrl.text;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      if (_esRegistro) {
        await _auth.registrar(correo, contrasena);
      } else {
        await _auth.iniciarSesion(correo, contrasena);
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = AuthRepository.mensajeDeError(e));
    } catch (e) {
      debugPrint('Error de autenticación: $e');
      if (!mounted) return;
      setState(() => _error = 'Ocurrió un error inesperado. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esRegistro ? 'Crear cuenta' : 'Iniciar sesión'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.sombra,
                      blurRadius: 28,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                  children: [
                    Image.asset(
                      'img/logo.png',
                      width: 96,
                      height: 96,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.trending_up,
                        size: 80,
                        color: AppColors.primario,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _correoCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                      validator: (valor) {
                        final v = (valor ?? '').trim();
                        if (v.isEmpty) return 'Escribe tu correo electrónico';
                        final formato = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                        if (!formato.hasMatch(v)) {
                          return 'Escribe un correo válido (ej. nombre@correo.com)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _contrasenaCtrl,
                      obscureText: !_verContrasena,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _verContrasena ? 'Ocultar' : 'Mostrar',
                          icon: Icon(
                            _verContrasena
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _verContrasena = !_verContrasena),
                        ),
                      ),
                      validator: (valor) {
                        final v = valor ?? '';
                        if (v.isEmpty) return 'Escribe tu contraseña';
                        if (_esRegistro && v.length < 6) {
                          return 'Usa al menos 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    if (_esRegistro) ...[
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _confirmarCtrl,
                        obscureText: !_verContrasena,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (valor) {
                          if (valor != _contrasenaCtrl.text) {
                            return 'Las contraseñas no coinciden';
                          }
                          return null;
                        },
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.favorito),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _cargando
                        ? const CircularProgressIndicator()
                        : CustomButton(
                            texto: _esRegistro ? 'Registrarme' : 'Entrar',
                            onPressed: _enviar,
                          ),
                    TextButton(
                      onPressed: _cargando
                          ? null
                          : () => setState(() {
                              _esRegistro = !_esRegistro;
                              _error = null;
                              _confirmarCtrl.clear();
                            }),
                      child: Text(
                        _esRegistro
                            ? '¿Ya tienes cuenta? Inicia sesión'
                            : '¿No tienes cuenta? Regístrate',
                      ),
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
      ),
    );
  }
}
