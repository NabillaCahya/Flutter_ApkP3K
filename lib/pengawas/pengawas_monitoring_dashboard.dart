import 'package:flutter/material.dart';

class PengawasMonitoringDashboard extends StatefulWidget {
  const PengawasMonitoringDashboard({Key? key}) : super(key: key);

  @override
  State<PengawasMonitoringDashboard> createState() =>
      _PengawasMonitoringDashboardState();
}

class _PengawasMonitoringDashboardState
    extends State<PengawasMonitoringDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Filter states
  String _selectedUserFilter = 'Semua';
  String _selectedTypeFilter = 'Semua';
  String _selectedValidationFilter = 'Belum Divalidasi';

  // Dummy data tasks dengan owner & executor
  final List<Map<String, dynamic>> _allTasks = [
    {
      'id': 1,
      'title': 'Membersihkan Meja',
      'owner': 'Joko',
      'executor': 'Gempur',
      'type': 'Wajib',
      'validationStatus':
          'Belum Divalidasi', // Belum Divalidasi, Divalidasi, Ditolak
      'progress': 100,
      'completedDate': '2026-01-14',
      'notes': '',
      'photoStart': null,
      'timeStart': '10:30',
      'photoEnd': null,
      'timeEnd': '11:45',
    },
    {
      'id': 2,
      'title': 'Menyapu Lantai',
      'owner': 'Gempur',
      'executor': 'Gempur',
      'type': 'Tambahan',
      'validationStatus': 'Divalidasi',
      'progress': 100,
      'completedDate': '2026-01-14',
      'notes': '',
      'photoStart': null,
      'timeStart': '09:00',
      'photoEnd': null,
      'timeEnd': '10:15',
    },
    {
      'id': 3,
      'title': 'Mengepel Ruang Rapat',
      'owner': 'Ahmad',
      'executor': 'Joko',
      'type': 'Wajib',
      'validationStatus': 'Belum Divalidasi',
      'progress': 75,
      'completedDate': null,
      'notes': '',
      'photoStart': null,
      'timeStart': '13:00',
      'photoEnd': null,
      'timeEnd': null,
    },
    {
      'id': 4,
      'title': 'Membersihkan Toilet',
      'owner': 'Siti',
      'executor': 'Mega',
      'type': 'Wajib',
      'validationStatus': 'Divalidasi',
      'progress': 100,
      'completedDate': '2026-01-14',
      'notes': 'Sudah dibersihkan dengan baik',
      'photoStart': null,
      'timeStart': '08:00',
      'photoEnd': null,
      'timeEnd': '09:30',
    },
    {
      'id': 5,
      'title': 'Mencuci Jendela',
      'owner': 'Budi',
      'executor': 'Budi',
      'type': 'Tambahan',
      'validationStatus': 'Belum Divalidasi',
      'progress': 100,
      'completedDate': '2026-01-14',
      'notes': '',
      'photoStart': null,
      'timeStart': '14:00',
      'photoEnd': null,
      'timeEnd': '15:20',
    },
    {
      'id': 6,
      'title': 'Mengatur Kursi Rapat',
      'owner': 'Rani',
      'executor': 'Ahmad',
      'type': 'Wajib',
      'validationStatus': 'Ditolak',
      'progress': 50,
      'completedDate': null,
      'notes': 'Kursi belum rapi, ulangi',
      'photoStart': null,
      'timeStart': '16:00',
      'photoEnd': null,
      'timeEnd': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Get unique values for filters
  List<String> get _uniqueUsers {
    final owners = _allTasks
        .map((t) => t['owner'])
        .cast<String>()
        .toSet()
        .toList();
    owners.sort();
    return ['Semua', ...owners];
  }

  List<String> get _uniqueTypes {
    return ['Semua', 'Wajib', 'Tambahan'];
  }

  List<String> get _validationStatuses {
    return ['Semua', 'Belum Divalidasi', 'Divalidasi', 'Ditolak'];
  }

  // Filter tasks
  List<Map<String, dynamic>> get _filteredTasks {
    var tasks = _allTasks;

    // Filter by user (executor only - tasks being executed/worked on by this user)
    if (_selectedUserFilter != 'Semua') {
      tasks = tasks.where((task) {
        return task['executor'] == _selectedUserFilter;
      }).toList();
    }

    // Filter by type
    if (_selectedTypeFilter != 'Semua') {
      tasks = tasks
          .where((task) => task['type'] == _selectedTypeFilter)
          .toList();
    }

    // Filter by validation status
    if (_selectedValidationFilter != 'Semua') {
      tasks = tasks
          .where(
            (task) => task['validationStatus'] == _selectedValidationFilter,
          )
          .toList();
    }

    return tasks;
  }

  void _showValidationBottomSheet(Map<String, dynamic> task) {
    final noteController = TextEditingController(text: task['notes'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Validasi Tugas',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3436),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          task['title'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF636E72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Task Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Milik', task['owner']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Dikerjain oleh', task['executor']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Tipe', task['type']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Status Selesai', task['validationStatus']),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Notes field
              const Text(
                'Catatan (opsional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteController,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Tambahkan catatan...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          final index = _allTasks.indexWhere(
                            (t) => t['id'] == task['id'],
                          );
                          _allTasks[index]['validationStatus'] = 'Ditolak';
                          _allTasks[index]['notes'] = noteController.text;
                        });
                        Navigator.pop(context);
                        _showSnackBar('Tugas ditolak', Colors.red);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[400],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Tolak',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          final index = _allTasks.indexWhere(
                            (t) => t['id'] == task['id'],
                          );
                          _allTasks[index]['validationStatus'] = 'Divalidasi';
                          _allTasks[index]['notes'] = noteController.text;
                        });
                        Navigator.pop(context);
                        _showSnackBar('Tugas divalidasi', Colors.green);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[400],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Validasi',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF636E72)),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3436),
          ),
        ),
      ],
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF667eea),
        elevation: 0,
        title: const Text(
          'Monitoring Pengawas',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Filters section
            _buildFiltersSection(),

            // Task list
            Expanded(
              child: _filteredTasks.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = _filteredTasks[index];
                        return _buildTaskCard(task);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 12),
          // Filter User
          _buildFilterDropdown(
            label: 'User',
            value: _selectedUserFilter,
            items: _uniqueUsers,
            onChanged: (value) {
              setState(() {
                _selectedUserFilter = value;
              });
            },
          ),
          const SizedBox(height: 12),
          // Filter Type
          _buildFilterDropdown(
            label: 'Tipe',
            value: _selectedTypeFilter,
            items: _uniqueTypes,
            onChanged: (value) {
              setState(() {
                _selectedTypeFilter = value;
              });
            },
          ),
          const SizedBox(height: 12),
          // Filter Validation
          _buildFilterDropdown(
            label: 'Validasi',
            value: _selectedValidationFilter,
            items: _validationStatuses,
            onChanged: (value) {
              setState(() {
                _selectedValidationFilter = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String) onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF636E72)),
          ),
        ),
        Expanded(
          flex: 2,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDFE6E9)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              underline: const SizedBox(),
              items: items
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  onChanged(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    final validationStatus = task['validationStatus'];
    final statusColor = _getStatusColor(validationStatus);
    final statusIcon = _getStatusIcon(validationStatus);
    final isReplaced = task['owner'] != task['executor'];
    final canEdit = validationStatus == 'Belum Divalidasi';

    return GestureDetector(
      onTap: canEdit ? () => _showValidationBottomSheet(task) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title with status icon
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(child: statusIcon),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task['title'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3436),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        task['type'],
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Owner & Executor info
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Milik: ${task['owner']}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF636E72),
                        ),
                      ),
                      if (isReplaced)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Diganti',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE17055),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dikerjakan Oleh: ${task['executor']}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF636E72),
                        ),
                      ),
                      Text(
                        validationStatus,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Dokumentasi Foto
            _buildPhotoDocumentation(task),
            const SizedBox(height: 12),
            if (validationStatus == 'Belum Divalidasi')
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.blue[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap untuk validasi',
                        style: TextStyle(fontSize: 12, color: Colors.blue[600]),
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

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Divalidasi':
        return Colors.green;
      case 'Ditolak':
        return Colors.red;
      case 'Belum Divalidasi':
      default:
        return Colors.orange;
    }
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'Divalidasi':
        return const Icon(Icons.check_circle, color: Colors.green, size: 18);
      case 'Ditolak':
        return const Icon(Icons.cancel, color: Colors.red, size: 18);
      case 'Belum Divalidasi':
      default:
        return const Icon(Icons.schedule, color: Colors.orange, size: 18);
    }
  }

  Widget _buildPhotoDocumentation(Map<String, dynamic> task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.image, size: 20, color: Colors.grey[700]),
            const SizedBox(width: 8),
            Text(
              'Dokumentasi Foto',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // Foto Mulai
            Expanded(
              child: _buildPhotoCard(
                title: 'Foto Mulai',
                time: task['timeStart'] ?? '-',
                onTap: () => _showPhotoDialog('Foto Mulai - ${task['title']}'),
              ),
            ),
            const SizedBox(width: 12),
            // Foto Selesai
            Expanded(
              child: _buildPhotoCard(
                title: 'Foto Selesai',
                time: task['timeEnd'] ?? '-',
                onTap: () =>
                    _showPhotoDialog('Foto Selesai - ${task['title']}'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoCard({
    required String title,
    required String time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDFE6E9)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, size: 32, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pukul $time',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  void _showPhotoDialog(String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Foto belum tersedia',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Tidak ada tugas',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba ubah filter untuk melihat tugas',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
