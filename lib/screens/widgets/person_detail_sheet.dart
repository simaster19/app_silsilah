import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/person_model.dart';
import 'dashboard_data.dart';

class PersonDetailSheet extends StatelessWidget {
  final PersonModel person;
  final DashboardSnapshot snapshot;
  final ValueChanged<PersonModel>? onSelectRelative;

  const PersonDetailSheet({
    super.key,
    required this.person,
    required this.snapshot,
    this.onSelectRelative,
  });

  static Future<void> show(
    BuildContext context, {
    required PersonModel person,
    required DashboardSnapshot snapshot,
    ValueChanged<PersonModel>? onSelectRelative,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PersonDetailSheet(
        person: person,
        snapshot: snapshot,
        onSelectRelative: onSelectRelative,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMale = (person.gender ?? '').toUpperCase() == 'L';
    final isAlive = (person.lifeStatus ?? '').toLowerCase() == 'hidup';
    final accentColor = isMale ? AppColors.accentSky : AppColors.accentRose;

    final personId = person.id;
    final parentLinks =
        personId != null ? snapshot.parentLinksOf(personId) : const [];
    final childLinks =
        personId != null ? snapshot.childLinksOf(personId) : const [];
    final marriageLinks =
        personId != null ? snapshot.marriagesOf(personId) : const [];

    final personAddresses =
        snapshot.addresses.where((a) => a.personId == personId).toList();
    final personEducations =
        snapshot.educations.where((e) => e.personId == personId).toList();
    final personOccupations =
        snapshot.occupations.where((o) => o.personId == personId).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppColors.borderSubtle),
              left: BorderSide(color: AppColors.borderSubtle),
              right: BorderSide(color: AppColors.borderSubtle),
            ),
          ),
          child: Column(
            children: [
              // Handle drag indicator
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    // Header profil anggota
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accentColor.withValues(alpha: 0.16),
                            AppColors.surfaceElevated,
                          ],
                        ),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  accentColor.withValues(alpha: 0.35),
                                  accentColor.withValues(alpha: 0.12),
                                ],
                              ),
                              border: Border.all(color: accentColor, width: 1.6),
                            ),
                            child: Center(
                              child: Text(
                                FormatUtils.initials(person.fullName),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  person.fullName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if ((person.nickname ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Panggilan: ${person.nickname}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _StatusPill(
                                      label: person.lifeStatus ?? 'Hidup',
                                      color: isAlive
                                          ? AppColors.accentMint
                                          : AppColors.textMuted,
                                      icon: isAlive
                                          ? Icons.favorite_rounded
                                          : Icons.brightness_3_rounded,
                                    ),
                                    _StatusPill(
                                      label: FormatUtils.genderLabel(
                                        person.gender,
                                      ),
                                      color: accentColor,
                                      icon: isMale
                                          ? Icons.male_rounded
                                          : Icons.female_rounded,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Biografi
                    if ((person.biography ?? '').isNotEmpty) ...[
                      const _SheetSectionTitle(
                        title: 'Biografi Singkat',
                        icon: Icons.auto_stories_outlined,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text(
                          person.biography!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.55,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Informasi pribadi
                    const _SheetSectionTitle(
                      title: 'Informasi Pribadi',
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                            label: 'Rentang Hidup',
                            value: FormatUtils.lifespan(person),
                          ),
                          _InfoRow(
                            label: 'Tempat, Tgl Lahir',
                            value:
                                '${person.birthPlace ?? '-'}, ${FormatUtils.formatDate(person.birthDate)}',
                          ),
                          if (!isAlive && (person.deathDate ?? '').isNotEmpty)
                            _InfoRow(
                              label: 'Tanggal Wafat',
                              value: FormatUtils.formatDate(person.deathDate),
                            ),
                          _InfoRow(
                            label: 'Agama',
                            value: person.religion ?? '-',
                          ),
                          _InfoRow(
                            label: 'Gol. Darah',
                            value: person.bloodType ?? '-',
                          ),
                          _InfoRow(
                            label: 'Status Nikah',
                            value: person.maritalStatus ?? '-',
                          ),
                          if ((person.nik ?? '').isNotEmpty)
                            _InfoRow(label: 'NIK', value: person.nik!),
                          if ((person.phone ?? '').isNotEmpty)
                            _InfoRow(label: 'Telepon', value: person.phone!),
                          if ((person.email ?? '').isNotEmpty)
                            _InfoRow(label: 'Email', value: person.email!),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Relasi keluarga
                    const _SheetSectionTitle(
                      title: 'Relasi Keluarga',
                      icon: Icons.account_tree_outlined,
                    ),
                    const SizedBox(height: 10),
                    if (parentLinks.isEmpty &&
                        marriageLinks.isEmpty &&
                        childLinks.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: const Text(
                          'Belum ada relasi keluarga yang tercatat.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (final link in parentLinks)
                            if (snapshot.findPersonById(link.parentId) != null)
                              _RelativeTile(
                                person: snapshot.findPersonById(link.parentId)!,
                                role: link.relationship ?? 'Orang Tua',
                                badgeColor: AppColors.accentSky,
                                onTap: (relative) {
                                  Navigator.of(context).pop();
                                  onSelectRelative?.call(relative);
                                },
                              ),
                          for (final m in marriageLinks)
                            if (snapshot.findPersonById(
                                  m.husbandId == personId
                                      ? m.wifeId
                                      : m.husbandId,
                                ) !=
                                null)
                              _RelativeTile(
                                person: snapshot.findPersonById(
                                  m.husbandId == personId
                                      ? m.wifeId
                                      : m.husbandId,
                                )!,
                                role:
                                    'Pasangan (${m.status ?? 'Menikah'}${m.marriageDate != null ? ' • ${FormatUtils.extractYear(m.marriageDate)}' : ''})',
                                badgeColor: AppColors.accentRose,
                                onTap: (relative) {
                                  Navigator.of(context).pop();
                                  onSelectRelative?.call(relative);
                                },
                              ),
                          for (final link in childLinks)
                            if (snapshot.findPersonById(link.childId) != null)
                              _RelativeTile(
                                person: snapshot.findPersonById(link.childId)!,
                                role: 'Anak',
                                badgeColor: AppColors.accentMint,
                                onTap: (relative) {
                                  Navigator.of(context).pop();
                                  onSelectRelative?.call(relative);
                                },
                              ),
                        ],
                      ),

                    // Alamat, pendidikan & pekerjaan jika tersedia
                    if (personAddresses.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const _SheetSectionTitle(
                        title: 'Alamat',
                        icon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: 10),
                      for (final addr in personAddresses)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            '${addr.address}${addr.city != null ? ', ${addr.city}' : ''}${addr.province != null ? ', ${addr.province}' : ''}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                    ],

                    if (personEducations.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const _SheetSectionTitle(
                        title: 'Pendidikan',
                        icon: Icons.school_outlined,
                      ),
                      const SizedBox(height: 10),
                      for (final edu in personEducations)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${edu.level ?? ''} ${edu.major ?? ''}'.trim().isEmpty
                                    ? edu.schoolName
                                    : '${edu.level ?? ''} ${edu.major ?? ''}'.trim(),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${edu.schoolName} • ${edu.startYear ?? '-'} – ${edu.endYear ?? 'Sekarang'}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],

                    if (personOccupations.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const _SheetSectionTitle(
                        title: 'Pekerjaan',
                        icon: Icons.work_outline_rounded,
                      ),
                      const SizedBox(height: 10),
                      for (final occ in personOccupations)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                occ.position ?? occ.companyName,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${occ.companyName}${occ.industry != null ? ' • ${occ.industry}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetSectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SheetSectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.accentMint),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RelativeTile extends StatelessWidget {
  final PersonModel person;
  final String role;
  final Color badgeColor;
  final ValueChanged<PersonModel> onTap;

  const _RelativeTile({
    required this.person,
    required this.role,
    required this.badgeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onTap(person),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: badgeColor.withValues(alpha: 0.16),
                child: Text(
                  FormatUtils.initials(person.fullName),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      person.fullName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: badgeColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
