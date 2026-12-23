import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MyApp());


class Perfil {
  final String nombre;
  final String documento;
  final String telefono;
  final String cargo;
  final String correo;
  final String? fotoPath;
  const Perfil({
    required this.nombre,
    required this.documento,
    required this.telefono,
    required this.cargo,
    required this.correo,
    this.fotoPath,
  });
}

final ValueNotifier<Perfil?> perfilActual = ValueNotifier<Perfil?>(null);

// Avatar circular reutilizable (foto o ícono por defecto).
class AvatarCircular extends StatelessWidget {
  final String? fotoPath;
  final double radio;
  const AvatarCircular({super.key, this.fotoPath, this.radio = 60});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radio,
      backgroundColor: colores.primaryContainer,
      backgroundImage: fotoPath != null ? FileImage(File(fotoPath!)) : null,
      child: fotoPath == null
          ? Icon(Icons.person, size: radio, color: colores.onPrimaryContainer)
          : null,
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoftPet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1F9DB8),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF1F8FB),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFD5E9F0)),
          ),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginPage(),
        '/registro': (_) => const RegistroPage(),
        '/inicio': (_) => const InicioPage(),
      },
    );
  }
}

// ---------------------------- LOGIN ----------------------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _ocultar = true;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  void _ingresar() {
    if (_formKey.currentState!.validate()) {
      // Aquí irá la validación real contra la base de datos de SoftPet.
      Navigator.pushReplacementNamed(context, '/inicio');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: colores.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.pets,
                        size: 52, color: colores.onPrimary),
                  ),
                  const SizedBox(height: 16),
                  Text('SoftPet',
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Ingresa con tu cuenta de empleado'),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Correo',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Ingresa un correo válido'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _clave,
                    obscureText: _ocultar,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_ocultar
                            ? Icons.visibility_off
                            : Icons.visibility),
                        onPressed: () => setState(() => _ocultar = !_ocultar),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Mínimo 6 caracteres'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _ingresar,
                      child: const Text('Ingresar'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/registro'),
                    child: const Text('¿Eres nuevo? Registra tu cuenta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------- REGISTRO DE EMPLEADO -----------------------
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  static const _cargos = ['Empleado', 'Administrador'];

  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _documento = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  final _confirmar = TextEditingController();
  String? _cargo;
  String? _fotoPath;
  bool _ocultar = true;
  final _picker = ImagePicker();

  Future<void> _elegirFoto(ImageSource origen) async {
    final imagen = await _picker.pickImage(
      source: origen,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (imagen != null) setState(() => _fotoPath = imagen.path);
  }

  void _menuFoto() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto'),
              onTap: () {
                Navigator.pop(ctx);
                _elegirFoto(ImageSource.camera);
              },
            ),
            if (_fotoPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Quitar foto'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _fotoPath = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombre.dispose();
    _documento.dispose();
    _telefono.dispose();
    _correo.dispose();
    _clave.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  void _registrar() {
    if (_formKey.currentState!.validate()) {
      // Aquí irá el guardado real del empleado en la base de datos.
      perfilActual.value = Perfil(
        nombre: _nombre.text.trim(),
        documento: _documento.text.trim(),
        telefono: _telefono.text.trim(),
        cargo: _cargo!,
        correo: _correo.text.trim(),
        fotoPath: _fotoPath,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Empleado registrado (boceto)')),
      );
      Navigator.pop(context);
    }
  }

  String? _obligatorio(String? v, String mensaje) =>
      (v == null || v.trim().isEmpty) ? mensaje : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar empleado')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: _menuFoto,
                  child: Stack(
                    children: [
                      AvatarCircular(fotoPath: _fotoPath, radio: 60),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Icon(Icons.camera_alt,
                              size: 18,
                              color: Theme.of(context).colorScheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _menuFoto,
                  child: Text(_fotoPath == null
                      ? 'Agregar foto de perfil'
                      : 'Cambiar foto'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nombre,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => _obligatorio(v, 'Ingresa el nombre'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _documento,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Documento de identidad',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) => _obligatorio(v, 'Ingresa el documento'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _telefono,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => _obligatorio(v, 'Ingresa el teléfono'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _cargo,
                  decoration: const InputDecoration(
                    labelText: 'Cargo',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  items: [
                    for (final c in _cargos)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setState(() => _cargo = v),
                  validator: (v) => v == null ? 'Selecciona un cargo' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Ingresa un correo válido'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _clave,
                  obscureText: _ocultar,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _ocultar ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _ocultar = !_ocultar),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Mínimo 6 caracteres'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmar,
                  obscureText: _ocultar,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar contraseña',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (v) =>
                      v != _clave.text ? 'Las contraseñas no coinciden' : null,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _registrar,
                    child: const Text('Registrar empleado'),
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

// ------------------------- PANTALLA INICIAL -------------------------
class _Modulo {
  final IconData icono;
  final String titulo;
  final String detalle;
  const _Modulo(this.icono, this.titulo, this.detalle);
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  static const _modulos = [
    _Modulo(Icons.pets, 'Mascotas', 'Fichas y historial'),
    _Modulo(Icons.event_available, 'Citas', 'Agenda de servicios'),
    _Modulo(Icons.people_alt_outlined, 'Clientes', 'Dueños de mascotas'),
    _Modulo(Icons.badge_outlined, 'Empleados', 'Equipo de trabajo'),
    _Modulo(Icons.photo_camera_outlined, 'Corte con IA',
        'Vista previa del corte'),
    _Modulo(Icons.map_outlined, 'Locales', 'Sedes en el mapa'),
  ];

  int _indice = 0;

  void _abrir(_Modulo m) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ModuloPage(modulo: m)),
    );
  }

  Widget _cuerpo(BuildContext context) {
    if (_indice == 1) {
      return const Center(child: Text('Aquí irán tus citas'));
    }
    if (_indice == 2) return const PerfilView();

    final colores = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('¡Bienvenido a SoftPet!',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('¿Qué quieres hacer hoy?'),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final m in _modulos)
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _abrir(m),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: colores.primaryContainer,
                              child: Icon(m.icono,
                                  size: 30,
                                  color: colores.onPrimaryContainer),
                            ),
                            const SizedBox(height: 10),
                            Text(m.titulo,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(m.detalle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SoftPet'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      body: _cuerpo(context),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(
              icon: Icon(Icons.event_available), label: 'Citas'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

// ----------------------------- PERFIL -----------------------------
class PerfilView extends StatelessWidget {
  const PerfilView({super.key});

  Widget _dato(IconData icono, String etiqueta, String valor) {
    return ListTile(
      leading: Icon(icono),
      title: Text(etiqueta, style: const TextStyle(fontSize: 12)),
      subtitle: Text(valor,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Perfil?>(
      valueListenable: perfilActual,
      builder: (context, p, _) {
        if (p == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AvatarCircular(radio: 60),
                  const SizedBox(height: 16),
                  const Text(
                    'Aún no hay datos de perfil.\nRegistra un empleado para verlos aquí.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/registro'),
                    child: const Text('Ir al registro'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: AvatarCircular(fotoPath: p.fotoPath, radio: 64)),
            const SizedBox(height: 12),
            Text(p.nombre,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Center(child: Chip(label: Text(p.cargo))),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _dato(Icons.badge_outlined, 'Documento', p.documento),
                  const Divider(height: 1),
                  _dato(Icons.phone_outlined, 'Teléfono', p.telefono),
                  const Divider(height: 1),
                  _dato(Icons.email_outlined, 'Correo', p.correo),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ------------------- PANTALLA TEMPORAL DE CADA MÓDULO -------------------
class ModuloPage extends StatelessWidget {
  final _Modulo modulo;
  const ModuloPage({super.key, required this.modulo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(modulo.titulo)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(modulo.icono,
                size: 64, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text('${modulo.titulo}: pantalla pendiente de construir'),
          ],
        ),
      ),
    );
  }
}