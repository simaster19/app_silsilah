import '../../models/activity_log_model.dart';
import '../../models/address_model.dart';
import '../../models/document_model.dart';
import '../../models/education_model.dart';
import '../../models/event_model.dart';
import '../../models/family_model.dart';
import '../../models/marriage_model.dart';
import '../../models/note_model.dart';
import '../../models/occupation_model.dart';
import '../../models/parent_child_model.dart';
import '../../models/person_model.dart';
import '../../models/photo_model.dart';
import '../../models/user_model.dart';
import '../../repositories/activity_log_repository.dart';
import '../../repositories/family_repository.dart';
import '../../repositories/marriage_repository.dart';
import '../../repositories/parent_child_repository.dart';
import '../../repositories/person_repository.dart';
import '../../repositories/user_repository.dart';

class DashboardSnapshot {
  final UserModel? currentUser;
  final List<FamilyModel> families;
  final FamilyModel activeFamily;
  final List<PersonModel> persons;
  final List<MarriageModel> marriages;
  final List<ParentChildModel> parentChildLinks;
  final List<EventModel> events;
  final List<ActivityLogModel> activityLogs;
  final List<PhotoModel> photos;
  final List<DocumentModel> documents;
  final List<NoteModel> notes;
  final List<AddressModel> addresses;
  final List<EducationModel> educations;
  final List<OccupationModel> occupations;
  final bool isFallbackData;

  const DashboardSnapshot({
    required this.currentUser,
    required this.families,
    required this.activeFamily,
    required this.persons,
    required this.marriages,
    required this.parentChildLinks,
    required this.events,
    required this.activityLogs,
    required this.photos,
    required this.documents,
    required this.notes,
    required this.addresses,
    required this.educations,
    required this.occupations,
    this.isFallbackData = false,
  });

  int get livingCount =>
      persons.where((p) => (p.lifeStatus ?? '').toLowerCase() == 'hidup').length;

  int get deceasedCount =>
      persons.where((p) => (p.lifeStatus ?? '').toLowerCase() == 'wafat').length;

  int get generationCount => generationGroups.length;

  PersonModel? findPersonById(int id) {
    for (final p in persons) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<MarriageModel> marriagesForFamily() {
    final ids = persons.map((p) => p.id).whereType<int>().toSet();
    return marriages
        .where((m) => ids.contains(m.husbandId) || ids.contains(m.wifeId))
        .toList();
  }

  List<ParentChildModel> parentLinksOf(int personId) {
    return parentChildLinks.where((l) => l.childId == personId).toList();
  }

  List<ParentChildModel> childLinksOf(int personId) {
    return parentChildLinks.where((l) => l.parentId == personId).toList();
  }

  List<MarriageModel> marriagesOf(int personId) {
    return marriages
        .where((m) => m.husbandId == personId || m.wifeId == personId)
        .toList();
  }

  /// Mengelompokkan anggota ke dalam tingkatan generasi berdasarkan relasi parent_child.
  List<List<PersonModel>> get generationGroups {
    if (persons.isEmpty) return const [];

    final personIds = persons.map((p) => p.id).whereType<int>().toSet();
    final parentsMap = <int, List<int>>{};
    final childrenMap = <int, List<int>>{};

    for (final link in parentChildLinks) {
      if (!personIds.contains(link.parentId) ||
          !personIds.contains(link.childId)) {
        continue;
      }
      parentsMap.putIfAbsent(link.childId, () => []).add(link.parentId);
      childrenMap.putIfAbsent(link.parentId, () => []).add(link.childId);
    }

    final levelMap = <int, int>{};

    int resolveLevel(int id, Set<int> visiting) {
      if (levelMap.containsKey(id)) return levelMap[id]!;
      if (visiting.contains(id)) return 0;
      visiting.add(id);

      final parents = parentsMap[id] ?? const [];
      int level = 0;
      if (parents.isNotEmpty) {
        int maxParent = 0;
        for (final pid in parents) {
          final pl = resolveLevel(pid, visiting);
          if (pl + 1 > maxParent) {
            maxParent = pl + 1;
          }
        }
        level = maxParent;
      }

      visiting.remove(id);
      levelMap[id] = level;
      return level;
    }

    for (final p in persons) {
      if (p.id != null) {
        resolveLevel(p.id!, <int>{});
      }
    }

    // Samakan generasi pasangan apabila salah satunya tidak punya orang tua tercatat.
    for (final m in marriagesForFamily()) {
      final hl = levelMap[m.husbandId];
      final wl = levelMap[m.wifeId];
      if (hl != null && wl != null && hl != wl) {
        final target = hl > wl ? hl : wl;
        levelMap[m.husbandId] = target;
        levelMap[m.wifeId] = target;
      }
    }

    // Propagasi ulang ke anak setelah penyelarasan pasangan.
    for (final link in parentChildLinks) {
      final pl = levelMap[link.parentId];
      final cl = levelMap[link.childId];
      if (pl != null && cl != null && cl <= pl) {
        levelMap[link.childId] = pl + 1;
      }
    }

    final grouped = <int, List<PersonModel>>{};
    for (final p in persons) {
      final level = levelMap[p.id] ?? 0;
      grouped.putIfAbsent(level, () => []).add(p);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    return sortedKeys.map((k) => grouped[k]!).toList();
  }
}

class DashboardDataLoader {
  DashboardDataLoader._();

  static Future<DashboardSnapshot> load({int? selectedFamilyId}) async {
    try {
      final userRepo = UserRepository();
      final familyRepo = FamilyRepository();
      final personRepo = PersonRepository();
      final marriageRepo = MarriageRepository();
      final parentChildRepo = ParentChildRepository();
      final activityRepo = ActivityLogRepository();

      final families = await familyRepo.getAll();
      if (families.isEmpty) {
        return _sampleSnapshot();
      }

      final activeFamily = families.firstWhere(
        (f) => f.id == selectedFamilyId,
        orElse: () => families.first,
      );

      final users = await userRepo.getAll();
      final persons = activeFamily.id != null
          ? await personRepo.getByFamilyId(activeFamily.id!)
          : <PersonModel>[];
      final marriages = await marriageRepo.getAll();
      final parentChildLinks = await parentChildRepo.getAll();
      final activityLogs = await activityRepo.getAll(limit: 20);

      if (persons.isEmpty) {
        return _sampleSnapshot();
      }

      return DashboardSnapshot(
        currentUser: users.isNotEmpty ? users.first : _sampleUser(),
        families: families,
        activeFamily: activeFamily,
        persons: persons,
        marriages: marriages,
        parentChildLinks: parentChildLinks,
        events: const [],
        activityLogs: activityLogs,
        photos: const [],
        documents: const [],
        notes: const [],
        addresses: const [],
        educations: const [],
        occupations: const [],
        isFallbackData: false,
      );
    } catch (_) {
      return _sampleSnapshot();
    }
  }

  static DashboardSnapshot sample() => _sampleSnapshot();

  static UserModel _sampleUser() {
    return const UserModel(
      id: 1,
      name: 'Admin Keluarga',
      email: 'admin@appku.local',
      authProvider: 'email',
      createdAt: '2026-01-10',
    );
  }

  /// Data pratinjau yang identik dengan skema awal di `DbSeeder`.
  static DashboardSnapshot _sampleSnapshot() {
    const family = FamilyModel(
      id: 1,
      familyName: 'Keluarga Besar Wijaya',
      description: 'Arsip silsilah lintas generasi dari Semarang & Kendal',
      familyCode: 'KEL-WJY-01',
      isActive: true,
      createdBy: 1,
    );

    const persons = <PersonModel>[
      PersonModel(
        id: 1,
        familyId: 1,
        fullName: 'H. Soekarno Wijaya',
        nickname: 'Mbah Kakung',
        gender: 'L',
        birthPlace: 'Semarang',
        birthDate: '1945-08-17',
        religion: 'Islam',
        bloodType: 'O',
        maritalStatus: 'Menikah',
        lifeStatus: 'Wafat',
        deathDate: '2018-03-10',
        biography:
            'Sesepuh dan perintis keluarga besar Wijaya yang dikenal gemar mendokumentasikan sejarah keluarga.',
      ),
      PersonModel(
        id: 2,
        familyId: 1,
        fullName: 'Hj. Sri Rahayu',
        nickname: 'Mbah Putri',
        gender: 'P',
        birthPlace: 'Kendal',
        birthDate: '1948-11-02',
        religion: 'Islam',
        bloodType: 'A',
        maritalStatus: 'Cerai Mati',
        lifeStatus: 'Hidup',
        phone: '0812-3456-7890',
        biography:
            'Pilar keluarga yang menjaga tradisi silaturahmi tahunan di rumah besar Semarang.',
      ),
      PersonModel(
        id: 3,
        familyId: 1,
        userId: 1,
        fullName: 'Bambang Wijaya',
        nickname: 'Mas Bambang',
        gender: 'L',
        birthPlace: 'Semarang',
        birthDate: '1972-04-21',
        religion: 'Islam',
        bloodType: 'O',
        maritalStatus: 'Menikah',
        lifeStatus: 'Hidup',
        phone: '0813-2211-8899',
        email: 'bambang.wijaya@appku.local',
        biography:
            'Pengelola arsip digital keluarga dan inisiator pengumpulan foto bersejarah.',
      ),
      PersonModel(
        id: 4,
        familyId: 1,
        fullName: 'Rina Kusuma',
        nickname: 'Mbak Rina',
        gender: 'P',
        birthPlace: 'Demak',
        birthDate: '1975-09-14',
        religion: 'Islam',
        bloodType: 'B',
        maritalStatus: 'Menikah',
        lifeStatus: 'Hidup',
        phone: '0812-9988-4433',
        email: 'rina.kusuma@appku.local',
        biography:
            'Koordinator acara reuni keluarga dan penulis catatan penting setiap pertemuan.',
      ),
      PersonModel(
        id: 5,
        familyId: 1,
        fullName: 'Dimas Pratama Wijaya',
        nickname: 'Dimas',
        gender: 'L',
        birthPlace: 'Semarang',
        birthDate: '2001-01-19',
        religion: 'Islam',
        bloodType: 'O',
        maritalStatus: 'Belum Menikah',
        lifeStatus: 'Hidup',
        phone: '0856-7788-1122',
        email: 'dimas.pratama@appku.local',
        biography:
            'Generasi ketiga yang mengembangkan aplikasi dokumentasi silsilah keluarga.',
      ),
    ];

    const marriages = <MarriageModel>[
      MarriageModel(
        id: 1,
        husbandId: 1,
        wifeId: 2,
        marriageDate: '1969-05-12',
        marriagePlace: 'Semarang',
        status: 'Cerai Mati',
        notes: 'Akad nikah di rumah orang tua Mbah Putri.',
      ),
      MarriageModel(
        id: 2,
        husbandId: 3,
        wifeId: 4,
        marriageDate: '1999-10-08',
        marriagePlace: 'Demak',
        status: 'Menikah',
        notes: 'Resepsi dihadiri seluruh kerabat dari Semarang, Kendal, dan Demak.',
      ),
    ];

    const parentChildLinks = <ParentChildModel>[
      ParentChildModel(
        id: 1,
        parentId: 1,
        childId: 3,
        relationship: 'Ayah Kandung',
      ),
      ParentChildModel(
        id: 2,
        parentId: 2,
        childId: 3,
        relationship: 'Ibu Kandung',
      ),
      ParentChildModel(
        id: 3,
        parentId: 3,
        childId: 5,
        relationship: 'Ayah Kandung',
      ),
      ParentChildModel(
        id: 4,
        parentId: 4,
        childId: 5,
        relationship: 'Ibu Kandung',
      ),
    ];

    const events = <EventModel>[
      EventModel(
        id: 1,
        personId: 1,
        eventType: 'Reuni',
        title: 'Halal Bihalal Keluarga Wijaya',
        description: 'Pertemuan tahunan 3 generasi di rumah besar Semarang.',
        eventDate: '2026-03-28',
        eventPlace: 'Semarang',
      ),
      EventModel(
        id: 2,
        personId: 3,
        eventType: 'Pernikahan',
        title: 'Ulang Tahun Pernikahan ke-27',
        description: 'Bambang Wijaya & Rina Kusuma.',
        eventDate: '2026-10-08',
        eventPlace: 'Demak',
      ),
      EventModel(
        id: 3,
        personId: 5,
        eventType: 'Pendidikan',
        title: 'Wisuda Sarjana Informatika',
        description: 'Dimas Pratama Wijaya menyelesaikan studi tepat waktu.',
        eventDate: '2024-08-22',
        eventPlace: 'Semarang',
      ),
    ];

    const activityLogs = <ActivityLogModel>[
      ActivityLogModel(
        id: 1,
        userId: 1,
        activity: 'Menambahkan data anggota Dimas Pratama Wijaya',
      ),
      ActivityLogModel(
        id: 2,
        userId: 1,
        activity: 'Memperbarui relasi pernikahan Bambang & Rina',
      ),
      ActivityLogModel(
        id: 3,
        userId: 1,
        activity: 'Membuat keluarga baru: Keluarga Besar Wijaya',
      ),
    ];

    const photos = <PhotoModel>[
      PhotoModel(
        id: 1,
        personId: 1,
        fileName: 'foto_keluarga_1999.jpg',
        caption: 'Potret keluarga lengkap saat pernikahan Mas Bambang',
        takenAt: '1999-10-08',
      ),
      PhotoModel(
        id: 2,
        personId: 2,
        fileName: 'lebaran_semarang_2025.jpg',
        caption: 'Syawalan bersama Mbah Putri di teras rumah',
        takenAt: '2025-04-02',
      ),
    ];

    const documents = <DocumentModel>[
      DocumentModel(
        id: 1,
        personId: 3,
        documentType: 'Kartu Keluarga',
        documentNumber: '3374011204990001',
        fileName: 'kk_wijaya_terbaru.pdf',
        issuedAt: '2024-01-15',
        description: 'Salinan digital KK keluarga inti Bambang Wijaya.',
      ),
      DocumentModel(
        id: 2,
        personId: 1,
        documentType: 'Sertifikat Arsip',
        documentNumber: 'ARS-WJY-1969',
        fileName: 'buku_nikah_1969.pdf',
        issuedAt: '1969-05-12',
        description: 'Scan buku nikah H. Soekarno Wijaya & Hj. Sri Rahayu.',
      ),
    ];

    const notes = <NoteModel>[
      NoteModel(
        id: 1,
        personId: 1,
        title: 'Pesan Sesepuh',
        content:
            'Jaga selalu tali silaturahmi antar saudara di mana pun berada.',
      ),
      NoteModel(
        id: 2,
        personId: 4,
        title: 'Daftar Kontak Cabang Kendal',
        content:
            'Perlu verifikasi nomor telepon kerabat dari pihak Mbah Putri.',
      ),
    ];

    const addresses = <AddressModel>[
      AddressModel(
        id: 1,
        personId: 2,
        address: 'Jl. Pandanaran No. 45',
        rt: '02',
        rw: '05',
        city: 'Semarang',
        province: 'Jawa Tengah',
        postalCode: '50241',
        country: 'Indonesia',
        isCurrent: true,
      ),
      AddressModel(
        id: 2,
        personId: 3,
        address: 'Jl. Sultan Agung No. 18',
        rt: '04',
        rw: '01',
        city: 'Semarang',
        province: 'Jawa Tengah',
        postalCode: '50232',
        country: 'Indonesia',
        isCurrent: true,
      ),
    ];

    const educations = <EducationModel>[
      EducationModel(
        id: 1,
        personId: 3,
        schoolName: 'Universitas Diponegoro',
        level: 'S1',
        major: 'Teknik Sipil',
        status: 'Lulus',
        startYear: 1990,
        endYear: 1995,
      ),
      EducationModel(
        id: 2,
        personId: 5,
        schoolName: 'Universitas Diponegoro',
        level: 'S1',
        major: 'Informatika',
        status: 'Lulus',
        startYear: 2019,
        endYear: 2024,
      ),
    ];

    const occupations = <OccupationModel>[
      OccupationModel(
        id: 1,
        personId: 3,
        companyName: 'PT Karya Nusantara',
        position: 'Manajer Proyek',
        employmentType: 'Tetap',
        industry: 'Konstruksi',
        startDate: '2005-03-01',
      ),
      OccupationModel(
        id: 2,
        personId: 5,
        companyName: 'Studio Digital Semarang',
        position: 'Flutter Developer',
        employmentType: 'Tetap',
        industry: 'Teknologi',
        startDate: '2024-09-01',
      ),
    ];

    return DashboardSnapshot(
      currentUser: _sampleUser(),
      families: const [family],
      activeFamily: family,
      persons: persons,
      marriages: marriages,
      parentChildLinks: parentChildLinks,
      events: events,
      activityLogs: activityLogs,
      photos: photos,
      documents: documents,
      notes: notes,
      addresses: addresses,
      educations: educations,
      occupations: occupations,
      isFallbackData: true,
    );
  }
}

class FormatUtils {
  FormatUtils._();

  static const List<String> _monthsShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour >= 4 && hour < 11) return 'Selamat Pagi';
    if (hour >= 11 && hour < 15) return 'Selamat Siang';
    if (hour >= 15 && hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  static String initials(String fullName) {
    final cleaned = fullName
        .replaceAll(RegExp(r'^(H\.|Hj\.|Dr\.|Ir\.|Drs\.)\s*', caseSensitive: false), '')
        .trim();
    final parts = cleaned.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  static String formatDate(String? isoDate) {
    if (isoDate == null || isoDate.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(isoDate.trim());
    if (parsed == null) return isoDate;
    return '${parsed.day} ${_monthsShort[parsed.month - 1]} ${parsed.year}';
  }

  static String extractYear(String? isoDate) {
    if (isoDate == null || isoDate.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(isoDate.trim());
    if (parsed != null) return parsed.year.toString();
    final match = RegExp(r'\d{4}').firstMatch(isoDate);
    return match?.group(0) ?? '';
  }

  static String lifespan(PersonModel person) {
    final birth = extractYear(person.birthDate);
    final death = extractYear(person.deathDate);
    if (birth.isEmpty && death.isEmpty) return 'Tahun belum tercatat';
    if (death.isNotEmpty) return '$birth – $death';
    final isAlive = (person.lifeStatus ?? '').toLowerCase() == 'hidup';
    return isAlive ? '$birth – Sekarang' : birth;
  }

  static String genderLabel(String? gender) {
    final g = (gender ?? '').toUpperCase();
    if (g == 'L') return 'Laki-laki';
    if (g == 'P') return 'Perempuan';
    return 'Tidak disebutkan';
  }
}
