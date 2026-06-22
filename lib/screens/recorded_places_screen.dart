// screens/recorded_places_screen.dart
// Shows all saved location points with their QR codes + share options

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../models/location_point.dart';
import '../services/storage_service.dart';

class RecordedPlacesScreen extends StatefulWidget {
  const RecordedPlacesScreen({super.key});

  @override
  State<RecordedPlacesScreen> createState() => _RecordedPlacesScreenState();
}

class _RecordedPlacesScreenState extends State<RecordedPlacesScreen> {
  List<LocationPoint> _points = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final pts = await StorageService().loadPoints();
    if (mounted) setState(() { _points = pts; _loading = false; });
  }

  Future<void> _deletePoint(LocationPoint point) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0D1B2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Place?', style: TextStyle(color: Colors.white)),
        content: Text('Remove "${point.name}" permanently?',
            style: const TextStyle(color: Colors.white60)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await StorageService().deletePoint(point.id);
      _loadPoints();
    }
  }

  void _viewQr(LocationPoint point) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _QrBottomSheet(point: point),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Recorded Places',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFBB4DFF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBB4DFF).withOpacity(0.4)),
            ),
            child: Text(
              '${_points.length} places',
              style: const TextStyle(
                  color: Color(0xFFBB4DFF), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00C2CB)))
          : _points.isEmpty
              ? _buildEmptyState()
              : _buildPlacesList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: const Color(0xFFBB4DFF).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.place_outlined, size: 44, color: Color(0xFFBB4DFF)),
          ),
          const SizedBox(height: 20),
          const Text('No places recorded yet',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('Use "Record Track" to save your first location',
              style: TextStyle(color: Colors.white38, fontSize: 14),
              textAlign: TextAlign.center),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/record');
            },
            icon: const Icon(Icons.add),
            label: const Text('Record Track'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0066FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlacesList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _points.length,
      itemBuilder: (ctx, i) {
        final point = _points[i];
        return _PlaceCard(
          point: point,
          index: i,
          onViewQr: () => _viewQr(point),
          onDelete: () => _deletePoint(point),
        );
      },
    );
  }
}

// ── Place card ────────────────────────────────────────────────────────────
class _PlaceCard extends StatelessWidget {
  final LocationPoint point;
  final int index;
  final VoidCallback onViewQr;
  final VoidCallback onDelete;

  const _PlaceCard({
    required this.point,
    required this.index,
    required this.onViewQr,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final qrData = 'indoor_nav:${point.id}';
    final colors = [
      const Color(0xFF0066FF),
      const Color(0xFF00B96B),
      const Color(0xFFBB4DFF),
      const Color(0xFFFF6B35),
      const Color(0xFF00C2CB),
    ];
    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // QR thumbnail (tappable)
            GestureDetector(
              onTap: onViewQr,
              child: Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          point.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _InfoChip(
                      icon: Icons.straighten,
                      label: '${point.totalDistance.toStringAsFixed(1)} m'),
                  const SizedBox(height: 4),
                  _InfoChip(
                      icon: Icons.route,
                      label: '${point.steps.length} steps recorded'),
                  const SizedBox(height: 4),
                  _InfoChip(
                      icon: Icons.access_time,
                      label: _formatDate(point.createdAt)),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Action buttons column
            Column(
              children: [
                _ActionBtn(
                  icon: Icons.qr_code,
                  color: color,
                  onTap: onViewQr,
                  tooltip: 'View QR',
                ),
                const SizedBox(height: 8),
                _ActionBtn(
                  icon: Icons.delete_outline,
                  color: Colors.redAccent,
                  onTap: onDelete,
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month]} ${dt.day}, ${dt.year}';
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white38),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;
  const _ActionBtn({required this.icon, required this.color, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

// ── QR Bottom Sheet ────────────────────────────────────────────────────────
class _QrBottomSheet extends StatefulWidget {
  final LocationPoint point;
  const _QrBottomSheet({required this.point});

  @override
  State<_QrBottomSheet> createState() => _QrBottomSheetState();
}

class _QrBottomSheetState extends State<_QrBottomSheet> {
  final GlobalKey _qrKey = GlobalKey();
  bool _sharing = false;

  Future<void> _shareQr() async {
    setState(() => _sharing = true);
    try {
      // Capture QR widget as image bytes
      final boundary = _qrKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      // Save to temp file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/qr_${widget.point.name}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      // Share via share_plus
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Navigate to "${widget.point.name}" with Indoor Navigator',
        subject: widget.point.name,
      );
    } catch (e) {
      // Fallback: copy to clipboard
      final qrData = 'indoor_nav:${widget.point.id}';
      await Clipboard.setData(ClipboardData(text: qrData));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copied QR ID to clipboard'),
            backgroundColor: Color(0xFF00B96B),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final qrData = 'indoor_nav:${widget.point.id}';

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D1B2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 20, 24, MediaQuery.of(context).padding.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Location name
          Text(
            widget.point.name,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.point.totalDistance.toStringAsFixed(1)} m  ·  ${widget.point.steps.length} steps',
            style: const TextStyle(color: Colors.white38, fontSize: 13),
          ),
          const SizedBox(height: 28),

          // QR Code (wrapped for capture)
          RepaintBoundary(
            key: _qrKey,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBB4DFF).withOpacity(0.25),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF0A0E1A),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF0A0E1A),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.point.name,
                    style: const TextStyle(
                        color: Color(0xFF0A0E1A),
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  const Text('Indoor Navigator',
                      style: TextStyle(color: Colors.black38, fontSize: 11)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Share buttons row
          Row(
            children: [
              // Share QR image
              Expanded(
                child: _ShareButton(
                  icon: Icons.share,
                  label: 'Share QR',
                  color: const Color(0xFFBB4DFF),
                  loading: _sharing,
                  onTap: _shareQr,
                ),
              ),
              const SizedBox(width: 12),
              // Copy ID
              Expanded(
                child: _ShareButton(
                  icon: Icons.copy,
                  label: 'Copy ID',
                  color: const Color(0xFF00C2CB),
                  loading: false,
                  onTap: () async {
                    await Clipboard.setData(
                        ClipboardData(text: qrData));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('QR ID copied to clipboard'),
                          backgroundColor: Color(0xFF00C2CB),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Navigate to this place button
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/live');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00B96B), Color(0xFF00D68F)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.near_me, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Navigate Here',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool loading;
  final VoidCallback onTap;

  const _ShareButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.loading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: loading
            ? Center(
                child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: color)))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 8),
                  Text(label,
                      style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ],
              ),
      ),
    );
  }
}
