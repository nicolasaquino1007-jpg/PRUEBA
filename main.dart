import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GodFinderApp());
}

const ink = Color(0xFF090710);
const surface = Color(0xFF15111F);
const surface2 = Color(0xFF21182E);
const violet = Color(0xFF9B5CFF);
const lilac = Color(0xFFD4B8FF);
const muted = Color(0xFFAAA1B8);
const green = Color(0xFF71E0B1);
const apiBase = 'https://api.mineseedfinder.com';

class GodFinderApp extends StatelessWidget {
  const GodFinderApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GOD FINDER', debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark, scaffoldBackgroundColor: ink,
      colorScheme: ColorScheme.fromSeed(seedColor: violet, brightness: Brightness.dark, surface: surface),
      useMaterial3: true,
      snackBarTheme: SnackBarThemeData(backgroundColor: surface2, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: surface2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
    ),
    home: const AppShell(),
  );
}

class StructureResult {
  final String name;
  final int x, z;
  final double distance;
  const StructureResult({required this.name, required this.x, required this.z, required this.distance});
  factory StructureResult.fromJson(Map<String, dynamic> j) => StructureResult(
    name: (j['name'] ?? 'Estructura').toString(),
    x: (j['x'] as num).round(), z: (j['z'] as num).round(),
    distance: (j['distance'] as num?)?.toDouble() ?? 0,
  );
  String get displayName {
    const names = {
      'village':'Aldea', 'desert_pyramid':'Templo del desierto',
      'jungle_temple':'Templo de jungla', 'swamp_hut':'Cabaña de bruja',
      'igloo':'Iglú', 'ocean_ruin':'Ruinas oceánicas', 'shipwreck':'Naufragio',
      'ocean_monument':'Monumento oceánico', 'woodland_mansion':'Mansión',
      'pillager_outpost':'Puesto de saqueadores', 'ruined_portal':'Portal en ruinas',
      'ruined_portal_nether':'Portal en ruinas (Nether)', 'ancient_city':'Ciudad antigua',
      'buried_treasure':'Tesoro enterrado', 'mineshaft':'Mina abandonada',
      'trail_ruins':'Ruinas del sendero', 'trial_chambers':'Cámaras de pruebas',
      'abandoned_camp':'Campamento abandonado',
    };
    return names[name.toLowerCase()] ?? name.replaceAll('_', ' ');
  }
}

class SeedApi {
  static const structureTypes = <String, int>{
    'Templo del desierto': 1, 'Templo de jungla': 2, 'Cabaña de bruja': 3,
    'Iglú': 4, 'Aldea': 5, 'Ruinas oceánicas': 6, 'Naufragio': 7,
    'Monumento oceánico': 8, 'Mansión': 9, 'Puesto de saqueadores': 10,
    'Portal en ruinas': 11, 'Portal del Nether': 12, 'Ciudad antigua': 13,
    'Tesoro enterrado': 14, 'Mina abandonada': 15, 'Ruinas del sendero': 23,
    'Cámaras de pruebas': 24,
  };

  static Future<List<StructureResult>> find({
    required int seed, required String version, required int radius,
    required List<int> types, int x = 0, int z = 0,
  }) async {
    final uri = Uri.parse('$apiBase/GetStructures').replace(queryParameters: {
      'seed': '$seed', 'x': '$x', 'z': '$z', 'radius': '$radius',
      'max': '100', 'types': types.join(','), 'mc': 'bedrock', 'version': version,
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      String reason = 'El servicio respondió con código ${response.statusCode}.';
      try { reason = (jsonDecode(response.body)['error'] ?? reason).toString(); } catch (_) {}
      throw Exception(reason);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final rows = (body['results'] as List? ?? []);
    return rows.map((e) => StructureResult.fromJson(e as Map<String, dynamic>)).toList()
      ..sort((a,b) => a.distance.compareTo(b.distance));
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}
class _AppShellState extends State<AppShell> {
  int tab = 0;
  String profile = 'Exploración';
  final profiles = const ['Exploración', 'Minería', 'PvP', 'Supervivencia', 'Nether', 'End'];
  @override
  void initState() { super.initState(); _loadProfile(); }
  Future<void> _loadProfile() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => profile = p.getString('active_profile') ?? 'Exploración');
  }
  Future<void> _setProfile(String v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('active_profile', v);
    if (mounted) setState(() => profile = v);
  }
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(profile: profile, onNavigate: (v) => setState(() => tab = v)),
      const MapPage(),
      SearchPage(),
      const MineralsPage(),
      MorePage(profile: profile, profiles: profiles, onProfile: _setProfile),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 70, backgroundColor: const Color(0xFF100C17),
        indicatorColor: violet.withOpacity(.20), selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map_rounded), label: 'Mapa'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Buscar'),
          NavigationDestination(icon: Icon(Icons.diamond_outlined), selectedIcon: Icon(Icons.diamond_rounded), label: 'Minerales'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Más'),
        ],
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 44});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .28),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFB77BFF), Color(0xFF7134D9), Color(0xFF3B1B70)]),
      boxShadow: [BoxShadow(color: violet.withOpacity(.28), blurRadius: 18, offset: const Offset(0, 5))],
      border: Border.all(color: lilac.withOpacity(.35)),
    ),
    child: Center(child: Text('GF', style: TextStyle(fontSize: size * .39, letterSpacing: -1.7, fontWeight: FontWeight.w900, color: Colors.white))),
  );
}

class Header extends StatelessWidget {
  final String kicker, title;
  const Header({super.key, required this.kicker, required this.title});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(kicker.toUpperCase(), style: const TextStyle(color: lilac, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4), Text(title, style: const TextStyle(fontSize: 27, letterSpacing: -.8, fontWeight: FontWeight.w900)),
      ])),
      const BrandMark(size: 46),
    ]),
  );
}

class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.white.withOpacity(.065))),
    child: child,
  );
}

class HomePage extends StatelessWidget {
  final String profile;
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.profile, required this.onNavigate});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
    const Header(kicker: 'Exploración inteligente', title: 'GOD FINDER'),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF38205A), Color(0xFF1B122A), Color(0xFF130F1D)]), border: Border.all(color: violet.withOpacity(.35))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: green.withOpacity(.12), borderRadius: BorderRadius.circular(20)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, color: green, size: 7), SizedBox(width: 6), Text('MOTOR DE ESTRUCTURAS ONLINE', style: TextStyle(color: green, fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w800))])),
        const SizedBox(height: 22),
        const Text('Explora más.\nEncuentra todo.', style: TextStyle(fontSize: 29, height: 1.08, letterSpacing: -.8, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        const Text('Herramientas para descubrir estructuras en mundos Minecraft Bedrock.', style: TextStyle(color: Color(0xFFD0C5DF), height: 1.4, fontSize: 13)),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: () => onNavigate(2), style: FilledButton.styleFrom(backgroundColor: violet, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), icon: const Icon(Icons.travel_explore, size: 18), label: const Text('BUSCAR ESTRUCTURAS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .5))),
      ]),
    )),
    const SizedBox(height: 24),
    const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: Text('ACCESO RÁPIDO', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w900))),
    const SizedBox(height: 12),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: 1.25, children: [
      _QuickTile(icon: Icons.account_tree_rounded, title: 'Estructuras', subtitle: 'Resultados por semilla', onTap: () => onNavigate(2)),
      _QuickTile(icon: Icons.map_rounded, title: 'Mapa', subtitle: 'Vista de coordenadas', onTap: () => onNavigate(1)),
      _QuickTile(icon: Icons.diamond_rounded, title: 'Minerales', subtitle: 'Catálogo de recursos', onTap: () => onNavigate(3)),
      _QuickTile(icon: Icons.tune_rounded, title: 'Perfil activo', subtitle: profile, onTap: () => onNavigate(4)),
    ])),
    const SizedBox(height: 18),
    const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SurfaceCard(child: Row(children: [Icon(Icons.verified_user_outlined, color: lilac), SizedBox(width: 10), Expanded(child: Text('Los resultados de estructuras se consultan en un servicio externo. No compartas información privada.', style: TextStyle(color: muted, fontSize: 11, height: 1.4)))]))),
  ]);
}

class _QuickTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  const _QuickTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(color: surface, borderRadius: BorderRadius.circular(19), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(19), child: Container(
    padding: const EdgeInsets.all(14), decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: Colors.white.withOpacity(.06))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Container(width: 37, height: 37, decoration: BoxDecoration(color: violet.withOpacity(.15), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: lilac, size: 20)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: muted, fontSize: 10))]),
    ]),
  )));
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}
class _SearchPageState extends State<SearchPage> {
  final seedController = TextEditingController();
  String version = '1.21-1.21.40';
  int radius = 250;
  bool loading = false;
  String? error;
  List<StructureResult> results = [];
  final selected = <int>{1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,23,24};
  final labels = SeedApi.structureTypes.entries.toList();
  @override
  void dispose() { seedController.dispose(); super.dispose(); }
  Future<void> search() async {
    final seed = int.tryParse(seedController.text.trim());
    if (seed == null) { setState(() => error = 'Introduce una semilla numérica válida.'); return; }
    if (selected.isEmpty) { setState(() => error = 'Selecciona al menos una estructura.'); return; }
    setState(() { loading = true; error = null; results = []; });
    try {
      final found = await SeedApi.find(seed: seed, version: version, radius: radius, types: selected.toList()..sort());
      if (!mounted) return;
      setState(() => results = found);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
    const Header(kicker: 'Bedrock · búsqueda real', title: 'Estructuras'),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _Label('SEMILLA DEL MUNDO'),
      const SizedBox(height: 8),
      TextField(controller: seedController, keyboardType: const TextInputType.numberWithOptions(signed: true), decoration: const InputDecoration(hintText: 'Ej. -123456789', prefixIcon: Icon(Icons.tag_rounded))),
      const SizedBox(height: 16),
      const _Label('PERFIL DE VERSIÓN BEDROCK'),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: version, decoration: const InputDecoration(prefixIcon: Icon(Icons.verified_outlined)), items: const [
        DropdownMenuItem(value: '1.21-1.21.40', child: Text('1.21 – 1.21.40')),
        DropdownMenuItem(value: '1.21.50', child: Text('1.21.50')),
        DropdownMenuItem(value: '1.21.60-26.23', child: Text('1.21.60 – 26.23')),
        DropdownMenuItem(value: '1.20-1.20.81', child: Text('1.20 – 1.20.81')),
        DropdownMenuItem(value: '1.19-1.19.80', child: Text('1.19 – 1.19.80')),
        DropdownMenuItem(value: '1.18-1.18.32', child: Text('1.18 – 1.18.32')),
      ], onChanged: (v) { if (v != null) setState(() => version = v); }),
      const SizedBox(height: 16),
      Row(children: [const _Label('RADIO DE BÚSQUEDA'), const Spacer(), Text('$radius chunks', style: const TextStyle(color: lilac, fontWeight: FontWeight.w800, fontSize: 11))]),
      Slider(value: radius.toDouble(), min: 50, max: 500, divisions: 9, activeColor: violet, onChanged: (v) => setState(() => radius = v.round())),
      const SizedBox(height: 8),
      const _Label('TIPOS DE ESTRUCTURA'),
      const SizedBox(height: 8),
      Wrap(spacing: 7, runSpacing: 2, children: labels.map((e) => FilterChip(
        label: Text(e.key, style: const TextStyle(fontSize: 10)), selected: selected.contains(e.value),
        onSelected: (v) => setState(() { v ? selected.add(e.value) : selected.remove(e.value); }),
        selectedColor: violet.withOpacity(.28), checkmarkColor: lilac, side: BorderSide(color: selected.contains(e.value) ? violet : Colors.white12),
      )).toList()),
      const SizedBox(height: 16),
      SizedBox(width: double.infinity, child: FilledButton.icon(
        onPressed: loading ? null : search,
        style: FilledButton.styleFrom(backgroundColor: violet, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        icon: loading ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.manage_search_rounded),
        label: Text(loading ? 'BUSCANDO...' : 'BUSCAR ESTRUCTURAS', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .6)),
      )),
    ]))),
    if (error != null) Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: SurfaceCard(child: Row(children: [const Icon(Icons.error_outline, color: Color(0xFFFF9A9A)), const SizedBox(width: 9), Expanded(child: Text(error!, style: const TextStyle(color: Color(0xFFFFBDBD), fontSize: 11)))]))),
    if (results.isNotEmpty) ...[
      Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 10), child: Row(children: [const Text('RESULTADOS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)), const Spacer(), Text('${results.length} encontrados', style: const TextStyle(color: lilac, fontSize: 11))])),
      ...results.map((r) => Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 8), child: SurfaceCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(children: [
        Container(width: 37, height: 37, decoration: BoxDecoration(color: violet.withOpacity(.15), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.location_on_rounded, color: lilac)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.displayName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)), Text('X: ${r.x}  ·  Z: ${r.z}', style: const TextStyle(color: muted, fontSize: 10))])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('${(r.distance * 16).round()} bloques', style: const TextStyle(color: lilac, fontWeight: FontWeight.w800, fontSize: 10)), Text('${r.distance.toStringAsFixed(1)} chunks', style: const TextStyle(color: muted, fontSize: 9))]),
      ])))),
    ] else if (!loading && error == null) const Padding(padding: EdgeInsets.fromLTRB(20, 14, 20, 0), child: SurfaceCard(child: Text('Introduce tu semilla, selecciona estructuras y pulsa buscar. Los resultados aparecerán aquí ordenados por distancia.', style: TextStyle(color: muted, fontSize: 11, height: 1.45)))),
    const Padding(padding: EdgeInsets.fromLTRB(20, 12, 20, 0), child: Text('El motor externo documenta 18 tipos de estructuras compatibles. Bastiones, fortalezas del Nether, ciudades del End y vetas de minerales todavía no están disponibles en esta búsqueda.', style: TextStyle(color: muted, fontSize: 10, height: 1.4))),
  ]);
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(color: lilac, fontSize: 10, letterSpacing: 1.35, fontWeight: FontWeight.w900));
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
    const Header(kicker: 'Cartografía del mundo', title: 'Mapa'),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SurfaceCard(child: Column(children: [
      Container(height: 330, width: double.infinity, decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [Color(0xFF1B1930), Color(0xFF111522)])), child: CustomPaint(painter: _GridPainter(), child: const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.map_outlined, color: lilac, size: 48), SizedBox(height: 12), Text('MAPA GEOGRÁFICO', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4)), SizedBox(height: 6), Padding(padding: EdgeInsets.symmetric(horizontal: 28), child: Text('La vista de biomas se integrará con el motor de mapas. Por ahora puedes consultar coordenadas de estructuras en Buscar.', textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 11, height: 1.4)))])))),
      const SizedBox(height: 12),
      const Row(children: [Icon(Icons.layers_outlined, color: lilac, size: 18), SizedBox(width: 8), Expanded(child: Text('Overworld · Nether · End', style: TextStyle(color: muted, fontSize: 11))), Text('EN DESARROLLO', style: TextStyle(color: lilac, fontSize: 9, fontWeight: FontWeight.w900))]),
    ]))),
  ]);
}
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF9B7BC4).withOpacity(.12)..strokeWidth = 1;
    for (double x=0; x<size.width; x+=28) { canvas.drawLine(Offset(x,0), Offset(x,size.height), p); }
    for (double y=0; y<size.height; y+=28) { canvas.drawLine(Offset(0,y), Offset(size.width,y), p); }
    final c=Offset(size.width/2,size.height/2);
    final ring=Paint()..color=violet.withOpacity(.2)..style=PaintingStyle.stroke;
    canvas.drawCircle(c,60,ring); canvas.drawCircle(c,115,ring);
    canvas.drawCircle(c,4,Paint()..color=violet);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class MineralsPage extends StatelessWidget {
  const MineralsPage({super.key});
  @override
  Widget build(BuildContext context) {
    const items = [('Diamante','Overworld'),('Esmeralda','Montañas'),('Hierro','Overworld'),('Oro','Overworld / Nether'),('Cobre','Overworld'),('Carbón','Overworld'),('Redstone','Overworld'),('Lapislázuli','Overworld'),('Cuarzo','Nether'),('Escombros ancestrales','Nether')];
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      const Header(kicker: 'Recursos y capas', title: 'Minerales'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Catálogo de minerales', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5), const Text('Guía de recursos. Las coordenadas exactas dependen de la versión y aún no se calculan desde la semilla.', style: TextStyle(color: muted, fontSize: 11, height: 1.4)),
        const SizedBox(height: 14),
        ...items.map((o) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: violet.withOpacity(.14), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.diamond_outlined, color: lilac, size: 18)),
          const SizedBox(width: 10), Expanded(child: Text(o.$1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))), Text(o.$2, style: const TextStyle(color: muted, fontSize: 9)),
        ]))),
      ]))),
    ]);
  }
}

class MorePage extends StatelessWidget {
  final String profile;
  final List<String> profiles;
  final ValueChanged<String> onProfile;
  const MorePage({super.key, required this.profile, required this.profiles, required this.onProfile});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 24), children: [
    const Header(kicker: 'Preferencias y conexión', title: 'Más opciones'),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: SurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const BrandMark(size: 48), const SizedBox(width: 12), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('GOD FINDER', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), Text('Exploración Bedrock', style: TextStyle(color: muted, fontSize: 10))])), const Text('v0.3.0', style: TextStyle(color: muted, fontSize: 10))]),
      const SizedBox(height: 18), const _Label('PERFIL ACTIVO'), const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: profile, decoration: const InputDecoration(prefixIcon: Icon(Icons.tune_rounded)), items: profiles.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(), onChanged: (v) { if(v!=null) onProfile(v); }),
      const SizedBox(height: 14), const Divider(color: Colors.white10),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.link_rounded, color: lilac), title: const Text('GOD LINK', style: TextStyle(fontWeight: FontWeight.w800)), subtitle: const Text('Integración pendiente', style: TextStyle(color: muted, fontSize: 10)), trailing: const Icon(Icons.chevron_right, color: muted), onTap: ()=>showModalBottomSheet(context:context,backgroundColor:surface,builder:(_)=>const _LinkSheet())),
      const Divider(color: Colors.white10),
      const Text('Privacidad', style: TextStyle(fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      const Text('La búsqueda envía la semilla y los parámetros elegidos al servicio MineSeedFinder para calcular estructuras. No introduzcas datos personales.', style: TextStyle(color: muted, fontSize: 10, height: 1.45)),
    ]))),
    const Padding(padding: EdgeInsets.fromLTRB(20, 14, 20, 0), child: Text('GOD FINDER es un proyecto independiente y no está afiliado a Mojang ni Microsoft.', style: TextStyle(color: muted, fontSize: 10))),
  ]);
}
class _LinkSheet extends StatelessWidget {
  const _LinkSheet({super.key});
  @override
  Widget build(BuildContext context)=>SafeArea(child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const BrandMark(size:56), const SizedBox(height:12), const Text('GOD LINK',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
    const SizedBox(height:8), const Text('La conexión por código se añadirá cuando GOD UI disponga de un mecanismo real para comunicarse con la aplicación. Un Resource Pack por sí solo no puede recibir órdenes externas.',textAlign:TextAlign.center,style:TextStyle(color:muted,fontSize:12,height:1.45)),
    const SizedBox(height:18), OutlinedButton(onPressed:()=>Navigator.pop(context),child:const Text('ENTENDIDO')),
  ])));
}
