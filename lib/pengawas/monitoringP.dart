import 'package:flutter/material.dart';
import 'pengawas_monitoring_dashboard.dart';

class MonitoringUserPage extends StatefulWidget {
  const MonitoringUserPage({Key? key}) : super(key: key);

  @override
  State<MonitoringUserPage> createState() => _MonitoringUserPageState();
}

class _MonitoringUserPageState extends State<MonitoringUserPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedPositionFilter;
  String _searchQuery = '';

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Dummy data - nanti diganti dengan data real dari API
  final List<Map<String, dynamic>> allUsers = [
    {
      'id': '1',
      'name': 'Ahmad Ridwan',
      'position': 'Security',
      'email': 'ahmad.ridwan@email.com',
      'totalTasks': 8,
      'completedTasks': 6,
      'pendingTasks': 2,
      'inProgressTasks': 0,
      'avatar': 'A',
      'lastActive': '10 menit yang lalu',
      'status': 'active',
    },
    {
      'id': '2',
      'name': 'Siti Nurhaliza',
      'position': 'Pramubakti',
      'email': 'siti.nurhaliza@email.com',
      'totalTasks': 8,
      'completedTasks': 7,
      'pendingTasks': 0,
      'inProgressTasks': 1,
      'avatar': 'S',
      'lastActive': '25 menit yang lalu',
      'status': 'active',
    },
    {
      'id': '3',
      'name': 'Joko Widodo',
      'position': 'Security',
      'email': 'joko.widodo@email.com',
      'totalTasks': 8,
      'completedTasks': 5,
      'pendingTasks': 2,
      'inProgressTasks': 1,
      'avatar': 'J',
      'lastActive': '1 jam yang lalu',
      'status': 'active',
    },
    {
      'id': '4',
      'name': 'Mega Wati',
      'position': 'Pramubakti',
      'email': 'mega.wati@email.com',
      'totalTasks': 8,
      'completedTasks': 8,
      'pendingTasks': 0,
      'inProgressTasks': 0,
      'avatar': 'M',
      'lastActive': '2 jam yang lalu',
      'status': 'active',
    },
    {
      'id': '5',
      'name': 'Budi Santoso',
      'position': 'Security',
      'email': 'budi.santoso@email.com',
      'totalTasks': 8,
      'completedTasks': 4,
      'pendingTasks': 3,
      'inProgressTasks': 1,
      'avatar': 'B',
      'lastActive': '3 jam yang lalu',
      'status': 'active',
    },
    {
      'id': '6',
      'name': 'Rani Mulyani',
      'position': 'Pramubakti',
      'email': 'rani.mulyani@email.com',
      'totalTasks': 8,
      'completedTasks': 6,
      'pendingTasks': 1,
      'inProgressTasks': 1,
      'avatar': 'R',
      'lastActive': '4 jam yang lalu',
      'status': 'active',
    },
    {
      'id': '7',
      'name': 'Andi Wijaya',
      'position': 'Security',
      'email': 'andi.wijaya@email.com',
      'totalTasks': 8,
      'completedTasks': 3,
      'pendingTasks': 5,
      'inProgressTasks': 0,
      'avatar': 'A',
      'lastActive': '5 jam yang lalu',
      'status': 'inactive',
    },
    {
      'id': '8',
      'name': 'Dewi Lestari',
      'position': 'Pramubakti',
      'email': 'dewi.lestari@email.com',
      'totalTasks': 8,
      'completedTasks': 7,
      'pendingTasks': 1,
      'inProgressTasks': 0,
      'avatar': 'D',
      'lastActive': '6 jam yang lalu',
      'status': 'active',
    },
  ];

  List<Map<String, dynamic>> get filteredUsers {
    var users = allUsers;

    // Filter by position
    if (_selectedPositionFilter != null) {
      users = users
          .where((user) => user['position'] == _selectedPositionFilter)
          .toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      users = users.where((user) {
        final name = user['name'].toString().toLowerCase();
        final email = user['email'].toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    }

    return users;
  }

  int get totalUsers => allUsers.length;
  int get securityCount =>
      allUsers.where((u) => u['position'] == 'Security').length;
  int get pramubaktiCount =>
      allUsers.where((u) => u['position'] == 'Pramubakti').length;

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

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchAndFilter(),
              _buildStatsSummary(),
              Expanded(child: _buildUserList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monitoring User',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pantau aktivitas semua pengguna',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.filter_list_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama atau email...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF667eea),
                  size: 24,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: Colors.grey[400],
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Filter Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'Semua ($totalUsers)',
                  isActive: _selectedPositionFilter == null,
                  onTap: () {
                    setState(() {
                      _selectedPositionFilter = null;
                    });
                  },
                ),
                const SizedBox(width: 10),
                _buildFilterChip(
                  label: 'Security ($securityCount)',
                  isActive: _selectedPositionFilter == 'Security',
                  onTap: () {
                    setState(() {
                      _selectedPositionFilter = 'Security';
                    });
                  },
                ),
                const SizedBox(width: 10),
                _buildFilterChip(
                  label: 'Pramubakti ($pramubaktiCount)',
                  isActive: _selectedPositionFilter == 'Pramubakti',
                  onTap: () {
                    setState(() {
                      _selectedPositionFilter = 'Pramubakti';
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                )
              : null,
          color: isActive ? null : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? Colors.transparent : Colors.grey[300]!,
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: const Color(0xFF667eea).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              icon: Icons.people_outline,
              value: filteredUsers.length.toString(),
              label: 'User',
              color: const Color(0xFF667eea),
            ),
            Container(width: 1, height: 40, color: Colors.grey[300]),
            _buildStatItem(
              icon: Icons.shield_outlined,
              value: filteredUsers
                  .where((u) => u['position'] == 'Security')
                  .length
                  .toString(),
              label: 'Security',
              color: const Color(0xFF6366F1),
            ),
            Container(width: 1, height: 40, color: Colors.grey[300]),
            _buildStatItem(
              icon: Icons.cleaning_services_outlined,
              value: filteredUsers
                  .where((u) => u['position'] == 'Pramubakti')
                  .length
                  .toString(),
              label: 'Pramubakti',
              color: const Color(0xFF10B981),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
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

  Widget _buildUserList() {
    if (filteredUsers.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      physics: const BouncingScrollPhysics(),
      itemCount: filteredUsers.length,
      itemBuilder: (context, index) {
        final user = filteredUsers[index];
        return _buildUserCard(user);
      },
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final completionPercentage = user['totalTasks'] > 0
        ? (user['completedTasks'] / user['totalTasks'] * 100)
        : 0.0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PengawasMonitoringDashboard(),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: user['position'] == 'Security'
                          ? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)]
                          : [const Color(0xFF10B981), const Color(0xFF059669)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      user['avatar'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                // User Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user['name'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D3436),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: user['position'] == 'Security'
                                  ? const Color(0xFF6366F1).withOpacity(0.1)
                                  : const Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              user['position'],
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: user['position'] == 'Security'
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            user['lastActive'],
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Progress Tugas',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3436),
                      ),
                    ),
                    Text(
                      '${completionPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF667eea),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completionPercentage / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      completionPercentage == 100
                          ? const Color(0xFF10B981)
                          : const Color(0xFF667eea),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Task Stats
            Row(
              children: [
                Expanded(
                  child: _buildTaskStat(
                    icon: Icons.check_circle_outline,
                    value: user['completedTasks'].toString(),
                    label: 'Selesai',
                    color: const Color(0xFF10B981),
                  ),
                ),
                Expanded(
                  child: _buildTaskStat(
                    icon: Icons.hourglass_bottom_outlined,
                    value: user['inProgressTasks'].toString(),
                    label: 'Dikerjakan',
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                Expanded(
                  child: _buildTaskStat(
                    icon: Icons.pending_actions_outlined,
                    value: user['pendingTasks'].toString(),
                    label: 'Pending',
                    color: const Color(0xFF6366F1),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'User tidak ditemukan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coba gunakan kata kunci lain',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
