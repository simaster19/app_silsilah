import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/family_model.dart';
import '../models/marriage_model.dart';
import '../models/person_model.dart';
import 'widgets/collection_preview_sheet.dart';
import 'widgets/dashboard_data.dart';
import 'widgets/family_tree_view.dart';
import 'widgets/person_detail_sheet.dart';

class HomeScreen extends StatefulWidget {
  final DashboardSnapshot? initialSnapshot;

  const HomeScreen({super.key, this.initialSnapshot});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  int? _selectedFamilyId;
  bool _isLoading = true;
  DashboardSnapshot? _snapshot;

  final TextEditingController _dashboardSearchCtrl = TextEditingController();
  final TextEditingController _memberSearchCtrl = TextEditingController();
  String _dashboardQuery = '';
  String _memberQuery = '';
  String _memberFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    if (widget.initialSnapshot != null) {
      _snapshot = widget.initialSnapshot;
      _selectedFamilyId = widget.initialSnapshot!.activeFamily.id;
      _isLoading = false;
    } else {
      _loadData();
    }
  }

  Future<void> _loadData({int? familyId}) async {
    setState(() => _isLoading = true);
    final loaded = await DashboardDataLoader.load(
      selectedFamilyId: familyId ?? _selectedFamilyId,
    );
    if (!mounted) return;
    setState(() {
      _snapshot = loaded;
      _selectedFamilyId = loaded.activeFamily.id;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _dashboardSearchCtrl.dispose();
    _memberSearchCtrl.dispose();
    super.dispose();
  }

  void _openPersonDetail(PersonModel person) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    PersonDetailSheet.show(
      context,
      person: person,
      snapshot: snapshot,
      onSelectRelative: _openPersonDetail,
    );
  }

  void _openFamilySwitcher() {
    final snapshot = _snapshot;
    if (snapshot == null) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSubtle,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih Silsilah Keluarga',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                for (final FamilyModel f in snapshot.families)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: f.id == snapshot.activeFamily.id
                          ? AppColors.heroEmerald.withValues(alpha: 0.35)
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: f.id == snapshot.activeFamily.id
                            ? AppColors.accentMint.withValues(alpha: 0.6)
                            : AppColors.borderSubtle,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.accentMint.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_tree_rounded,
                            color: AppColors.accentMint,
                          ),
                        ),
                        title: Text(
                          f.familyName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${f.familyCode} • ${f.isActive ? 'Aktif' : 'Nonaktif'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: f.id == snapshot.activeFamily.id
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.accentMint,
                              )
                            : null,
                        onTap: () {
                          Navigator.of(ctx).pop();
                          if (f.id != snapshot.activeFamily.id) {
                            _loadData(familyId: f.id);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMarriagesSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final list = snapshot.marriagesForFamily();
    CollectionPreviewSheet.show(
      context,
      title: 'Data Pernikahan',
      subtitle: '${list.length} relasi pernikahan tercatat',
      headerIcon: Icons.favorite_rounded,
      accentColor: AppColors.accentRose,
      items: list.map((m) {
        final husband = snapshot.findPersonById(m.husbandId)?.fullName ??
            'ID #${m.husbandId}';
        final wife =
            snapshot.findPersonById(m.wifeId)?.fullName ?? 'ID #${m.wifeId}';
        return PreviewItemData(
          title: '$husband & $wife',
          subtitle:
              '${m.marriagePlace ?? 'Tempat belum tercatat'} • ${FormatUtils.formatDate(m.marriageDate)}',
          meta: m.status ?? 'Menikah',
          icon: Icons.favorite_outline_rounded,
          color: AppColors.accentRose,
        );
      }).toList(),
    );
  }

  void _showEventsSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Peristiwa Penting',
      subtitle: '${snapshot.events.length} momen keluarga tercatat',
      headerIcon: Icons.event_note_rounded,
      accentColor: const Color(0xFFFBBF24),
      items: snapshot.events.map((e) {
        final person = snapshot.findPersonById(e.personId)?.nickname ??
            snapshot.findPersonById(e.personId)?.fullName ??
            'Keluarga';
        return PreviewItemData(
          title: e.title,
          subtitle: e.description ?? 'Terkait: $person',
          meta:
              '${e.eventType ?? 'Acara'} • ${FormatUtils.formatDate(e.eventDate)}${e.eventPlace != null ? ' • ${e.eventPlace}' : ''}',
          icon: Icons.celebration_outlined,
          color: const Color(0xFFFBBF24),
        );
      }).toList(),
    );
  }

  void _showPhotosSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Galeri Foto',
      subtitle: '${snapshot.photos.length} arsip foto keluarga',
      headerIcon: Icons.photo_library_outlined,
      accentColor: const Color(0xFFA78BFA),
      items: snapshot.photos.map((p) {
        final person = snapshot.findPersonById(p.personId)?.fullName ?? '-';
        return PreviewItemData(
          title: p.caption?.isNotEmpty == true ? p.caption! : p.fileName,
          subtitle: 'File: ${p.fileName} • Tokoh: $person',
          meta: FormatUtils.formatDate(p.takenAt),
          icon: Icons.image_outlined,
          color: const Color(0xFFA78BFA),
        );
      }).toList(),
    );
  }

  void _showDocumentsSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Dokumen Keluarga',
      subtitle: '${snapshot.documents.length} dokumen arsip digital',
      headerIcon: Icons.folder_copy_outlined,
      accentColor: AppColors.accentSky,
      items: snapshot.documents.map((d) {
        return PreviewItemData(
          title: '${d.documentType ?? 'Dokumen'} — ${d.fileName}',
          subtitle: d.description ?? 'Nomor: ${d.documentNumber ?? '-'}',
          meta:
              'No: ${d.documentNumber ?? '-'} • ${FormatUtils.formatDate(d.issuedAt)}',
          icon: Icons.description_outlined,
          color: AppColors.accentSky,
        );
      }).toList(),
    );
  }

  void _showNotesSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Catatan Keluarga',
      subtitle: '${snapshot.notes.length} pesan & catatan penting',
      headerIcon: Icons.sticky_note_2_outlined,
      accentColor: AppColors.accentMint,
      items: snapshot.notes.map((n) {
        final person = snapshot.findPersonById(n.personId)?.nickname ??
            snapshot.findPersonById(n.personId)?.fullName ??
            'Umum';
        return PreviewItemData(
          title: n.title,
          subtitle: n.content,
          meta: 'Terkait: $person',
          icon: Icons.edit_note_rounded,
          color: AppColors.accentMint,
        );
      }).toList(),
    );
  }

  void _showActivityLogsSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Riwayat Aktivitas',
      subtitle: '${snapshot.activityLogs.length} log perubahan terakhir',
      headerIcon: Icons.history_rounded,
      accentColor: const Color(0xFF38BDF8),
      items: snapshot.activityLogs.map((log) {
        return PreviewItemData(
          title: log.activity,
          subtitle: 'Pengguna ID #${log.userId}',
          meta: log.ipAddress != null ? 'IP: ${log.ipAddress}' : 'Lokal',
          icon: Icons.bolt_rounded,
          color: const Color(0xFF38BDF8),
        );
      }).toList(),
    );
  }

  void _showAddressesSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Alamat Anggota',
      subtitle: '${snapshot.addresses.length} alamat tersimpan',
      headerIcon: Icons.location_on_outlined,
      accentColor: AppColors.accentMint,
      items: snapshot.addresses.map((a) {
        final person = snapshot.findPersonById(a.personId)?.fullName ?? '-';
        return PreviewItemData(
          title: person,
          subtitle:
              '${a.address}${a.rt != null ? ' RT ${a.rt}' : ''}${a.rw != null ? '/RW ${a.rw}' : ''}, ${a.city ?? ''}, ${a.province ?? ''}',
          meta: a.isCurrent ? 'Domisili Saat Ini' : 'Riwayat Alamat',
          icon: Icons.home_outlined,
          color: AppColors.accentMint,
        );
      }).toList(),
    );
  }

  void _showEducationsSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Riwayat Pendidikan',
      subtitle: '${snapshot.educations.length} catatan pendidikan',
      headerIcon: Icons.school_outlined,
      accentColor: AppColors.accentSky,
      items: snapshot.educations.map((e) {
        final person = snapshot.findPersonById(e.personId)?.fullName ?? '-';
        return PreviewItemData(
          title: '${e.schoolName} (${e.level ?? '-'})',
          subtitle: '$person • ${e.major ?? 'Umum'}',
          meta:
              '${e.startYear ?? '-'} – ${e.endYear ?? 'Sekarang'} • ${e.status ?? '-'}',
          icon: Icons.workspace_premium_outlined,
          color: AppColors.accentSky,
        );
      }).toList(),
    );
  }

  void _showOccupationsSheet() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    CollectionPreviewSheet.show(
      context,
      title: 'Riwayat Pekerjaan',
      subtitle: '${snapshot.occupations.length} catatan karier',
      headerIcon: Icons.work_outline_rounded,
      accentColor: const Color(0xFFFBBF24),
      items: snapshot.occupations.map((o) {
        final person = snapshot.findPersonById(o.personId)?.fullName ?? '-';
        return PreviewItemData(
          title: '${o.position ?? 'Anggota'} — ${o.companyName}',
          subtitle: '$person • ${o.industry ?? '-'}',
          meta: '${o.employmentType ?? '-'} • Mulai ${FormatUtils.formatDate(o.startDate)}',
          icon: Icons.business_center_outlined,
          color: const Color(0xFFFBBF24),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: SafeArea(
        child: _isLoading || _snapshot == null
            ? const _LoadingView()
            : IndexedStack(
                index: _currentTab,
                children: [
                  _buildDashboardTab(_snapshot!),
                  FamilyTreeView(
                    snapshot: _snapshot!,
                    onSelectPerson: _openPersonDetail,
                  ),
                  _buildMembersTab(_snapshot!),
                  _buildMenuTab(_snapshot!),
                ],
              ),
      ),
      bottomNavigationBar: _ModernBottomBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
      ),
    );
  }

  // ==================== TAB 1: DASHBOARD / HOME ====================
  Widget _buildDashboardTab(DashboardSnapshot snapshot) {
    final userName = snapshot.currentUser?.name ?? 'Admin Keluarga';
    final marriages = snapshot.marriagesForFamily();

    final query = _dashboardQuery.trim().toLowerCase();
    final filteredPersons = query.isEmpty
        ? snapshot.persons
        : snapshot.persons.where((p) {
            return p.fullName.toLowerCase().contains(query) ||
                (p.nickname ?? '').toLowerCase().contains(query) ||
                (p.nik ?? '').toLowerCase().contains(query) ||
                (p.birthPlace ?? '').toLowerCase().contains(query);
          }).toList();

    return RefreshIndicator(
      color: AppColors.accentMint,
      backgroundColor: AppColors.surfaceElevated,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // Header sapaan & profil
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              FormatUtils.greeting(),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (snapshot.isFallbackData) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFBBF24)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFBBF24)
                                        .withValues(alpha: 0.38),
                                  ),
                                ),
                                child: const Text(
                                  'Mode Contoh',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFBBF24),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _HeaderIconButton(
                    icon: Icons.notifications_none_rounded,
                    showDot: snapshot.activityLogs.isNotEmpty,
                    onTap: _showActivityLogsSheet,
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => setState(() => _currentTab = 3),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.heroTeal, AppColors.heroEmerald],
                        ),
                        border: Border.all(
                          color: AppColors.accentMint.withValues(alpha: 0.55),
                          width: 1.2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          FormatUtils.initials(userName),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hero Card Keluarga Aktif
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _HeroFamilyCard(
                snapshot: snapshot,
                onSwitchFamily: _openFamilySwitcher,
                onOpenTree: () => setState(() => _currentTab = 1),
              ),
            ),
          ),

          // Search Bar Cepat
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: TextField(
                controller: _dashboardSearchCtrl,
                onChanged: (v) => setState(() => _dashboardQuery = v),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari nama, panggilan, NIK, atau kota lahir...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _dashboardQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          onPressed: () {
                            _dashboardSearchCtrl.clear();
                            setState(() => _dashboardQuery = '');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // Menu Utama Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: const _SectionHeader(
                title: 'Menu Utama',
                subtitle: 'Kelola seluruh arsip keluarga',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: _MenuGrid(
                items: [
                  _QuickMenuItem(
                    label: 'Anggota',
                    icon: Icons.groups_rounded,
                    color: AppColors.accentMint,
                    count: snapshot.persons.length,
                    onTap: () => setState(() => _currentTab = 2),
                  ),
                  _QuickMenuItem(
                    label: 'Silsilah',
                    icon: Icons.account_tree_rounded,
                    color: AppColors.accentSky,
                    count: snapshot.generationCount,
                    onTap: () => setState(() => _currentTab = 1),
                  ),
                  _QuickMenuItem(
                    label: 'Pernikahan',
                    icon: Icons.favorite_rounded,
                    color: AppColors.accentRose,
                    count: marriages.length,
                    onTap: _showMarriagesSheet,
                  ),
                  _QuickMenuItem(
                    label: 'Peristiwa',
                    icon: Icons.event_note_rounded,
                    color: const Color(0xFFFBBF24),
                    count: snapshot.events.length,
                    onTap: _showEventsSheet,
                  ),
                  _QuickMenuItem(
                    label: 'Foto',
                    icon: Icons.photo_library_outlined,
                    color: const Color(0xFFA78BFA),
                    count: snapshot.photos.length,
                    onTap: _showPhotosSheet,
                  ),
                  _QuickMenuItem(
                    label: 'Dokumen',
                    icon: Icons.folder_copy_outlined,
                    color: const Color(0xFF2DD4BF),
                    count: snapshot.documents.length,
                    onTap: _showDocumentsSheet,
                  ),
                  _QuickMenuItem(
                    label: 'Catatan',
                    icon: Icons.sticky_note_2_outlined,
                    color: AppColors.accentMint,
                    count: snapshot.notes.length,
                    onTap: _showNotesSheet,
                  ),
                  _QuickMenuItem(
                    label: 'Riwayat',
                    icon: Icons.history_rounded,
                    color: const Color(0xFF38BDF8),
                    count: snapshot.activityLogs.length,
                    onTap: _showActivityLogsSheet,
                  ),
                ],
              ),
            ),
          ),

          // Carousel Anggota Keluarga
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: _SectionHeader(
                title: _dashboardQuery.isEmpty
                    ? 'Anggota Keluarga'
                    : 'Hasil Pencarian (${filteredPersons.length})',
                actionLabel: 'Lihat Semua',
                onAction: () => setState(() => _currentTab = 2),
              ),
            ),
          ),
          if (filteredPersons.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: _EmptyHintCard(
                  icon: Icons.search_off_rounded,
                  message: 'Anggota dengan kata kunci tersebut tidak ditemukan.',
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 158,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: filteredPersons.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final p = filteredPersons[index];
                    return _PersonHighlightCard(
                      person: p,
                      onTap: () => _openPersonDetail(p),
                    );
                  },
                ),
              ),
            ),

          // Seksi Pernikahan
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: _SectionHeader(
                title: 'Ikatan Pernikahan',
                actionLabel: 'Detail',
                onAction: _showMarriagesSheet,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.separated(
              itemCount: marriages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                return _MarriageCard(
                  marriage: marriages[index],
                  snapshot: snapshot,
                  onTap: _showMarriagesSheet,
                );
              },
            ),
          ),

          // Seksi Aktivitas & Peristiwa Terbaru
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: _SectionHeader(
                title: 'Aktivitas & Peristiwa',
                actionLabel: 'Riwayat',
                onAction: _showActivityLogsSheet,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < snapshot.events.take(2).length; i++) ...[
                      _TimelineItem(
                        icon: Icons.celebration_outlined,
                        color: const Color(0xFFFBBF24),
                        title: snapshot.events[i].title,
                        subtitle:
                            '${FormatUtils.formatDate(snapshot.events[i].eventDate)} • ${snapshot.events[i].eventPlace ?? '-'}',
                        onTap: _showEventsSheet,
                      ),
                      const Divider(height: 18, color: AppColors.borderSubtle),
                    ],
                    for (int i = 0;
                        i < snapshot.activityLogs.take(2).length;
                        i++) ...[
                      _TimelineItem(
                        icon: Icons.bolt_rounded,
                        color: AppColors.accentMint,
                        title: snapshot.activityLogs[i].activity,
                        subtitle: 'Log aktivitas tersimpan secara lokal',
                        onTap: _showActivityLogsSheet,
                      ),
                      if (i < snapshot.activityLogs.take(2).length - 1)
                        const Divider(
                          height: 18,
                          color: AppColors.borderSubtle,
                        ),
                    ],
                    if (snapshot.events.isEmpty &&
                        snapshot.activityLogs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Belum ada aktivitas terbaru.',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 3: ANGGOTA ====================
  Widget _buildMembersTab(DashboardSnapshot snapshot) {
    final filters = ['Semua', 'Hidup', 'Wafat', 'Laki-laki', 'Perempuan'];
    final q = _memberQuery.trim().toLowerCase();

    final members = snapshot.persons.where((p) {
      final matchesFilter = switch (_memberFilter) {
        'Hidup' => (p.lifeStatus ?? '').toLowerCase() == 'hidup',
        'Wafat' => (p.lifeStatus ?? '').toLowerCase() == 'wafat',
        'Laki-laki' => (p.gender ?? '').toUpperCase() == 'L',
        'Perempuan' => (p.gender ?? '').toUpperCase() == 'P',
        _ => true,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return p.fullName.toLowerCase().contains(q) ||
          (p.nickname ?? '').toLowerCase().contains(q) ||
          (p.birthPlace ?? '').toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Daftar Anggota',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${snapshot.persons.length} orang terdaftar di ${snapshot.activeFamily.familyName}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _memberSearchCtrl,
                onChanged: (v) => setState(() => _memberQuery = v),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari anggota keluarga...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  suffixIcon: _memberQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          onPressed: () {
                            _memberSearchCtrl.clear();
                            setState(() => _memberQuery = '');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final label in filters)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: _memberFilter == label,
                          onSelected: (_) =>
                              setState(() => _memberFilter = label),
                          selectedColor:
                              AppColors.accentMint.withValues(alpha: 0.2),
                          backgroundColor: AppColors.surfaceCard,
                          side: BorderSide(
                            color: _memberFilter == label
                                ? AppColors.accentMint
                                : AppColors.borderSubtle,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _memberFilter == label
                                ? AppColors.accentMint
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: members.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: _EmptyHintCard(
                    icon: Icons.person_search_outlined,
                    message: 'Tidak ada anggota yang cocok dengan filter ini.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _MemberListTile(
                      person: members[index],
                      onTap: () => _openPersonDetail(members[index]),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== TAB 4: MENU & PENGATURAN ====================
  Widget _buildMenuTab(DashboardSnapshot snapshot) {
    final user = snapshot.currentUser;
    final family = snapshot.activeFamily;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        const Text(
          'Menu & Arsip',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),

        // Kartu Profil Pengguna (UserModel)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.heroTeal, AppColors.surfaceCard],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.accentMint.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.accentMint.withValues(alpha: 0.2),
                child: Text(
                  FormatUtils.initials(user?.name ?? 'Admin'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentMint,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Admin Keluarga',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? 'admin@appku.local',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentMint.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Provider: ${(user?.authProvider ?? 'email').toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentMint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Kartu Keluarga Aktif (FamilyModel)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.accentMint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.family_restroom_rounded,
                  color: AppColors.accentMint,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      family.familyName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kode: ${family.familyCode} • ${family.isActive ? 'Aktif' : 'Arsip'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _openFamilySwitcher,
                child: const Text(
                  'Ganti',
                  style: TextStyle(color: AppColors.accentMint),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const _SectionHeader(title: 'Data Profil & Riwayat Anggota'),
        const SizedBox(height: 10),
        _MenuListGroup(
          tiles: [
            _MenuListRow(
              icon: Icons.location_on_outlined,
              color: AppColors.accentMint,
              title: 'Alamat Domisili',
              subtitle: '${snapshot.addresses.length} data alamat tersimpan',
              onTap: _showAddressesSheet,
            ),
            _MenuListRow(
              icon: Icons.school_outlined,
              color: AppColors.accentSky,
              title: 'Riwayat Pendidikan',
              subtitle: '${snapshot.educations.length} catatan pendidikan',
              onTap: _showEducationsSheet,
            ),
            _MenuListRow(
              icon: Icons.work_outline_rounded,
              color: const Color(0xFFFBBF24),
              title: 'Riwayat Pekerjaan',
              subtitle: '${snapshot.occupations.length} catatan karier',
              onTap: _showOccupationsSheet,
            ),
          ],
        ),

        const SizedBox(height: 20),
        const _SectionHeader(title: 'Arsip & Dokumentasi'),
        const SizedBox(height: 10),
        _MenuListGroup(
          tiles: [
            _MenuListRow(
              icon: Icons.photo_library_outlined,
              color: const Color(0xFFA78BFA),
              title: 'Galeri Foto',
              subtitle: '${snapshot.photos.length} foto terarsip',
              onTap: _showPhotosSheet,
            ),
            _MenuListRow(
              icon: Icons.folder_copy_outlined,
              color: const Color(0xFF2DD4BF),
              title: 'Dokumen Penting',
              subtitle: '${snapshot.documents.length} dokumen keluarga',
              onTap: _showDocumentsSheet,
            ),
            _MenuListRow(
              icon: Icons.sticky_note_2_outlined,
              color: AppColors.accentMint,
              title: 'Catatan Keluarga',
              subtitle: '${snapshot.notes.length} pesan & catatan',
              onTap: _showNotesSheet,
            ),
            _MenuListRow(
              icon: Icons.history_rounded,
              color: const Color(0xFF38BDF8),
              title: 'Log Aktivitas',
              subtitle: '${snapshot.activityLogs.length} riwayat perubahan',
              onTap: _showActivityLogsSheet,
            ),
          ],
        ),
      ],
    );
  }
}

// ==================== KOMPONEN PENDUKUNG ====================

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.accentMint),
          SizedBox(height: 14),
          Text(
            'Memuat data silsilah...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _HeroFamilyCard extends StatelessWidget {
  final DashboardSnapshot snapshot;
  final VoidCallback onSwitchFamily;
  final VoidCallback onOpenTree;

  const _HeroFamilyCard({
    required this.snapshot,
    required this.onSwitchFamily,
    required this.onOpenTree,
  });

  @override
  Widget build(BuildContext context) {
    final family = snapshot.activeFamily;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.heroTeal,
            AppColors.heroEmerald,
            Color(0xFF0A1916),
          ],
        ),
        border: Border.all(
          color: AppColors.accentMint.withValues(alpha: 0.35),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.heroEmerald.withValues(alpha: 0.38),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _HeroPatternPainter()),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accentMint.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.accentMint,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              family.familyCode,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: onSwitchFamily,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ganti',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    family.familyName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),
                  if ((family.description ?? '').isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      family.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: AppColors.textPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  // 4 Statistik ringkas
                  Row(
                    children: [
                      _HeroStatPill(
                        value: '${snapshot.persons.length}',
                        label: 'Anggota',
                      ),
                      const SizedBox(width: 8),
                      _HeroStatPill(
                        value: '${snapshot.generationCount}',
                        label: 'Generasi',
                      ),
                      const SizedBox(width: 8),
                      _HeroStatPill(
                        value: '${snapshot.marriagesForFamily().length}',
                        label: 'Pasangan',
                      ),
                      const SizedBox(width: 8),
                      _HeroStatPill(
                        value: '${snapshot.livingCount}',
                        label: 'Hidup',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onOpenTree,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentMint,
                        foregroundColor: AppColors.bgBlack,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.account_tree_rounded, size: 18),
                      label: const Text(
                        'Lihat Pohon Silsilah',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStatPill({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: AppColors.textPrimary.withValues(alpha: 0.72),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      64,
      linePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.12),
      104,
      linePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.05, size.height * 0.95),
      72,
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final bool showDot;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 21),
            if (showDot)
              Positioned(
                top: 10,
                right: 11,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accentMint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.accentMint,
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickMenuItem {
  final String label;
  final IconData icon;
  final Color color;
  final int count;
  final VoidCallback onTap;

  const _QuickMenuItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.count,
    required this.onTap,
  });
}

class _MenuGrid extends StatelessWidget {
  final List<_QuickMenuItem> items;

  const _MenuGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 10,
        childAspectRatio: 0.86,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: item.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: item.color.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Icon(item.icon, color: item.color, size: 21),
                    ),
                    if (item.count > 0)
                      Positioned(
                        top: -5,
                        right: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: item.color.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            '${item.count}',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: item.color,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PersonHighlightCard extends StatelessWidget {
  final PersonModel person;
  final VoidCallback onTap;

  const _PersonHighlightCard({required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isMale = (person.gender ?? '').toUpperCase() == 'L';
    final isAlive = (person.lifeStatus ?? '').toLowerCase() == 'hidup';
    final accent = isMale ? AppColors.accentSky : AppColors.accentRose;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 142,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: accent.withValues(alpha: 0.16),
                      child: Text(
                        FormatUtils.initials(person.fullName),
                        style: TextStyle(
                          fontSize: 13.5,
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
                            color: AppColors.surfaceCard,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Icon(
                  isMale ? Icons.male_rounded : Icons.female_rounded,
                  size: 16,
                  color: accent.withValues(alpha: 0.8),
                ),
              ],
            ),
            const Spacer(),
            Text(
              person.nickname?.isNotEmpty == true
                  ? person.nickname!
                  : person.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              person.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${person.birthPlace ?? '-'} • ${FormatUtils.extractYear(person.birthDate)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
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

class _MarriageCard extends StatelessWidget {
  final MarriageModel marriage;
  final DashboardSnapshot snapshot;
  final VoidCallback onTap;

  const _MarriageCard({
    required this.marriage,
    required this.snapshot,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final husband = snapshot.findPersonById(marriage.husbandId);
    final wife = snapshot.findPersonById(marriage.wifeId);
    final status = marriage.status ?? 'Menikah';
    final isActive = status.toLowerCase() == 'menikah';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 36,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: AppColors.accentSky.withValues(alpha: 0.2),
                    child: Text(
                      FormatUtils.initials(husband?.fullName ?? 'S'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accentSky,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfaceCard,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor:
                            AppColors.accentRose.withValues(alpha: 0.22),
                        child: Text(
                          FormatUtils.initials(wife?.fullName ?? 'I'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accentRose,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${husband?.nickname ?? husband?.fullName ?? '-'} & ${wife?.nickname ?? wife?.fullName ?? '-'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${marriage.marriagePlace ?? '-'} • ${FormatUtils.formatDate(marriage.marriageDate)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: (isActive ? AppColors.accentMint : AppColors.textMuted)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isActive ? AppColors.accentMint : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _TimelineItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _MemberListTile extends StatelessWidget {
  final PersonModel person;
  final VoidCallback onTap;

  const _MemberListTile({required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isMale = (person.gender ?? '').toUpperCase() == 'L';
    final isAlive = (person.lifeStatus ?? '').toLowerCase() == 'hidup';
    final accent = isMale ? AppColors.accentSky : AppColors.accentRose;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: accent.withValues(alpha: 0.16),
              child: Text(
                FormatUtils.initials(person.fullName),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${person.nickname ?? FormatUtils.genderLabel(person.gender)} • ${person.birthPlace ?? '-'} (${FormatUtils.lifespan(person)})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (isAlive ? AppColors.accentMint : AppColors.textMuted)
                    .withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                person.lifeStatus ?? 'Hidup',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isAlive ? AppColors.accentMint : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuListGroup extends StatelessWidget {
  final List<_MenuListRow> tiles;

  const _MenuListGroup({required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i < tiles.length - 1)
              const Divider(
                height: 1,
                indent: 64,
                color: AppColors.borderSubtle,
              ),
          ],
        ],
      ),
    );
  }
}

class _MenuListRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuListRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}

class _EmptyHintCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyHintCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModernBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _ModernBottomBar({required this.currentIndex, required this.onTap});

  static const _items = [
    (icon: Icons.home_rounded, label: 'Beranda'),
    (icon: Icons.account_tree_rounded, label: 'Silsilah'),
    (icon: Icons.groups_rounded, label: 'Anggota'),
    (icon: Icons.grid_view_rounded, label: 'Menu'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < _items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: currentIndex == i
                          ? AppColors.accentMint.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].icon,
                          size: 22,
                          color: currentIndex == i
                              ? AppColors.accentMint
                              : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: currentIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: currentIndex == i
                                ? AppColors.accentMint
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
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
