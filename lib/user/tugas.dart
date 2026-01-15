import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:intl/intl.dart';

// Model untuk Pegawai
class Employee {
  final String id;
  final String name;
  final List<Task> tasks;

  Employee({required this.id, required this.name, required this.tasks});
}

// Model untuk Tugas
class Task {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  String? imagePath;
  String? endImagePath;
  TaskStatus status;
  DateTime? startTime;
  DateTime? endTime;
  DateTime? photoTakenTime;
  String? takenOverBy; // Siapa yang mengambil alih
  String? takenOverReason; // Alasan pengambilalihan
  String? originalOwner; // Pemilik asli tugas
  String? selectionReason; // Alasan pemilihan tugas tambahan

  Task({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imagePath,
    this.endImagePath,
    this.status = TaskStatus.pending,
    this.startTime,
    this.endTime,
    this.photoTakenTime,
    this.takenOverBy,
    this.takenOverReason,
    this.originalOwner,
    this.selectionReason,
  });

  Task copyWith({
    String? takenOverBy,
    String? takenOverReason,
    String? originalOwner,
    String? selectionReason,
  }) {
    return Task(
      id: id,
      title: title,
      subtitle: subtitle,
      icon: icon,
      imagePath: imagePath,
      endImagePath: endImagePath,
      status: status,
      startTime: startTime,
      endTime: endTime,
      photoTakenTime: photoTakenTime,
      takenOverBy: takenOverBy ?? this.takenOverBy,
      takenOverReason: takenOverReason ?? this.takenOverReason,
      originalOwner: originalOwner ?? this.originalOwner,
      selectionReason: selectionReason ?? this.selectionReason,
    );
  }
}

enum TaskStatus { pending, inProgress, completed }

class TugasKebersihanPage extends StatefulWidget {
  final DateTime? selectedDate;
  final String? userName;

  const TugasKebersihanPage({Key? key, this.selectedDate, this.userName})
    : super(key: key);

  @override
  State<TugasKebersihanPage> createState() => _TugasKebersihanPageState();
}

class _TugasKebersihanPageState extends State<TugasKebersihanPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TaskStatus? selectedStatusFilter;

  final _taskNameController = TextEditingController();
  final _assignedByController = TextEditingController();

  // Daftar pegawai
  List<Employee> employees = [];
  String? detectedUserName;

  List<Task> tasks = [
    Task(
      id: '1',
      title: 'Membersihkan meja rapat',
      subtitle: 'Setiap hari',
      icon: Icons.table_restaurant_rounded,
    ),
    Task(
      id: '2',
      title: 'Membersihkan meja kerja kepala',
      subtitle: 'Setiap hari',
      icon: Icons.desk_rounded,
    ),
    Task(
      id: '3',
      title: 'Menyapu lantai kantor',
      subtitle: 'Setiap hari',
      icon: Icons.cleaning_services_rounded,
    ),
    Task(
      id: '4',
      title: 'Mengepel ruang rapat',
      subtitle: 'Setiap hari',
      icon: Icons.water_drop_rounded,
    ),
    Task(
      id: '5',
      title: 'Membersihkan jendela',
      subtitle: 'Setiap hari',
      icon: Icons.window_rounded,
    ),
    Task(
      id: '6',
      title: 'Merapikan ruang arsip',
      subtitle: 'Setiap hari',
      icon: Icons.folder_rounded,
    ),
    Task(
      id: '7',
      title: 'Membersihkan toilet',
      subtitle: 'Setiap hari',
      icon: Icons.wc_rounded,
    ),
    Task(
      id: '8',
      title: 'Menyiram tanaman',
      subtitle: 'Setiap hari',
      icon: Icons.local_florist_rounded,
    ),
  ];

  // List untuk tugas tambahan
  List<Task> additionalTasks = [];

  List<Task> get pendingTasks =>
      tasks.where((t) => t.status == TaskStatus.pending).toList();
  List<Task> get inProgressTasks =>
      tasks.where((t) => t.status == TaskStatus.inProgress).toList();
  List<Task> get completedTasks =>
      tasks.where((t) => t.status == TaskStatus.completed).toList();

  // Getter untuk tugas tambahan
  List<Task> get additionalPendingTasks =>
      additionalTasks.where((t) => t.status == TaskStatus.pending).toList();
  List<Task> get additionalInProgressTasks =>
      additionalTasks.where((t) => t.status == TaskStatus.inProgress).toList();
  List<Task> get additionalCompletedTasks =>
      additionalTasks.where((t) => t.status == TaskStatus.completed).toList();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
    _initializeAndLoadData();
  }

  Future<void> _initializeAndLoadData() async {
    await _detectAndInitializeUser();
    if (mounted) {}
  }

  Future<void> _detectAndInitializeUser() async {
    try {
      String? userNameToUse = widget.userName;

      // Using provided userName or empty string
      if (userNameToUse == null || userNameToUse.isEmpty) {
        userNameToUse = '';
      }

      if (mounted && userNameToUse.isNotEmpty) {
        setState(() {
          detectedUserName = userNameToUse;
        });
        print('[TUGAS] Detected user: $detectedUserName');
      }

      _initializeEmployees();
    } catch (e) {
      print('[ERROR] Failed to detect user: $e');
      _initializeEmployees();
    }
  }

  void _initializeEmployees() {
    // Initialize all employees
    final allEmployees = [
      // GEMPUR
      Employee(
        id: '1',
        name: 'Gempur',
        tasks: [
          // Teras
          Task(
            id: 'g1',
            title: 'Menyapu teras',
            subtitle: 'Bagian: Teras',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g2',
            title: 'Mengepel teras',
            subtitle: 'Bagian: Teras',
            icon: Icons.water_drop_rounded,
          ),
          Task(
            id: 'g3',
            title: 'Menjaga kebersihan keset',
            subtitle: 'Bagian: Teras',
            icon: Icons.cleaning_services_rounded,
          ),
          // Lobby
          Task(
            id: 'g4',
            title: 'Membersihkan kaca jendela lobby',
            subtitle: 'Bagian: Lobby',
            icon: Icons.window_rounded,
          ),
          Task(
            id: 'g5',
            title: 'Membersihkan pintu lobby',
            subtitle: 'Bagian: Lobby',
            icon: Icons.door_front_door_rounded,
          ),
          Task(
            id: 'g6',
            title: 'Menyapu lobby',
            subtitle: 'Bagian: Lobby',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g7',
            title: 'Mengepel lobby',
            subtitle: 'Bagian: Lobby',
            icon: Icons.water_drop_rounded,
          ),
          // Ruang Laktasi
          Task(
            id: 'g8',
            title: 'Menyapu ruang laktasi',
            subtitle: 'Bagian: Ruang Laktasi',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g9',
            title: 'Mengepel ruang laktasi',
            subtitle: 'Bagian: Ruang Laktasi',
            icon: Icons.water_drop_rounded,
          ),
          // Ruang Rapat
          Task(
            id: 'g10',
            title: 'Menyapu ruang rapat',
            subtitle: 'Bagian: Ruang Rapat',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g11',
            title: 'Mengepel ruang rapat',
            subtitle: 'Bagian: Ruang Rapat',
            icon: Icons.water_drop_rounded,
          ),
          Task(
            id: 'g12',
            title: 'Membersihkan meja pimpinan rapat',
            subtitle: 'Bagian: Ruang Rapat',
            icon: Icons.table_restaurant_rounded,
          ),
          // Ruang Kepala
          Task(
            id: 'g13',
            title: 'Menyapu ruang kepala',
            subtitle: 'Bagian: Ruang Kepala',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g14',
            title: 'Mengepel ruang kepala',
            subtitle: 'Bagian: Ruang Kepala',
            icon: Icons.water_drop_rounded,
          ),
          Task(
            id: 'g15',
            title: 'Membersihkan meja rapat',
            subtitle: 'Bagian: Ruang Kepala',
            icon: Icons.table_restaurant_rounded,
          ),
          Task(
            id: 'g16',
            title: 'Membersihkan meja kerja kepala',
            subtitle: 'Bagian: Ruang Kepala',
            icon: Icons.desk_rounded,
          ),
          Task(
            id: 'g17',
            title: 'Membersihkan jendela kaca',
            subtitle: 'Bagian: Ruang Kepala',
            icon: Icons.window_rounded,
          ),
          Task(
            id: 'g18',
            title: 'Membersihkan kamar mandi kepala',
            subtitle: 'Bagian: Kamar Mandi Kepala',
            icon: Icons.wc_rounded,
          ),
          // Ruang TU
          Task(
            id: 'g19',
            title: 'Membersihkan ruang TU',
            subtitle: 'Bagian: Ruang Tata Usaha (TU)',
            icon: Icons.business_rounded,
          ),
          // Kamar Mandi Pegawai Lantai 1
          Task(
            id: 'g20',
            title: 'Menyikat lantai kamar mandi',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 1',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g21',
            title: 'Menyikat dinding kamar mandi',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 1',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'g22',
            title: 'Menyikat kloset',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 1',
            icon: Icons.wc_rounded,
          ),
          Task(
            id: 'g23',
            title: 'Membersihkan wastafel',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 1',
            icon: Icons.water_drop_rounded,
          ),
        ],
      ),
      // JOKO
      Employee(
        id: '2',
        name: 'Joko',
        tasks: [
          // Kamar Mandi Tamu
          Task(
            id: 'j1',
            title: 'Menyikat lantai',
            subtitle: 'Bagian: Kamar Mandi Tamu/Diffable',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'j2',
            title: 'Menyikat dinding',
            subtitle: 'Bagian: Kamar Mandi Tamu/Diffable',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'j3',
            title: 'Menyikat kloset',
            subtitle: 'Bagian: Kamar Mandi Tamu/Diffable',
            icon: Icons.wc_rounded,
          ),
          Task(
            id: 'j4',
            title: 'Membersihkan wastafel',
            subtitle: 'Bagian: Kamar Mandi Tamu/Diffable',
            icon: Icons.water_drop_rounded,
          ),
          // Tangga
          Task(
            id: 'j5',
            title: 'Membersihkan tangga',
            subtitle: 'Bagian: Tangga',
            icon: Icons.stairs_rounded,
          ),
          // Ruang Kerja Teknis
          Task(
            id: 'j6',
            title: 'Membersihkan jendela kaca ruang teknis',
            subtitle: 'Bagian: Ruang Kerja Teknis',
            icon: Icons.window_rounded,
          ),
          Task(
            id: 'j7',
            title: 'Menyapu ruang teknis',
            subtitle: 'Bagian: Ruang Kerja Teknis',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'j8',
            title: 'Mengepel ruang teknis',
            subtitle: 'Bagian: Ruang Kerja Teknis',
            icon: Icons.water_drop_rounded,
          ),
          // Kamar Mandi Pegawai Lantai 2
          Task(
            id: 'j9',
            title: 'Menyikat lantai kamar mandi',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 2',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'j10',
            title: 'Menyikat dinding kamar mandi',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 2',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'j11',
            title: 'Menyikat kloset',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 2',
            icon: Icons.wc_rounded,
          ),
          Task(
            id: 'j12',
            title: 'Membersihkan wastafel',
            subtitle: 'Bagian: Kamar Mandi Pegawai Lantai 2',
            icon: Icons.water_drop_rounded,
          ),
        ],
      ),
      // BUDI
      Employee(
        id: '3',
        name: 'Budi',
        tasks: [
          // Halaman Depan
          Task(
            id: 'b1',
            title: 'Menyapu halaman depan',
            subtitle: 'Bagian: Halaman Depan (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Halaman Belakang dan Samping
          Task(
            id: 'b2',
            title: 'Menyapu halaman belakang',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'b3',
            title: 'Menyapu halaman samping',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Lobby Malam
          Task(
            id: 'b4',
            title: 'Membersihkan meja lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          Task(
            id: 'b5',
            title: 'Membersihkan lemari lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.storage_rounded,
          ),
          Task(
            id: 'b6',
            title: 'Membersihkan meja tunggu',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          // Area Kantor
          Task(
            id: 'b7',
            title: 'Menjaga keamanan lingkungan kantor',
            subtitle: 'Bagian: Area Kantor (Pagi dan Malam)',
            icon: Icons.security_rounded,
          ),
        ],
      ),
      // HERU
      Employee(
        id: '4',
        name: 'Heru',
        tasks: [
          // Halaman Depan
          Task(
            id: 'h1',
            title: 'Menyapu halaman depan',
            subtitle: 'Bagian: Halaman Depan (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Halaman Belakang dan Samping
          Task(
            id: 'h2',
            title: 'Menyapu halaman belakang',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 'h3',
            title: 'Menyapu halaman samping',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Lobby Malam
          Task(
            id: 'h4',
            title: 'Membersihkan meja lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          Task(
            id: 'h5',
            title: 'Membersihkan lemari lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.storage_rounded,
          ),
          Task(
            id: 'h6',
            title: 'Membersihkan meja tunggu',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          // Area Kantor
          Task(
            id: 'h7',
            title: 'Menjaga keamanan lingkungan kantor',
            subtitle: 'Bagian: Area Kantor (Pagi dan Malam)',
            icon: Icons.security_rounded,
          ),
        ],
      ),
      // TRIYONO
      Employee(
        id: '5',
        name: 'Triyono',
        tasks: [
          // Halaman Depan
          Task(
            id: 't1',
            title: 'Menyapu halaman depan',
            subtitle: 'Bagian: Halaman Depan (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Halaman Belakang dan Samping
          Task(
            id: 't2',
            title: 'Menyapu halaman belakang',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          Task(
            id: 't3',
            title: 'Menyapu halaman samping',
            subtitle: 'Bagian: Halaman Belakang dan Samping (Pagi)',
            icon: Icons.cleaning_services_rounded,
          ),
          // Lobby Malam
          Task(
            id: 't4',
            title: 'Membersihkan meja lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          Task(
            id: 't5',
            title: 'Membersihkan lemari lobby',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.storage_rounded,
          ),
          Task(
            id: 't6',
            title: 'Membersihkan meja tunggu',
            subtitle: 'Bagian: Lobby (Malam)',
            icon: Icons.table_restaurant_rounded,
          ),
          // Area Kantor
          Task(
            id: 't7',
            title: 'Menjaga keamanan lingkungan kantor',
            subtitle: 'Bagian: Area Kantor (Pagi dan Malam)',
            icon: Icons.security_rounded,
          ),
        ],
      ),
    ];

    // Filter tasks berdasarkan user yang login
    if (detectedUserName != null && detectedUserName!.isNotEmpty) {
      final String lowerDetectedName = detectedUserName!.toLowerCase();
      final matchedEmployee = allEmployees.firstWhere(
        (emp) => emp.name.toLowerCase() == lowerDetectedName,
        orElse: () => Employee(id: '0', name: '', tasks: []),
      );

      if (matchedEmployee.id != '0') {
        tasks = matchedEmployee.tasks;
        print(
          '[TUGAS] Loaded ${tasks.length} tasks for user: $detectedUserName',
        );
      } else {
        tasks = [];
        print('[TUGAS] No matching employee found for: $detectedUserName');
      }
    } else {
      // Jika tidak bisa detect user, tampilkan tugas kosong
      tasks = [];
      print('[TUGAS] No user detected, showing empty tasks');
    }

    employees = allEmployees;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _taskNameController.dispose();
    _assignedByController.dispose();
    super.dispose();
  }

  int get totalTasks => tasks.length;
  int get completedCount => completedTasks.length;
  int get pendingCount => pendingTasks.length + inProgressTasks.length;

  // Stats untuk tugas tambahan
  int get totalAdditionalTasks => additionalTasks.length;
  int get additionalCompletedCount => additionalCompletedTasks.length;
  int get additionalPendingCount =>
      additionalPendingTasks.length + additionalInProgressTasks.length;

  double get completionPercentage {
    if (totalTasks == 0) return 0;
    return (completedCount / totalTasks * 100);
  }

  // Helper method untuk extract bagian dari subtitle
  String _extractBagian(String subtitle) {
    // Format: "Bagian: Xxx" atau "Setiap hari"
    if (subtitle.contains('Bagian:')) {
      return subtitle.replaceAll('Bagian:', '').trim();
    }
    return 'Lainnya';
  }

  // Helper method untuk group tasks by bagian
  Map<String, List<Task>> _groupTasksByBagian(List<Task> taskList) {
    Map<String, List<Task>> grouped = {};
    for (var task in taskList) {
      String bagian = _extractBagian(task.subtitle);
      if (!grouped.containsKey(bagian)) {
        grouped[bagian] = [];
      }
      grouped[bagian]!.add(task);
    }
    return grouped;
  }

  Future<void> _startTask(Task task) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image != null && mounted) {
        setState(() {
          task.imagePath = image.path;
          task.status = TaskStatus.inProgress;
          task.startTime = DateTime.now();
          task.photoTakenTime = DateTime.now();
        });

        print('[LOCAL] Task started: ${task.id}');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('✅ Tugas dimulai! Data tersimpan lokal'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e, stackTrace) {
      print('[ERROR] Exception: $e');
      print('[STACKTRACE] $stackTrace');
      if (mounted) {
        _showCameraErrorDialog(
          'Kesalahan',
          'Terjadi kesalahan saat membuka kamera.\n$e',
        );
      }
    }
  }

  void _showCameraErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeTask(Task task) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (image != null && mounted) {
        setState(() {
          task.endImagePath = image.path;
          task.status = TaskStatus.completed;
          task.endTime = DateTime.now();
          task.photoTakenTime = DateTime.now();
        });

        print('[LOCAL] Task completed: ${task.id}');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('🎉 Selamat! Tugas diselesaikan'),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('[ERROR] Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('❌ Error buka kamera'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetTask(Task task) {
    setState(() {
      task.status = TaskStatus.pending;
      task.imagePath = null;
      task.endImagePath = null;
      task.startTime = null;
      task.endTime = null;
      task.photoTakenTime = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('↻ Tugas direset'),
        backgroundColor: const Color(0xFF6B7280),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  /// Convert file foto ke Base64 string
  Future<String?> _fileToBase64(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        print('[ERROR] File tidak ditemukan: $filePath');
        return null;
      }

      var bytes = await file.readAsBytes();
      print(
        '[INFO] Ukuran foto original: ${(bytes.length / 1024).toStringAsFixed(2)} KB',
      );

      // Limit ukuran maksimal 250KB untuk prevent Firestore overflow
      if (bytes.length > 250000) {
        // Simple compression: potong size jadi 70%
        bytes = bytes.sublist(0, (bytes.length * 0.7).toInt());
        print(
          '[INFO] Ukuran foto setelah compress: ${(bytes.length / 1024).toStringAsFixed(2)} KB',
        );
      }

      return base64Encode(bytes);
    } catch (e) {
      print('[ERROR] Gagal convert file ke Base64: $e');
      return null;
    }
  }

  /// Convert Base64 ke file dan simpan di lokal
  Future<String?> _saveBase64ToFile(
    String base64String,
    String taskId,
    String photoType,
  ) async {
    try {
      final bytes = base64Decode(base64String);
      final dir = await Directory.systemTemp.createTemp();
      final file = File(
        '${dir.path}/task_${taskId}_${photoType}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await file.writeAsBytes(bytes);
      print('[SUCCESS] Base64 disimpan ke file: ${file.path}');
      return file.path;
    } catch (e) {
      print('[ERROR] Gagal simpan Base64 ke file: $e');
      return null;
    }
  }

  /// Parse status string ke TaskStatus enum
  TaskStatus _parseTaskStatus(String statusStr) {
    switch (statusStr) {
      case 'inProgress':
        return TaskStatus.inProgress;
      case 'completed':
        return TaskStatus.completed;
      default:
        return TaskStatus.pending;
    }
  }

  // Fungsi untuk menampilkan popup pengambilalihan tugas
  void _showTaskTakeoverDialog() {
    showDialog(
      context: context,
      builder: (context) => TaskTakeoverDialog(
        employees: employees,
        onTasksSelected: (selectedTasks) {
          setState(() {
            additionalTasks.addAll(selectedTasks);
          });

          // Pindah ke tab tugas tambahan
          _tabController.animateTo(1);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '✅ ${selectedTasks.length} tugas berhasil diambil alih',
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                children: [
                  // Title dan back button
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tugas Kebersihan',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.selectedDate != null
                                  ? DateFormat(
                                      'EEEE, d MMM yyyy',
                                    ).format(widget.selectedDate!)
                                  : DateFormat(
                                      'EEEE, d MMM yyyy',
                                    ).format(DateTime.now()),
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Card Pilih Tugas - Klik untuk popup
                  GestureDetector(
                    onTap: _showTaskTakeoverDialog,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.checklist_rounded,
                            color: Color(0xFF6366F1),
                            size: 24,
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Pilih Tugas Wajib Anda',
                            style: TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Tabs
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _tabController.animateTo(0),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: _tabController.index == 0
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF8B5CF6),
                                        Color(0xFF6366F1),
                                      ],
                                    )
                                  : null,
                              color: _tabController.index == 0
                                  ? null
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: _tabController.index == 0
                                  ? [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF6366F1,
                                        ).withOpacity(0.4),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.assignment_outlined,
                                  size: 18,
                                  color: _tabController.index == 0
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.6),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tugas Wajib',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: _tabController.index == 0
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _tabController.index == 0
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _tabController.animateTo(1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              gradient: _tabController.index == 1
                                  ? const LinearGradient(
                                      colors: [
                                        Color(0xFF8B5CF6),
                                        Color(0xFF6366F1),
                                      ],
                                    )
                                  : null,
                              color: _tabController.index == 1
                                  ? null
                                  : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: _tabController.index == 1
                                  ? [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF6366F1,
                                        ).withOpacity(0.4),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_task_rounded,
                                  size: 18,
                                  color: _tabController.index == 1
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.6),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tugas Tambah...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: _tabController.index == 1
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                    color: _tabController.index == 1
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Statistik Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      _tabController.index == 0
                          ? 'Tugas Wajib'
                          : 'Tugas Tambahan',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.format_list_bulleted_rounded,
                          _tabController.index == 0
                              ? totalTasks.toString()
                              : totalAdditionalTasks.toString(),
                          'Total',
                          const Color(0xFF6366F1),
                        ),
                        _buildStatItem(
                          Icons.check_circle_rounded,
                          _tabController.index == 0
                              ? completedCount.toString()
                              : additionalCompletedCount.toString(),
                          'Selesai',
                          const Color(0xFF10B981),
                        ),
                        _buildStatItem(
                          Icons.pending_actions_rounded,
                          _tabController.index == 0
                              ? pendingCount.toString()
                              : additionalPendingCount.toString(),
                          'Belum',
                          const Color(0xFFF59E0B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Content dengan TabBarView
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [_buildTaskList(), _buildAdditionalTaskList()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
            height: 1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTaskList() {
    // Filter tugas berdasarkan status yang dipilih
    List<Task> filteredTasks = selectedStatusFilter == null
        ? tasks
        : tasks.where((t) => t.status == selectedStatusFilter).toList();

    return Column(
      children: [
        // Filter Status Horizontal
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterButton(
                  label: 'Semua (${tasks.length})',
                  isActive: selectedStatusFilter == null,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = null;
                    });
                  },
                  icon: Icons.list_rounded,
                  color: const Color(0xFF6366F1),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Pending (${pendingTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.pending,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.pending;
                    });
                  },
                  icon: Icons.schedule_rounded,
                  color: const Color(0xFF6366F1),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Dikerjakan (${inProgressTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.inProgress,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.inProgress;
                    });
                  },
                  icon: Icons.hourglass_bottom_rounded,
                  color: const Color(0xFFF59E0B),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Selesai (${completedTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.completed,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.completed;
                    });
                  },
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
        ),
        // Daftar tugas
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (filteredTasks.isEmpty) ...[
                _buildEmptyFilterState(),
              ] else ...[
                if (selectedStatusFilter == null) ...[
                  // Tampilkan semua tugas dikelompokkan by bagian
                  ..._buildGroupedTasksByBagian(tasks),
                  const SizedBox(height: 24),
                ] else ...[
                  // Tampilkan hanya tugas dengan status yang dipilih, dikelompokkan by bagian
                  ..._buildGroupedTasksByBagian(filteredTasks),
                  const SizedBox(height: 24),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  // Method untuk build tasks dikelompokkan by bagian
  List<Widget> _buildGroupedTasksByBagian(List<Task> taskList) {
    final grouped = _groupTasksByBagian(taskList);
    List<Widget> widgets = [];

    for (var bagian in grouped.keys) {
      final bagianTasks = grouped[bagian]!;
      widgets.add(_buildSectionHeader(bagian, bagianTasks.length));
      widgets.add(const SizedBox(height: 12));
      widgets.addAll(
        bagianTasks.map((task) => _buildTaskCard(task, task.status)),
      );
      widgets.add(const SizedBox(height: 24));
    }

    return widgets;
  }

  Widget _buildAdditionalTaskList() {
    // Filter tugas tambahan berdasarkan status yang dipilih
    List<Task> filteredAdditionalTasks = selectedStatusFilter == null
        ? additionalTasks
        : additionalTasks
              .where((t) => t.status == selectedStatusFilter)
              .toList();

    return Column(
      children: [
        // Filter Status Horizontal
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterButton(
                  label: 'Semua (${additionalTasks.length})',
                  isActive: selectedStatusFilter == null,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = null;
                    });
                  },
                  icon: Icons.list_rounded,
                  color: const Color(0xFF6366F1),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Pending (${additionalPendingTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.pending,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.pending;
                    });
                  },
                  icon: Icons.schedule_rounded,
                  color: const Color(0xFF6366F1),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Dikerjakan (${additionalInProgressTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.inProgress,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.inProgress;
                    });
                  },
                  icon: Icons.hourglass_bottom_rounded,
                  color: const Color(0xFFF59E0B),
                ),
                const SizedBox(width: 8),
                _buildFilterButton(
                  label: 'Selesai (${additionalCompletedTasks.length})',
                  isActive: selectedStatusFilter == TaskStatus.completed,
                  onTap: () {
                    setState(() {
                      selectedStatusFilter = TaskStatus.completed;
                    });
                  },
                  icon: Icons.check_circle_rounded,
                  color: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
        ),
        // Daftar tugas atau empty state
        Expanded(
          child: additionalTasks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_task_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Belum ada tugas tambahan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ambil alih tugas pegawai lain atau\ntambahkan tugas baru',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        // Button Tambah Tugas
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _showAddTaskBottomSheet,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6366F1),
                                    Color(0xFF8B5CF6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF6366F1,
                                    ).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Tambah Tugas Baru',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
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
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (filteredAdditionalTasks.isEmpty) ...[
                      _buildEmptyFilterState(),
                    ] else ...[
                      if (selectedStatusFilter == null) ...[
                        // Tampilkan semua tugas dengan section headers
                        if (additionalPendingTasks.isNotEmpty) ...[
                          _buildSectionHeader(
                            '📋 Menunggu',
                            additionalPendingTasks.length,
                          ),
                          const SizedBox(height: 12),
                          ...additionalPendingTasks.map(
                            (task) => _buildTaskCard(
                              task,
                              TaskStatus.pending,
                              isAdditionalTask: true,
                              selectedReason: task.selectionReason,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (additionalInProgressTasks.isNotEmpty) ...[
                          _buildSectionHeader(
                            '⏳ Sedang Dikerjakan',
                            additionalInProgressTasks.length,
                          ),
                          const SizedBox(height: 12),
                          ...additionalInProgressTasks.map(
                            (task) => _buildTaskCard(
                              task,
                              TaskStatus.inProgress,
                              isAdditionalTask: true,
                              selectedReason: task.selectionReason,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                        if (additionalCompletedTasks.isNotEmpty) ...[
                          _buildSectionHeader(
                            '✅ Selesai',
                            additionalCompletedTasks.length,
                          ),
                          const SizedBox(height: 12),
                          ...additionalCompletedTasks.map(
                            (task) => _buildTaskCard(
                              task,
                              TaskStatus.completed,
                              isAdditionalTask: true,
                              selectedReason: task.selectionReason,
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ] else ...[
                        // Tampilkan hanya tugas dengan status yang dipilih
                        ...filteredAdditionalTasks.map(
                          (task) => _buildTaskCard(
                            task,
                            selectedStatusFilter!,
                            isAdditionalTask: true,
                            selectedReason: task.selectionReason,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ],
                    // Button Tambah Tugas di bawah list
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _showAddTaskBottomSheet,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Tambah Tugas Baru',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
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
      ],
    );
  }

  Widget _buildFilterButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    required IconData icon,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: isActive
                ? LinearGradient(colors: [color.withOpacity(0.8), color])
                : null,
            color: isActive ? null : Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: color.withOpacity(0.3), width: 1.5)
                : Border.all(color: Colors.grey[300]!, width: 1),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyFilterState() {
    String filterLabel = selectedStatusFilter == null
        ? 'tugas'
        : selectedStatusFilter == TaskStatus.pending
        ? 'tugas yang pending'
        : selectedStatusFilter == TaskStatus.inProgress
        ? 'tugas yang sedang dikerjakan'
        : 'tugas yang sudah selesai';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF6366F1).withOpacity(0.2),
                    const Color(0xFF8B5CF6).withOpacity(0.2),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inbox_rounded,
                size: 40,
                color: Color(0xFF6366F1),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada $filterLabel',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Mulai tugas untuk melihatnya di sini',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(
    Task task,
    TaskStatus status, {
    bool isAdditionalTask = false,
    String? selectedReason,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan icon dan judul
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: status == TaskStatus.completed
                          ? [const Color(0xFF10B981), const Color(0xFF059669)]
                          : status == TaskStatus.inProgress
                          ? [const Color(0xFFF59E0B), const Color(0xFFD97706)]
                          : [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(task.icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 13,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 3),
                          Text(
                            task.subtitle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Status badge
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: status == TaskStatus.completed
                    ? const Color(0xFFD1FAE5)
                    : status == TaskStatus.inProgress
                    ? const Color(0xFFFEF3C7)
                    : const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    status == TaskStatus.completed
                        ? Icons.check_circle_rounded
                        : status == TaskStatus.inProgress
                        ? Icons.hourglass_bottom_rounded
                        : Icons.schedule_rounded,
                    size: 14,
                    color: status == TaskStatus.completed
                        ? const Color(0xFF059669)
                        : status == TaskStatus.inProgress
                        ? const Color(0xFFD97706)
                        : const Color(0xFF6366F1),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    status == TaskStatus.completed
                        ? 'Selesai'
                        : status == TaskStatus.inProgress
                        ? 'Sedang Dikerjakan'
                        : 'Pending',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: status == TaskStatus.completed
                          ? const Color(0xFF059669)
                          : status == TaskStatus.inProgress
                          ? const Color(0xFFD97706)
                          : const Color(0xFF6366F1),
                    ),
                  ),
                ],
              ),
            ),

            // Info Dikerjakan Oleh atau Tugas Milik (untuk tugas selesai atau sedang dikerjakan)
            if (status == TaskStatus.completed ||
                status == TaskStatus.inProgress) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E7FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF6366F1).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.person_rounded,
                          size: 16,
                          color: Color(0xFF6366F1),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            task.takenOverBy != null &&
                                    task.takenOverBy!.isNotEmpty
                                ? 'Dikerjakan oleh: ${task.takenOverBy}'
                                : task.originalOwner != null &&
                                      task.originalOwner!.isNotEmpty
                                ? 'Tugas milik: ${task.originalOwner}'
                                : 'Tugas milik: Sistem',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6366F1),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Alasan pemilihan untuk tugas tambahan
                    if (isAdditionalTask &&
                        selectedReason != null &&
                        selectedReason.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 16,
                            color: Color(0xFF6366F1),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Alasan: $selectedReason',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6366F1),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // Foto jika ada - Side by side layout
            if (task.imagePath != null || task.endImagePath != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFD1FAE5), Color(0xFFECFDF5)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        const Icon(
                          Icons.image_rounded,
                          size: 18,
                          color: Color(0xFF059669),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Dokumentasi Foto',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Photo grid 2 columns
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Foto Mulai
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              if (task.imagePath != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(task.imagePath!),
                                    height: 140,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              else
                                Container(
                                  height: 140,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              const Text(
                                'Foto Mulai',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF059669),
                                ),
                              ),
                              if (task.startTime != null)
                                Text(
                                  'Pukul ${DateFormat('HH:mm').format(task.startTime!)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0EA5E9),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Foto Selesai
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              if (task.endImagePath != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(task.endImagePath!),
                                    height: 140,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              else if (status == TaskStatus.completed)
                                Container(
                                  height: 140,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  ),
                                )
                              else
                                Container(
                                  height: 140,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Belum\nSelesai',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              const Text(
                                'Foto Selesai',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF059669),
                                ),
                              ),
                              if (task.endTime != null)
                                Text(
                                  'Pukul ${DateFormat('HH:mm').format(task.endTime!)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            // Time info
            if (status == TaskStatus.inProgress && task.startTime != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dimulai ${DateFormat('HH:mm').format(task.startTime!)}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFFD97706),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Buttons
            const SizedBox(height: 16),
            if (status == TaskStatus.pending)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: _buildButton(
                  label: 'Mulai Tugas',
                  icon: Icons.play_arrow_rounded,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  onTap: () => _startTask(task),
                ),
              ),
            if (status == TaskStatus.inProgress) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: _buildButton(
                  label: 'Selesai',
                  icon: Icons.check_rounded,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  onTap: () => _completeTask(task),
                ),
              ),
            ],
            if (status == TaskStatus.completed) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF059669).withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 22,
                        color: Color(0xFF059669),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Selesai',
                        style: TextStyle(
                          color: Color(0xFF059669),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!, width: 1),
          ),
          child: Icon(icon, color: Colors.grey[700], size: 18),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.task_alt_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Tidak ada tugas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Semua tugas telah selesai!',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyAdditionalTasks() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_task_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada tugas tambahan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Tugas tambahan akan muncul di sini',
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTaskBottomSheet() {
    _taskNameController.clear();
    _assignedByController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Tambah Tugas Baru',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Field Nama Tugas
            Text(
              'Nama Tugas',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _taskNameController,
              decoration: InputDecoration(
                hintText: 'Contoh: Membersihkan gudang...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: const Icon(
                  Icons.assignment_rounded,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6366F1),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Field Ditugaskan oleh
            Text(
              'Ditugaskan oleh',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _assignedByController,
              decoration: InputDecoration(
                hintText: 'Nama atau bagian...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF6366F1),
                  size: 20,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6366F1),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_taskNameController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              '⚠️ Nama tugas tidak boleh kosong',
                            ),
                            backgroundColor: Colors.orange,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        return;
                      }

                      // Buat tugas baru
                      final newTask = Task(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: _taskNameController.text.trim(),
                        subtitle: _assignedByController.text.trim().isEmpty
                            ? 'Tidak ditentukan'
                            : _assignedByController.text.trim(),
                        icon: Icons.task_alt_rounded,
                        status: TaskStatus.pending,
                      );

                      setState(() {
                        additionalTasks.add(newTask);
                      });

                      Navigator.pop(context);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text(
                            '✅ Tugas baru berhasil ditambahkan',
                          ),
                          backgroundColor: const Color(0xFF10B981),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        ),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      child: const Center(
                        child: Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTaskDialog() {
    _taskNameController.clear();
    _assignedByController.clear();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Tambah Tugas Baru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Field Nama Tugas
              Text(
                'Nama Tugas',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _taskNameController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Membersihkan gudang...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(
                    Icons.assignment_rounded,
                    color: Color(0xFF6366F1),
                    size: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF6366F1),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Field Ditugaskan oleh
              Text(
                'Ditugaskan oleh',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _assignedByController,
                decoration: InputDecoration(
                  hintText: 'Nama atau bagian...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF6366F1),
                    size: 20,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF6366F1),
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Center(
                            child: Text(
                              'Batal',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          if (_taskNameController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  '⚠️ Nama tugas tidak boleh kosong',
                                ),
                                backgroundColor: Colors.orange,
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            return;
                          }

                          // Buat tugas baru
                          final newTask = Task(
                            id: DateTime.now().millisecondsSinceEpoch
                                .toString(),
                            title: _taskNameController.text.trim(),
                            subtitle: _assignedByController.text.trim().isEmpty
                                ? 'Tidak ditentukan'
                                : _assignedByController.text.trim(),
                            icon: Icons.task_alt_rounded,
                            status: TaskStatus.pending,
                          );

                          setState(() {
                            additionalTasks.add(newTask);
                          });

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                '✅ Tugas baru berhasil ditambahkan',
                              ),
                              backgroundColor: const Color(0xFF10B981),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                          child: const Center(
                            child: Text(
                              'Simpan',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Task Takeover Dialog
class TaskTakeoverDialog extends StatefulWidget {
  final List<Employee> employees;
  final Function(List<Task>) onTasksSelected;

  const TaskTakeoverDialog({
    Key? key,
    required this.employees,
    required this.onTasksSelected,
  }) : super(key: key);

  @override
  State<TaskTakeoverDialog> createState() => _TaskTakeoverDialogState();
}

class _TaskTakeoverDialogState extends State<TaskTakeoverDialog> {
  Map<String, bool> selectedTasks = {};
  String? commonReason;
  Employee? selectedEmployee;

  @override
  void initState() {
    super.initState();
    if (widget.employees.isNotEmpty) {
      selectedEmployee = widget.employees.first;
    }
  }

  void _showCommonReasonDialog() {
    TextEditingController reasonController = TextEditingController(
      text: commonReason ?? '',
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Alasan Ambil Alih Tugas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jelaskan alasan Anda mengambil alih tugas yang dipilih',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonController,
                maxLines: 4,
                minLines: 3,
                decoration: InputDecoration(
                  hintText: 'Masukkan alasan...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: Color(0xFF6366F1),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  commonReason = reasonController.text;
                });
                Navigator.pop(context);
              },
              child: const Text(
                'Simpan',
                style: TextStyle(
                  color: Color(0xFF6366F1),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: MediaQuery.of(context).size.width * 1,
        constraints: const BoxConstraints(maxHeight: 650),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.swap_horiz_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Ambil Alih Tugas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Dropdown Pilih Pegawai
            Text(
              'Pilih Pegawai',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<Employee>(
                isExpanded: true,
                underline: const SizedBox(),
                value: selectedEmployee,
                onChanged: (Employee? newValue) {
                  setState(() {
                    selectedEmployee = newValue;
                    selectedTasks.clear();
                  });
                },
                items: widget.employees.map<DropdownMenuItem<Employee>>((
                  Employee employee,
                ) {
                  return DropdownMenuItem<Employee>(
                    value: employee,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_rounded,
                          color: Color(0xFF6366F1),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          employee.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Tugas dari Pegawai yang Dipilih
            if (selectedEmployee != null) ...[
              Text(
                'Tugas ${selectedEmployee!.name}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: () {
                      // Group tasks by bagian
                      Map<String, List<Task>> tasksByBagian = {};
                      for (var task in selectedEmployee!.tasks) {
                        final bagian = task.subtitle;
                        tasksByBagian.putIfAbsent(bagian, () => []);
                        tasksByBagian[bagian]!.add(task);
                      }

                      List<Widget> widgets = [];
                      tasksByBagian.forEach((bagian, tasks) {
                        // Add bagian header
                        widgets.add(
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4, top: 6),
                            child: Text(
                              bagian,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF6366F1),
                              ),
                            ),
                          ),
                        );

                        // Add tasks for this bagian
                        for (var task in tasks) {
                          final taskKey = '${selectedEmployee!.id}_${task.id}';
                          final isChecked = selectedTasks[taskKey] ?? false;

                          widgets.add(
                            Container(
                              margin: const EdgeInsets.only(bottom: 9),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isChecked
                                      ? const Color(0xFF6366F1)
                                      : Colors.grey[300]!,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                color: isChecked
                                    ? const Color(0xFF6366F1).withOpacity(0.05)
                                    : Colors.white,
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 20,
                                    child: Checkbox(
                                      value: isChecked,
                                      onChanged: (value) {
                                        setState(() {
                                          selectedTasks[taskKey] =
                                              value ?? false;
                                        });
                                      },
                                      activeColor: const Color(0xFF6366F1),
                                      side: const BorderSide(
                                        color: Color(0xFF6366F1),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      task.title,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                      });

                      return widgets;
                    }(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Button Isi Alasan
              GestureDetector(
                onTap: _showCommonReasonDialog,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Center(
                    child: Text(
                      'Isi Alasan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Warning Message - Only show if there are checked tasks but no reason
              if (selectedTasks.values.contains(true) &&
                  (commonReason == null || commonReason!.isEmpty))
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    border: Border.all(color: Colors.orange[200]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_rounded,
                        color: Colors.orange[600],
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Isi alasan sebelum mengklik Ambil Alih',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
            ],

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      // Check if all selected tasks have the common reason
                      bool canSubmit =
                          selectedTasks.values.contains(true) &&
                          commonReason != null &&
                          commonReason!.isNotEmpty;

                      return GestureDetector(
                        onTap: canSubmit
                            ? () {
                                final selectedTasksList = <Task>[];
                                if (selectedEmployee != null) {
                                  for (var task in selectedEmployee!.tasks) {
                                    final taskKey =
                                        '${selectedEmployee!.id}_${task.id}';
                                    if (selectedTasks[taskKey] ?? false) {
                                      selectedTasksList.add(
                                        task.copyWith(
                                          originalOwner: selectedEmployee!.name,
                                          takenOverReason: commonReason,
                                          selectionReason: commonReason,
                                        ),
                                      );
                                    }
                                  }
                                }

                                widget.onTasksSelected(selectedTasksList);
                                Navigator.pop(context);
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: canSubmit
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF6366F1),
                                      Color(0xFF8B5CF6),
                                    ],
                                  )
                                : LinearGradient(
                                    colors: [
                                      Colors.grey[400]!,
                                      Colors.grey[300]!,
                                    ],
                                  ),
                            borderRadius: const BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'Ambil Alih',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: canSubmit
                                    ? Colors.white
                                    : Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
