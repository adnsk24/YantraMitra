import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../services/mechanic_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_styles.dart';
import '../utils/app_animations.dart';

/// A demo mechanic near Hadapsar, Pune.
class _DemoMechanic {
  final String nameEn;
  final String nameMr;
  final String phone;
  final String areaEn;
  final String areaMr;
  final double rating;
  final String dist;
  final List<String> tags;
  final LatLng location;

  const _DemoMechanic({
    required this.nameEn,
    required this.nameMr,
    required this.phone,
    required this.areaEn,
    required this.areaMr,
    required this.rating,
    required this.dist,
    required this.tags,
    required this.location,
  });

  String name(bool mr) => mr ? nameMr : nameEn;
  String area(bool mr) => mr ? areaMr : areaEn;
}

const _hadapsarCenter = LatLng(18.5089, 73.9260); // Hadapsar, Pune

const List<_DemoMechanic> _mechanics = [
  _DemoMechanic(
    nameEn: 'Rajesh Tractor Workshop',
    nameMr: 'राजेश ट्रॅक्टर वर्कशॉप',
    phone: '+919022270070',
    areaEn: 'Hadapsar, Pune',
    areaMr: 'हडपसर, पुणे',
    rating: 4.7,
    dist: '0.8 km',
    tags: ['Tractor', 'Diesel'],
    location: LatLng(18.5095, 73.9242),
  ),
  _DemoMechanic(
    nameEn: 'Patil Agri Service Centre',
    nameMr: 'पाटील अॅग्री सर्व्हिस सेंटर',
    phone: '+919011223344',
    areaEn: 'Hadapsar Market, Pune',
    areaMr: 'हडपसर मार्केट, पुणे',
    rating: 4.4,
    dist: '1.3 km',
    tags: ['General', 'Electric'],
    location: LatLng(18.5072, 73.9278),
  ),
  _DemoMechanic(
    nameEn: 'Mahindra Authorised Service',
    nameMr: 'महिंद्रा अधिकृत सेवा',
    phone: '+919988776655',
    areaEn: 'Sasane Nagar, Hadapsar',
    areaMr: 'ससाणे नगर, हडपसर',
    rating: 4.9,
    dist: '2.1 km',
    tags: ['Mahindra', 'Swaraj'],
    location: LatLng(18.5110, 73.9220),
  ),
  _DemoMechanic(
    nameEn: 'Shinde Hydraulic Works',
    nameMr: 'शिंदे हायड्रोलिक वर्क्स',
    phone: '+919876543210',
    areaEn: 'Phursungi, Near Hadapsar',
    areaMr: 'फुरसुंगी, हडपसरजवळ',
    rating: 4.2,
    dist: '3.5 km',
    tags: ['Hydraulic', 'PTO'],
    location: LatLng(18.5050, 73.9310),
  ),
];

class NearbyMechanicsScreen extends StatefulWidget {
  const NearbyMechanicsScreen({super.key});
  @override
  State<NearbyMechanicsScreen> createState() => _NearbyMechanicsScreenState();
}

class _NearbyMechanicsScreenState extends State<NearbyMechanicsScreen> {
  final MechanicService _mechanicService = MechanicService();
  final MapController _mapController = MapController();
  MechanicDetails _savedMechanic = MechanicService.demoDetails;
  bool _loading = true;
  int _selectedIndex = 0;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final d = await _mechanicService.getMechanicDetails();
    if (mounted) setState(() { _savedMechanic = d; _loading = false; });
  }

  Future<void> _call(String phone, bool isMr) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) { await launchUrl(uri); return; }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isMr ? 'फोन डायलर उघडता आला नाही.' : 'Unable to open dialer.')));
  }

  Future<void> _openMaps(LatLng loc, String name) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${loc.latitude},${loc.longitude}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _flyToMechanic(int index) {
    setState(() => _selectedIndex = index);
    if (_mapReady) {
      _mapController.move(_mechanics[index].location, 15.0);
    }
  }

  Future<void> _editMechanic(bool isMr) async {
    final nc = TextEditingController(text: _savedMechanic.name);
    final pc = TextEditingController(text: _savedMechanic.phone);
    final ac = TextEditingController(text: _savedMechanic.area);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(
            color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text(isMr ? 'माझा मेकॅनिक' : 'My Mechanic',
            style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          TextField(controller: nc, decoration: InputDecoration(labelText: isMr ? 'नाव' : 'Name')),
          const SizedBox(height: 12),
          TextField(controller: pc, keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: isMr ? 'फोन' : 'Phone')),
          const SizedBox(height: 12),
          TextField(controller: ac, decoration: InputDecoration(labelText: isMr ? 'भाग' : 'Area')),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx, false),
              child: Text(isMr ? 'रद्द' : 'Cancel'))),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text(isMr ? 'सेव्ह' : 'Save'))),
          ]),
        ]),
      ),
    );
    if (saved != true) return;
    await _mechanicService.saveMechanicDetails(MechanicDetails(
      name: nc.text.trim(), phone: pc.text.trim(), area: ac.text.trim()));
    await _loadSaved();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(isMr ? 'सेव्ह झाले' : 'Saved')));
  }

  @override
  Widget build(BuildContext context) {
    final isMr = context.watch<LanguageProvider>().isMarathi();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(isMr ? 'जवळचे मेकैनिक' : 'Nearby Mechanics',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 7, height: 7, decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.accent)),
                const SizedBox(width: 5),
                Text('Hadapsar, Pune', style: GoogleFonts.inter(
                  fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ]),
            ),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(0), children: [
        // ─── Interactive Map ──────────────────────────────────────────────
        FadeSlideIn(child: Container(
          height: 240,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
            boxShadow: AppStyles.softShadow),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _hadapsarCenter,
                initialZoom: 14.0,
                onMapReady: () => setState(() => _mapReady = true),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.yantramitra.ai',
                ),
                MarkerLayer(markers: [
                  // Your location dot
                  Marker(
                    point: _hadapsarCenter,
                    width: 24, height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 8)]),
                    ),
                  ),
                  // Mechanic pins
                  ..._mechanics.asMap().entries.map((e) {
                    final isSelected = e.key == _selectedIndex;
                    return Marker(
                      point: e.value.location,
                      width: isSelected ? 44 : 36,
                      height: isSelected ? 44 : 36,
                      child: GestureDetector(
                        onTap: () => _flyToMechanic(e.key),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? AppColors.severityOrange : AppColors.surface,
                            border: Border.all(
                              color: isSelected ? AppColors.severityOrange : AppColors.primary,
                              width: 2.5),
                            boxShadow: [BoxShadow(
                              color: (isSelected ? AppColors.severityOrange : AppColors.primary)
                                .withValues(alpha: 0.35),
                              blurRadius: 10)]),
                          child: Icon(Icons.build_rounded,
                            size: isSelected ? 20 : 16,
                            color: isSelected ? Colors.white : AppColors.primary),
                        ),
                      ),
                    );
                  }),
                ]),
              ],
            ),
          ),
        )),

        // ─── My Mechanic Card ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: FadeSlideIn(delay: const Duration(milliseconds: 80),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: AppStyles.premiumCard(color: AppColors.primarySurface),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.star_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(isMr ? 'माझा मेकॅनिक' : 'My Mechanic',
                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _editMechanic(isMr),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8)),
                      child: Text(isMr ? 'बदला' : 'Edit', style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)))),
                ]),
                const SizedBox(height: 12),
                if (_loading)
                  const LinearProgressIndicator(minHeight: 2)
                else ...[
                  Text(_savedMechanic.name, style: GoogleFonts.inter(
                    fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${_savedMechanic.area} • ${_savedMechanic.phone}',
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.textTertiary)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: FilledButton.icon(
                      onPressed: () => _call(_savedMechanic.phone, isMr),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: Text(isMr ? 'कॉल करा' : 'Call Now'))),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => _openMaps(_hadapsarCenter, _savedMechanic.name),
                      icon: const Icon(Icons.map_rounded, size: 16),
                      label: Text(isMr ? 'नकाशा' : 'Maps')),
                  ]),
                ],
              ]),
            ),
          ),
        ),

        // ─── Demo Mechanics List ──────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(isMr ? 'हडपसर, पुणे जवळचे मेकॅनिक्स' : 'Mechanics Near Hadapsar, Pune',
            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        ..._mechanics.asMap().entries.map((e) {
          final i = e.key;
          final m = e.value;
          final isSelected = _selectedIndex == i;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 160 + i * 80),
              child: PressableScale(
                onTap: () => _flyToMechanic(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primarySurface : AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.borderLight,
                      width: isSelected ? 1.5 : 1),
                    boxShadow: AppStyles.softShadow),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.build_circle_rounded, size: 20,
                          color: isSelected ? Colors.white : AppColors.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.name(isMr), style: GoogleFonts.inter(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(m.area(isMr), style: GoogleFonts.inter(
                          fontSize: 12, color: AppColors.textTertiary)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8)),
                        child: Text(m.dist, style: GoogleFonts.inter(
                          fontSize: 11, fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary))),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.star_rounded, size: 16, color: AppColors.accentAmber),
                      const SizedBox(width: 4),
                      Text('${m.rating}', style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 12),
                      ...m.tags.map((t) => Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(6)),
                          child: Text(t, style: GoogleFonts.inter(
                            fontSize: 11, fontWeight: FontWeight.w500,
                            color: AppColors.textTertiary))))),
                      const Spacer(),
                      Row(children: [
                        GestureDetector(
                          onTap: () => _openMaps(m.location, m.name(isMr)),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.directions_rounded, size: 16,
                              color: AppColors.primary))),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _call(m.phone, isMr),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10)),
                            child: const Icon(Icons.call_rounded, size: 16,
                              color: Colors.white))),
                      ]),
                    ]),
                  ]),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 20),
      ]),
    );
  }
}
