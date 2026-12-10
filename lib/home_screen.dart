import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'admin_panel_screen.dart';
import 'auth_repository.dart';
import 'auth_screen.dart';
import 'cart_badge.dart';
import 'cart_provider.dart';
import 'cart_screen.dart';
import 'consejos_screen.dart';
import 'core_theme.dart';
import 'custom_button.dart';
import 'favoritos_provider.dart';
import 'favoritos_screen.dart';
import 'servicios_screen.dart';
import 'vacante_detail_screen.dart';
import 'vacante_model.dart';
import 'vacante_repository.dart';
import 'vacantes_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final VacanteRepository _repository = VacanteRepository();
  final AuthRepository _auth = AuthRepository();
  List<Vacante> _vacantes = [];
  bool _cargando = true;
  bool _esAdmin = false;

  @override
  void initState() {
    super.initState();
    // Los favoritos viven en Firestore: se descargan al entrar a la app.
    context.read<FavoritosProvider>().cargar();
    _cargarVacantes();
    _verificarAdmin();
  }

  Future<void> _cargarVacantes() async {
    try {
      final lista = await _repository.obtenerVacantes();
      if (!mounted) return;
      setState(() => _vacantes = lista);
    } catch (e) {
      debugPrint('Error al cargar oportunidades: $e');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _verificarAdmin() async {
    try {
      final admin = await _auth.esAdmin();
      if (!mounted) return;
      setState(() => _esAdmin = admin);
    } catch (e) {
      debugPrint('No se pudo verificar el rol: $e');
    }
  }

  /// Abre una pantalla y, al volver, refresca los contadores.
  Future<void> _ir(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantalla),
    );
    if (mounted) _cargarVacantes();
  }

  /// Cierra sesión y limpia el estado local (favoritos y carrito).
  Future<void> _cerrarSesion() async {
    final favoritos = context.read<FavoritosProvider>();
    final carrito = context.read<CartProvider>();
    await _auth.cerrarSesion();
    favoritos.limpiar();
    carrito.vaciar();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<FavoritosProvider>();
    final carrito = context.watch<CartProvider>();
    final correo = _auth.usuarioActual?.email ?? '';

    final total = _vacantes.length;
    final guardadas = _vacantes.where((v) => favoritos.esFavorito(v.id)).length;
    // Abiertas: con fecha límite hoy o después. Ya vienen ordenadas por fecha.
    final abiertas = _vacantes
        .where((v) => (v.diasRestantes ?? -1) >= 0)
        .toList();
    final porCerrar = abiertas.where((v) => v.diasRestantes! <= 7).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Primer Paso'),
        actions: [
          const CartBadge(),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _cargarVacantes,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            _Bienvenida(correo: correo),
            const SizedBox(height: AppSpacing.md),

            // Resumen en números (se pueden tocar).
            Row(
              children: [
                Expanded(
                  child: _Estadistica(
                    icono: Icons.search,
                    valor: _cargando ? '…' : '$total',
                    etiqueta: 'publicadas',
                    onTap: () => _ir(const VacantesScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _Estadistica(
                    icono: Icons.favorite_border,
                    valor: _cargando ? '…' : '$guardadas',
                    etiqueta: 'guardadas',
                    onTap: () => _ir(const FavoritosScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _Estadistica(
                    icono: Icons.event_outlined,
                    valor: _cargando ? '…' : '$porCerrar',
                    etiqueta: 'por cerrar',
                    onTap: () => _ir(const VacantesScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            const _TituloSeccion(titulo: 'Explora por tipo'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final tipo in tiposOportunidad)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _AccesoTipo(
                        tipo: tipo,
                        cantidad: _vacantes.where((v) => v.tipo == tipo).length,
                        cargando: _cargando,
                        onTap: () => _ir(VacantesScreen(tipoInicial: tipo)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Las 3 oportunidades con la fecha límite más cercana.
            _TituloSeccion(
              titulo: 'Cierran pronto',
              accion: 'Ver todas',
              onAccion: () => _ir(const VacantesScreen()),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_cargando)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (abiertas.isEmpty)
              const _AvisoVacio(texto: 'No hay fechas límite próximas por ahora.')
            else
              for (final v in abiertas.take(3))
                _FilaProxima(
                  vacante: v,
                  onTap: () =>
                      _ir(VacanteDetailScreen(vacante: v, esAdmin: _esAdmin)),
                ),
            const SizedBox(height: AppSpacing.lg),

            const _TituloSeccion(titulo: 'Prepárate para postularte'),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _AccesoPreparate(
                    icono: Icons.storefront_outlined,
                    titulo: 'Tienda',
                    texto: 'CV, entrevistas y cursos',
                    onTap: () => _ir(const ServiciosScreen()),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _AccesoPreparate(
                    icono: Icons.tips_and_updates_outlined,
                    titulo: 'Consejos',
                    texto: 'Antes de postularte',
                    onTap: () => _ir(const ConsejosScreen()),
                  ),
                ),
              ],
            ),
            // Solo aparece si hay algo en el carrito.
            if (!carrito.estaVacio) ...[
              const SizedBox(height: AppSpacing.md),
              _ResumenCarrito(
                cantidad: carrito.cantidad,
                total: carrito.total,
                onTap: () => _ir(const CartScreen()),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),

            CustomButton(
              texto: 'Ver todas las oportunidades',
              icono: Icons.list,
              onPressed: () => _ir(const VacantesScreen()),
            ),
            const SizedBox(height: AppSpacing.md),
            CustomButton(
              texto: 'Mis favoritos',
              icono: Icons.favorite_border,
              outlined: true,
              onPressed: () => _ir(const FavoritosScreen()),
            ),
            if (_esAdmin) ...[
              const SizedBox(height: AppSpacing.md),
              CustomButton(
                texto: 'Panel de administración',
                icono: Icons.admin_panel_settings_outlined,
                outlined: true,
                onPressed: () => _ir(const AdminPanelScreen()),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de bienvenida con el correo del usuario.
class _Bienvenida extends StatelessWidget {
  final String correo;

  const _Bienvenida({required this.correo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primario, Color(0xFF28577A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.sombra,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HOLA, QUÉ BUENO VERTE',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Tu próximo paso empieza aquí',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Vacantes, becas y prácticas para crecer.',
                  style: TextStyle(color: Colors.white70, height: 1.4),
                ),
                if (correo.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 16,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          correo,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    child: Text(
                      'ODS 8 · Trabajo decente',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'img/home.png',
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.school_outlined,
                size: 56,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección con un botón opcional a la derecha.
class _TituloSeccion extends StatelessWidget {
  final String titulo;
  final String? accion;
  final VoidCallback? onAccion;

  const _TituloSeccion({required this.titulo, this.accion, this.onAccion});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.titleMedium),
        if (accion != null)
          TextButton(onPressed: onAccion, child: Text(accion!)),
      ],
    );
  }
}

class _Estadistica extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final VoidCallback onTap;

  const _Estadistica({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: AppColors.sombra,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icono, color: AppColors.primario, size: 22),
            const SizedBox(height: AppSpacing.xs),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textoPrincipal,
              ),
            ),
            Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccesoTipo extends StatelessWidget {
  final String tipo;
  final int cantidad;
  final bool cargando;
  final VoidCallback onTap;

  const _AccesoTipo({
    required this.tipo,
    required this.cantidad,
    required this.cargando,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.colorTipo(tipo);
    // Etiqueta en plural para el acceso rápido.
    final nombre = tipo == 'Práctica' ? 'Prácticas' : '${tipo}s';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(AppColors.iconoTipo(tipo), color: color),
            const SizedBox(height: AppSpacing.sm),
            Text(
              nombre,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            Text(
              cargando ? '…' : '$cantidad',
              style: TextStyle(color: color, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila compacta de una oportunidad con su plazo.
class _FilaProxima extends StatelessWidget {
  final Vacante vacante;
  final VoidCallback onTap;

  const _FilaProxima({required this.vacante, required this.onTap});

  String _textoPlazo(int dias) {
    if (dias == 0) return 'Hoy';
    if (dias == 1) return 'Mañana';
    return 'En $dias días';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.colorTipo(vacante.tipo);
    final dias = vacante.diasRestantes ?? 0;
    final colorPlazo = dias <= 7
        ? AppColors.favorito
        : AppColors.textoSecundario;

    return Card(
      elevation: 1,
      shadowColor: AppColors.sombra,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(AppColors.iconoTipo(vacante.tipo), color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vacante.titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textoPrincipal,
                      ),
                    ),
                    Text(
                      vacante.empresa,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colorPlazo.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _textoPlazo(dias),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colorPlazo,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvisoVacio extends StatelessWidget {
  final String texto;

  const _AvisoVacio({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.event_available_outlined,
            color: AppColors.textoSecundario,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Acceso a la tienda o a los consejos.
class _AccesoPreparate extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String texto;
  final VoidCallback onTap;

  const _AccesoPreparate({
    required this.icono,
    required this.titulo,
    required this.texto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: AppColors.sombra,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.acento.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: AppColors.acento),
            ),
            const SizedBox(height: 12),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textoPrincipal,
              ),
            ),
            Text(
              texto,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aviso del carrito en Inicio (solo si tiene servicios).
class _ResumenCarrito extends StatelessWidget {
  final int cantidad;
  final double total;
  final VoidCallback onTap;

  const _ResumenCarrito({
    required this.cantidad,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.primario.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_cart_outlined, color: AppColors.primario),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tu carrito',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textoPrincipal,
                    ),
                  ),
                  Text(
                    '${cantidad == 1 ? '1 servicio' : '$cantidad servicios'}'
                    ' · \$${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textoSecundario),
          ],
        ),
      ),
    );
  }
}
