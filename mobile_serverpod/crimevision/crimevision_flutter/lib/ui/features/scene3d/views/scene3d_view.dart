import 'dart:math' as math;

import 'package:crimevision_client/crimevision_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import '../../../core/theme/forensic_theme.dart';
import '../../../core/widgets/forensic_widgets.dart';
import '../../workspace/view_models/workspace_view_model.dart';

/// Interactive 3D Crime Scene Reconstruction viewer with touch orbit, presets, and a11y table.
class Scene3dView extends StatefulWidget {
  const Scene3dView({super.key, required this.viewModel});

  final WorkspaceViewModel viewModel;

  @override
  State<Scene3dView> createState() => _Scene3dViewState();
}

class _Scene3dViewState extends State<Scene3dView> {
  double _yaw = 0.65;
  double _pitch = 0.55;
  double _zoom = 1.0;
  String _preset = 'iso';

  void _applyPreset(String preset) {
    setState(() {
      _preset = preset;
      switch (preset) {
        case 'top':
          _yaw = 0.0;
          _pitch = 1.48;
          _zoom = 1.05;
        case 'front':
          _yaw = 0.0;
          _pitch = 0.28;
          _zoom = 1.1;
        default:
          _yaw = 0.65;
          _pitch = 0.55;
          _zoom = 1.0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.viewModel.bundle?.fusion?.scene3d;
    final colors = context.forensicColors;

    if (scene == null) {
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: const EmptyStateCard(
                icon: Icons.view_in_ar_outlined,
                title: 'No 3D Scene Layout Yet',
                subtitle:
                    'Run Forensic Reconstruction on visual evidence to project detected subjects, weapons, and suspect trajectories into 3D space.',
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxReadableWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ForensicSectionCard(
                  title: '3D Crime Scene (${scene.sceneEnvironment})',
                  icon: Icons.view_in_ar_rounded,
                  iconColor: colors.accentCyan,
                  trailing: Text(
                    '${scene.entities.length} entities',
                    style: ForensicTheme.mono(
                      context,
                      fontSize: 12,
                      color: colors.textSecondary,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ChoiceChip(
                            label: const Text('Iso'),
                            selected: _preset == 'iso',
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onSelected: (_) => _applyPreset('iso'),
                          ),
                          ChoiceChip(
                            label: const Text('Top'),
                            selected: _preset == 'top',
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onSelected: (_) => _applyPreset('top'),
                          ),
                          ChoiceChip(
                            label: const Text('Front'),
                            selected: _preset == 'front',
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onSelected: (_) => _applyPreset('front'),
                          ),
                          IconButton(
                            tooltip: 'Zoom out',
                            onPressed: () => setState(
                              () => _zoom = (_zoom - 0.15).clamp(0.55, 2.2),
                            ),
                            icon: const Icon(Icons.zoom_out_rounded),
                          ),
                          IconButton(
                            tooltip: 'Zoom in',
                            onPressed: () => setState(
                              () => _zoom = (_zoom + 0.15).clamp(0.55, 2.2),
                            ),
                            icon: const Icon(Icons.zoom_in_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Semantics(
                        label:
                            'Interactive 3D crime scene viewport showing ${scene.entities.length} detected entities and ${scene.motionTrajectory.length} motion trajectory points. Drag to orbit or use the spatial list below.',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 320,
                            decoration: BoxDecoration(
                              color: const Color(0xFF070B14),
                              border: Border.all(color: colors.borderSubtle),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: GestureDetector(
                              onPanUpdate: (details) {
                                setState(() {
                                  _preset = 'custom';
                                  _yaw += details.delta.dx * 0.01;
                                  _pitch = (_pitch + details.delta.dy * 0.01)
                                      .clamp(0.12, 1.5);
                                });
                              },
                              child: CustomPaint(
                                painter: _Scene3dPainter(
                                  scene: scene,
                                  yaw: _yaw,
                                  pitch: _pitch,
                                  zoom: _zoom,
                                ),
                                size: Size.infinite,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Drag to orbit · Use Iso/Top/Front or +/- buttons to inspect scene layout',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ForensicSectionCard(
                  title: 'Spatial Entity Coordinates',
                  icon: Icons.pin_drop_outlined,
                  iconColor: colors.brandPrimary,
                  child: scene.entities.isEmpty
                      ? Text(
                          'No spatial entities detected.',
                          style: Theme.of(context).textTheme.bodySmall,
                        )
                      : Column(
                          children: scene.entities.map((ent) {
                            final isWeapon =
                                ent.category.toLowerCase() == 'weapon';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(
                                    isWeapon
                                        ? Icons.gpp_maybe_rounded
                                        : Icons.person_pin_circle_outlined,
                                    size: 18,
                                    color: isWeapon
                                        ? colors.dangerRed
                                        : colors.accentCyan,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      '${ent.label} (${ent.category})',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                  ),
                                  Text(
                                    '(${ent.x.toStringAsFixed(1)}, ${ent.y.toStringAsFixed(1)}, ${ent.z.toStringAsFixed(1)})',
                                    style: ForensicTheme.mono(
                                      context,
                                      fontSize: 12,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Scene3dPainter extends CustomPainter {
  _Scene3dPainter({
    required this.scene,
    required this.yaw,
    required this.pitch,
    required this.zoom,
  });

  final Scene3dDto scene;
  final double yaw;
  final double pitch;
  final double zoom;

  Offset? _project(vm.Vector3 world, Size size) {
    final rotY = vm.Matrix4.rotationY(yaw);
    final rotX = vm.Matrix4.rotationX(-pitch);
    final v = rotX.transformed3(rotY.transformed3(world));

    final distance = 15.0 / zoom;
    final z = v.z - distance;
    if (z > -0.5) return null;

    final scale = (size.height * 0.85) / -z;
    return Offset(
      size.width / 2 + v.x * scale,
      size.height / 2 - v.y * scale,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1.0;

    final axisGridPaint = Paint()
      ..color = const Color(0xFF3B82F6).withValues(alpha: 0.4)
      ..strokeWidth = 1.2;

    // 1. Floor grid (-6..6)
    for (var i = -6; i <= 6; i++) {
      final p1 = _project(vm.Vector3(i.toDouble(), 0, -5), size);
      final p2 = _project(vm.Vector3(i.toDouble(), 0, 5), size);
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, i == 0 ? axisGridPaint : gridPaint);
      }
    }
    for (var j = -5; j <= 5; j++) {
      final p1 = _project(vm.Vector3(-6, 0, j.toDouble()), size);
      final p2 = _project(vm.Vector3(6, 0, j.toDouble()), size);
      if (p1 != null && p2 != null) {
        canvas.drawLine(p1, p2, j == 0 ? axisGridPaint : gridPaint);
      }
    }

    // 2. Suspect motion trajectory
    final trajPaint = Paint()
      ..color = const Color(0xFFF59E0B)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;
    final pts = <Offset>[];
    for (final pt in scene.motionTrajectory) {
      final projected = _project(vm.Vector3(pt.x, pt.y, pt.z), size);
      if (projected != null) pts.add(projected);
    }
    if (pts.length >= 2) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, trajPaint);
    }

    // 3. 3D bounding pillars & markers for detected entities
    for (final ent in scene.entities) {
      final isHuman = ent.category.toLowerCase() == 'human';
      final isWeapon = ent.category.toLowerCase() == 'weapon';
      final color = isWeapon
          ? const Color(0xFFEF4444)
          : (isHuman ? const Color(0xFF06B6D4) : const Color(0xFF94A3B8));

      final base = _project(vm.Vector3(ent.x, 0, ent.z), size);
      final top = _project(vm.Vector3(ent.x, ent.height, ent.z), size);
      if (base == null || top == null) continue;

      final pillarPaint = Paint()
        ..color = color
        ..strokeWidth = math.max(3.0, 5.0 * zoom)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(base, top, pillarPaint);

      canvas.drawCircle(
        top,
        isWeapon ? 7 : 6,
        Paint()..color = color,
      );
      canvas.drawCircle(
        base,
        4,
        Paint()..color = color.withValues(alpha: 0.5),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: ent.label,
          style: const TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(top.dx - textPainter.width / 2, top.dy - 18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Scene3dPainter oldDelegate) {
    return oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.zoom != zoom ||
        oldDelegate.scene != scene;
  }
}
