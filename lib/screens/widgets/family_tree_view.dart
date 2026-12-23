import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/marriage_model.dart';
import '../../models/person_model.dart';
import 'dashboard_data.dart';

class FamilyTreeView extends StatelessWidget {
  final DashboardSnapshot snapshot;
  final ValueChanged<PersonModel> onSelectPerson;

  const FamilyTreeView({
    super.key,
    required this.snapshot,
    required this.onSelectPerson,
  });

  @override
  Widget build(BuildContext context) {
    final generations = snapshot.generationGroups;
    final marriages = snapshot.marriagesForFamily();

    if (generations.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada data silsilah keluarga.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pohon Silsilah',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${snapshot.activeFamily.familyName} • ${generations.length} Generasi',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.pinch_outlined,
                      size: 14,
                      color: AppColors.accentMint,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Zoom',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Legenda warna
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            children: const [
              _LegendDot(color: AppColors.accentSky, label: 'Laki-laki'),
              _LegendDot(color: AppColors.accentRose, label: 'Perempuan'),
              _LegendDot(color: AppColors.accentMint, label: 'Hidup'),
              _LegendDot(color: AppColors.textMuted, label: 'Wafat'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: InteractiveViewer(
                minScale: 0.65,
                maxScale: 2.0,
                boundaryMargin: const EdgeInsets.all(60),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 22,
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < generations.length; i++) ...[
                        _GenerationBadge(index: i + 1),
                        const SizedBox(height: 12),
                        _GenerationRow(
                          members: generations[i],
                          marriages: marriages,
                          onSelectPerson: onSelectPerson,
                        ),
                        if (i < generations.length - 1) ...[
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 42,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _ConnectorPainter(
                                topCount: generations[i].length,
                                bottomCount: generations[i + 1].length,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GenerationBadge extends StatelessWidget {
  final int index;

  const _GenerationBadge({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentMint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentMint.withValues(alpha: 0.3)),
      ),
      child: Text(
        'GENERASI $index',
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
          color: AppColors.accentMint,
        ),
      ),
    );
  }
}

class _GenerationRow extends StatelessWidget {
  final List<PersonModel> members;
  final List<MarriageModel> marriages;
  final ValueChanged<PersonModel> onSelectPerson;

  const _GenerationRow({
    required this.members,
    required this.marriages,
    required this.onSelectPerson,
  });

  bool _isMarriedPair(PersonModel a, PersonModel b) {
    if (a.id == null || b.id == null) return false;
    return marriages.any(
      (m) =>
          (m.husbandId == a.id && m.wifeId == b.id) ||
          (m.husbandId == b.id && m.wifeId == a.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (int i = 0; i < members.length; i++) {
      children.add(
        _TreePersonNode(
          person: members[i],
          onTap: () => onSelectPerson(members[i]),
        ),
      );
      if (i < members.length - 1) {
        final married = _isMarriedPair(members[i], members[i + 1]);
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: married
                ? Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.accentRose.withValues(alpha: 0.15),
                      border: Border.all(
                        color: AppColors.accentRose.withValues(alpha: 0.45),
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      size: 13,
                      color: AppColors.accentRose,
                    ),
                  )
                : const SizedBox(width: 12),
          ),
        );
      }
    }

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: children,
        ),
      ),
    );
  }
}

class _TreePersonNode extends StatelessWidget {
  final PersonModel person;
  final VoidCallback onTap;

  const _TreePersonNode({required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isMale = (person.gender ?? '').toUpperCase() == 'L';
    final isAlive = (person.lifeStatus ?? '').toLowerCase() == 'hidup';
    final accent = isMale ? AppColors.accentSky : AppColors.accentRose;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 148,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: accent.withValues(alpha: 0.42),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: accent.withValues(alpha: 0.18),
                  child: Text(
                    FormatUtils.initials(person.fullName),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isAlive
                          ? AppColors.accentMint
                          : AppColors.textMuted,
                      border: Border.all(
                        color: AppColors.surfaceElevated,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              person.nickname?.isNotEmpty == true
                  ? person.nickname!
                  : person.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              person.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              FormatUtils.lifespan(person),
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final int topCount;
  final int bottomCount;

  _ConnectorPainter({required this.topCount, required this.bottomCount});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final paint = Paint()
      ..color = AppColors.accentMint.withValues(alpha: 0.45)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Garis vertikal utama antar generasi
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      paint,
    );

    if (topCount > 1) {
      final span = (size.width * 0.24).clamp(40.0, 96.0);
      canvas.drawLine(
        Offset(centerX - span, 0),
        Offset(centerX + span, 0),
        paint..color = AppColors.borderSubtle,
      );
    }

    if (bottomCount > 1) {
      final span = (size.width * 0.24).clamp(40.0, 96.0);
      canvas.drawLine(
        Offset(centerX - span, size.height),
        Offset(centerX + span, size.height),
        paint..color = AppColors.accentMint.withValues(alpha: 0.45),
      );
    }

    // Titik simpul di tengah
    canvas.drawCircle(
      Offset(centerX, size.height / 2),
      3.5,
      Paint()..color = AppColors.accentMint,
    );
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter oldDelegate) =>
      oldDelegate.topCount != topCount ||
      oldDelegate.bottomCount != bottomCount;
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
