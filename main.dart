import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'features/admin/admin_patients_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/caregiver/caregiver_screen.dart';
import 'features/caregiver/caregivers_list_screen.dart';
import 'features/caregiver/guia_cuidador_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/map/coverage_screen.dart';
import 'features/map/map_services_screen.dart';
import 'features/opportunities/my_applications_screen.dart';
import 'features/opportunities/opportunities_screen.dart';
import 'features/patient/my_requests_screen.dart';
import 'features/patient/nearby_caregivers_screen.dart';
import 'features/patient/patient_screen.dart';
import 'features/privacy/privacy_screen.dart';
import 'features/training/training_screen.dart';
import 'services/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Sesion.cargar();
  runApp(const CuidarMexApp());
}

/// Paleta de la app (la misma del diseño aprobado).
class Paleta {
  static const verde = Color(0xFF0F9D94);
  static const verdeOscuro = Color(0xFF0B7F86);
  static const verdeClaro = Color(0xFF19B5A9);
  static const morado = Color(0xFF7B3FA0);
  static const moradoOscuro = Color(0xFF6A2D93);
  static const moradoClaro = Color(0xFF9A47BD);
  static const marino = Color(0xFF12275A);
  static const fondo = Color(0xFFF4F8FA);
  static const gris = Color(0xFF7B8A99);
}

/// Oculta la barra gris de desplazamiento en web/escritorio (se sigue
/// pudiendo bajar con rueda del ratón, arrastre y dedo).
class SinBarraScroll extends MaterialScrollBehavior {
  const SinBarraScroll();

  @override
  Widget buildScrollbar(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class CuidarMexApp extends StatelessWidget {
  const CuidarMexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CuidarMéx',
      scrollBehavior: const SinBarraScroll(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Paleta.verde),
        scaffoldBackgroundColor: Paleta.fondo,
      ),
      // Sin sesión solo se ve el login. Si la sesión se cierra (botón o 401),
      // se vuelve al login automáticamente.
      home: ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: Sesion.usuario,
        builder: (context, usuario, _) {
          if (usuario == null) return const LoginScreen();
          return const HomeScreen();
        },
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _ir(BuildContext context, Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  Future<void> _salir(BuildContext context) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres salir de CuidarMéx?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Salir')),
        ],
      ),
    );
    if (seguro == true) {
      // Quita las pantallas abiertas y deja que el login aparezca solo.
      if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      await Sesion.cerrar();
    }
  }

  String get _etiquetaRol {
    if (Sesion.esAdmin) return 'Administrador';
    if (Sesion.esCuidador) return 'Cuidador';
    return 'Familia';
  }

  // ---------- TARJETA PRINCIPAL (morada / verde azulado) ----------
  Widget _tarjetaPrincipal({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    required List<Color> colores,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Ink(
            height: 140,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colores,
              ),
              boxShadow: [
                BoxShadow(
                  color: colores.last.withOpacity(0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icono, color: Colors.white, size: 24),
                ),
                const Spacer(),
                Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.92),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- TÍTULO DE SECCIÓN ----------
  Widget _seccion(String texto) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 22, 6, 8),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
          color: Paleta.gris,
        ),
      ),
    );
  }

  // ---------- OPCIÓN DE LISTA ----------
  Widget _opcion({
    required IconData icono,
    required Color color,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icono, color: color, size: 22),
      ),
      title: Text(
        titulo,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Paleta.marino,
        ),
      ),
      subtitle: Text(
        subtitulo,
        style: const TextStyle(fontSize: 12, color: Paleta.gris),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFFB0BCC7)),
    );
  }

  // ---------- GRUPO DE OPCIONES EN TARJETA BLANCA ----------
  Widget _grupo(List<Widget> opciones) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < opciones.length; i++) ...[
            opciones[i],
            if (i < opciones.length - 1)
              const Divider(height: 1, indent: 66, color: Color(0xFFEEF2F5)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final familia = Sesion.esFamilia;
    final cuidador = Sesion.esCuidador;
    final admin = Sesion.esAdmin;
    final nombre = Sesion.nombre.split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ----- ENCABEZADO CON LOGO Y SESIÓN -----
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/logo_cuidarmex.png',
                    height: 70,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        nombre,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Paleta.marino,
                        ),
                      ),
                      Text(
                        _etiquetaRol,
                        style: const TextStyle(fontSize: 12, color: Paleta.gris),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Cerrar sesión',
                    onPressed: () => _salir(context),
                    icon: const Icon(Icons.logout, color: Paleta.marino),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            'Hola, $nombre',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Paleta.marino,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.fromLTRB(6, 4, 6, 14),
                          child: Text(
                            'Cuidado de calidad, cerca de ti en las 16 alcaldías',
                            style: TextStyle(fontSize: 13, color: Color(0xFF5B6B7A)),
                          ),
                        ),

                        // ================= FAMILIA =================
                        if (familia) ...[
                          Row(
                            children: [
                              _tarjetaPrincipal(
                                icono: Icons.volunteer_activism,
                                titulo: 'Necesito cuidado',
                                subtitulo: 'Solicita apoyo',
                                colores: const [Paleta.moradoClaro, Paleta.moradoOscuro],
                                onTap: () => _ir(context, const PatientScreen()),
                              ),
                              const SizedBox(width: 12),
                              _tarjetaPrincipal(
                                icono: Icons.near_me,
                                titulo: 'Cuidadores cerca',
                                subtitulo: 'Distancia y tiempo',
                                colores: const [Paleta.verdeClaro, Paleta.verdeOscuro],
                                onTap: () => _ir(context, const NearbyCaregiversScreen()),
                              ),
                            ],
                          ),
                          _seccion('PARA FAMILIAS'),
                          _grupo([
                            _opcion(
                              icono: Icons.search,
                              color: Paleta.morado,
                              titulo: 'Ver cuidadores',
                              subtitulo: 'Perfiles y calificaciones',
                              onTap: () => _ir(context, const CaregiversListScreen()),
                            ),
                            _opcion(
                              icono: Icons.assignment,
                              color: Paleta.morado,
                              titulo: 'Mis solicitudes',
                              subtitulo: 'Estado, distancia y calificación',
                              onTap: () => _ir(context, const MyRequestsScreen()),
                            ),
                          ]),
                        ],

                        // ================= CUIDADOR =================
                        if (cuidador) ...[
                          Row(
                            children: [
                              _tarjetaPrincipal(
                                icono: Icons.work,
                                titulo: 'Oportunidades',
                                subtitulo: 'Pacientes cerca de ti',
                                colores: const [Paleta.verdeClaro, Paleta.verdeOscuro],
                                onTap: () => _ir(context, const OpportunitiesScreen()),
                              ),
                              const SizedBox(width: 12),
                              _tarjetaPrincipal(
                                icono: Icons.badge,
                                titulo: Sesion.caregiverId == null
                                    ? 'Crear mi perfil'
                                    : 'Mi perfil',
                                subtitulo: Sesion.caregiverId == null
                                    ? 'Necesario para postularte'
                                    : 'Datos profesionales',
                                colores: const [Paleta.moradoClaro, Paleta.moradoOscuro],
                                onTap: () => _ir(context, const CaregiverScreen()),
                              ),
                            ],
                          ),
                          _seccion('PARA CUIDADORES'),
                          _grupo([
                            _opcion(
                              icono: Icons.check_circle,
                              color: Paleta.verde,
                              titulo: 'Mis postulaciones',
                              subtitulo: 'Asignar y completar servicios',
                              onTap: () => _ir(context, const MyApplicationsScreen()),
                            ),
                            _opcion(
                              icono: Icons.school,
                              color: Paleta.verde,
                              titulo: 'Capacitación inteligente',
                              subtitulo: 'Cursos y certificaciones',
                              onTap: () => _ir(context, const TrainingScreen()),
                            ),
                            _opcion(
                              icono: Icons.shield,
                              color: Paleta.morado,
                              titulo: 'Guía del cuidador',
                              subtitulo: 'Servicios, protección legal y datos',
                              onTap: () => _ir(context, const GuiaCuidadorScreen()),
                            ),
                          ]),
                        ],

                        // ================= ADMIN =================
                        if (admin) ...[
                          _seccion('ADMINISTRACIÓN'),
                          _grupo([
                            _opcion(
                              icono: Icons.folder_shared,
                              color: Paleta.moradoOscuro,
                              titulo: 'Pacientes registrados',
                              subtitulo: 'Base completa (queda en bitácora)',
                              onTap: () => _ir(context, const AdminPatientsScreen()),
                            ),
                            _opcion(
                              icono: Icons.search,
                              color: Paleta.morado,
                              titulo: 'Cuidadores',
                              subtitulo: 'Perfiles y calificaciones',
                              onTap: () => _ir(context, const CaregiversListScreen()),
                            ),
                          ]),
                        ],

                        // ============ PARA TODOS: DATOS ============
                        _seccion('INFORMACIÓN Y DATOS'),
                        _grupo([
                          _opcion(
                            icono: Icons.leaderboard,
                            color: Paleta.marino,
                            titulo: 'Déficit por alcaldía',
                            subtitulo: 'Dónde faltan más cuidadores',
                            onTap: () => _ir(context, const CoverageScreen()),
                          ),
                          _opcion(
                            icono: Icons.bar_chart,
                            color: Paleta.marino,
                            titulo: 'Observatorio CuidarMéx',
                            subtitulo: 'Indicadores y semáforo',
                            onTap: () => _ir(context, const DashboardScreen()),
                          ),
                          _opcion(
                            icono: Icons.map,
                            color: Paleta.marino,
                            titulo: 'Mapa de servicios',
                            subtitulo: 'Cobertura por alcaldía',
                            onTap: () => _ir(context, const MapServicesScreen()),
                          ),
                        ]),

                        const SizedBox(height: 18),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => _ir(context, const AvisoPrivacidadScreen()),
                            icon: const Icon(Icons.privacy_tip_outlined, size: 18),
                            label: const Text('Aviso de privacidad'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
