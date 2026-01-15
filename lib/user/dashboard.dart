import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'tugas.dart';
import '../profile_page.dart';
import '../services/storage_service.dart';

// Global task list
List<Task> tasks = [];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'SF Pro Display',
        primaryColor: const Color(0xFF6366F1),
      ),
      home: const TaskDashboard(),
    );
  }
}

class TaskDashboard extends StatefulWidget {
  const TaskDashboard({Key? key}) : super(key: key);

  @override
  State<TaskDashboard> createState() => _TaskDashboardState();
}

class _TaskDashboardState extends State<TaskDashboard> {
  String userName = 'User';
  String userPosition = 'Pramubakti';
  int totalTasks = 0;
  int completedTasks = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _generateSampleTasks();
    _loadUserTasks();
  }

  Future<void> _loadUserData() async {
    try {
      final currentUser = await StorageService.getCurrentUser();
      if (currentUser != null) {
        setState(() {
          userName = currentUser['name'] ?? 'User';
          userPosition = currentUser['position'] ?? 'Pramubakti';
        });
        print('✅ User data loaded: $userName ($userPosition)');
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
    }
  }

  Future<void> _loadUserTasks() async {
    try {
      int wajibCount = 0;
      int tambahanCount = 0;
      int completed = 0;

      for (var t in tasks) {
        if (t.status == TaskStatus.completed) completed++;
        // Basic heuristic: treat tasks with "tambahan" in title as tambahan
        if (t.title.toLowerCase().contains('tambahan')) {
          tambahanCount++;
        } else {
          wajibCount++;
        }
      }

      final total = wajibCount + tambahanCount;

      print(
        '✅ Local tasks: Wajib: $wajibCount, Tambahan: $tambahanCount, Total: $total, Completed: $completed',
      );

      setState(() {
        totalTasks = total;
        completedTasks = completed;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Error loading tasks: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _generateSampleTasks() async {
    try {
      if (tasks.isNotEmpty) {
        print('✅ Local tasks already exist, skipping generation');
        return;
      }

      print('📝 Generating local sample tasks...');

      final sampleTasks = [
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
          title: 'Membersihkan Rak',
          subtitle: 'Tugas tambahan',
          icon: Icons.storage_rounded,
        ),
        Task(
          id: '5',
          title: 'Cuci Peralatan',
          subtitle: 'Setiap hari',
          icon: Icons.local_laundry_service_rounded,
        ),
        Task(
          id: '6',
          title: 'Susun Kursi',
          subtitle: 'Setiap hari',
          icon: Icons.chair_rounded,
        ),
        Task(
          id: '7',
          title: 'Bersihkan Cermin',
          subtitle: 'Tugas tambahan',
          icon: Icons.auto_awesome_mosaic_rounded,
        ),
      ];

      setState(() {
        tasks = sampleTasks;
      });
      print('✅ Sample tasks generated successfully');
    } catch (e) {
      print('❌ Error generating sample tasks: $e');
    }
  }

  Stream<List<Task>> _getTasksStream() {
    return Stream.value(tasks);
  }

  void _onDateTap(DateTime date) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            TugasKebersihanPage(selectedDate: date, userName: userName),
      ),
    );
  }

  void _showProfileMenu() {
    try {
      final userData = {'name': userName, 'role': userPosition};
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ProfilePage(userData: userData, role: userPosition),
          ),
        );
      }
    } catch (e) {
      print('❌ Error showing profile: $e');
    }
  }

  Future<void> _handleLogout() async {
    try {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Logout'),
          content: const Text('Apakah Anda yakin ingin logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, Logout'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        await StorageService.logoutUser();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        }
      }
    } catch (e) {
      print('❌ Error logging out: $e');
    }
  }

  DateTime selectedDate = DateTime.now();
  DateTime focusedMonth = DateTime.now();

  void _previousMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      focusedMonth = DateTime(focusedMonth.year, focusedMonth.month + 1);
    });
  }

  void _showMonthPicker() {
    int selectedYear = focusedMonth.year;
    int selectedMonthIndex = focusedMonth.month;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Pilih Bulan & Tahun',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Year Selector
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF9FAFB), Color(0xFFF3F4F6)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFE5E7EB),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tahun',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                          Row(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      selectedYear--;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    child: const Icon(
                                      Icons.remove_rounded,
                                      size: 18,
                                      color: Color(0xFF6366F1),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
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
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  selectedYear.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      selectedYear++;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    child: const Icon(
                                      Icons.add_rounded,
                                      size: 18,
                                      color: Color(0xFF6366F1),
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
                  const SizedBox(height: 24),
                  // Month Grid
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 2.2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        final month = DateTime(selectedYear, index + 1);
                        final isSelected = month.month == selectedMonthIndex;
                        return Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              setModalState(() {
                                selectedMonthIndex = index + 1;
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF6366F1),
                                          Color(0xFF8B5CF6),
                                        ],
                                      )
                                    : null,
                                color: isSelected
                                    ? null
                                    : const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : const Color(0xFFE5E7EB),
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF6366F1,
                                          ).withOpacity(0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  DateFormat('MMM').format(month),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF6B7280),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Apply Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            focusedMonth = DateTime(
                              selectedYear,
                              selectedMonthIndex,
                            );
                          });
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6366F1).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Terapkan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 360;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header dengan gradient ungu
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    size.width * 0.05,
                    20,
                    size.width * 0.05,
                    30,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(isSmallScreen),
                      const SizedBox(height: 12),
                      _buildPramubaktiBadge(),
                      const SizedBox(height: 24),
                      _buildTaskProgressCard(size),
                    ],
                  ),
                ),
              ),
              // Calendar di background abu-abu
              Padding(
                padding: EdgeInsets.all(size.width * 0.05),
                child: _buildCalendarCard(size),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isSmallScreen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat Datang,',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                userName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isSmallScreen ? 20 : 22,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: _showProfileMenu,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPramubaktiBadge() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          userPosition,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildTaskProgressCard(Size size) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: StreamBuilder<List<Task>>(
        stream: _getTasksStream(),
        builder: (context, snapshot) {
          int currentCompleted = completedTasks;
          int currentTotal = totalTasks;

          if (snapshot.hasData && snapshot.data != null) {
            int wajibCount = 0;
            int tambahanCount = 0;
            int completed = 0;

            for (var task in snapshot.data!) {
              if (task.status == TaskStatus.completed) completed++;
              // Basic heuristic: treat tasks with "tambahan" in title as tambahan
              if (task.title.toLowerCase().contains('tambahan')) {
                tambahanCount++;
              } else {
                wajibCount++;
              }
            }

            final total = wajibCount + tambahanCount;
            currentCompleted = completed;
            currentTotal = total;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tugas Wajib Hari Ini',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress Tugas',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            currentCompleted.toString(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: 8,
                              left: 4,
                              right: 4,
                            ),
                            child: Text(
                              '/',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w300,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                          ),
                          Text(
                            currentTotal.toString(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          currentTotal > 0
                              ? '${((currentCompleted / currentTotal) * 100).toStringAsFixed(0)}%'
                              : '0%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Selesai',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: currentTotal > 0 ? currentCompleted / currentTotal : 0,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalendarCard(Size size) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jadwal & Kalender',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              GestureDetector(
                onTap: _showMonthPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF6366F1),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: Color(0xFF6366F1),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Pilih Bulan',
                        style: TextStyle(
                          color: Color(0xFF6366F1),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCalendar(size),
        ],
      ),
    );
  }

  Widget _buildCalendar(Size size) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: _previousMonth,
              icon: const Icon(Icons.chevron_left_rounded),
              color: const Color(0xFF6366F1),
              iconSize: 24,
            ),
            Text(
              DateFormat('MMMM yyyy').format(focusedMonth),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF111827),
              ),
            ),
            IconButton(
              onPressed: _nextMonth,
              icon: const Icon(Icons.chevron_right_rounded),
              color: const Color(0xFF6366F1),
              iconSize: 24,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildWeekDayHeaders(size),
        const SizedBox(height: 10),
        _buildCalendarGrid(size),
      ],
    );
  }

  Widget _buildWeekDayHeaders(Size size) {
    final weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final cellWidth = (size.width - (size.width * 0.1) - 40) / 7;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final isWeekend = index == 0 || index == 6;
        return SizedBox(
          width: cellWidth,
          child: Text(
            weekDays[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 11,
              color: isWeekend
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF9CA3AF),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCalendarGrid(Size size) {
    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final lastDayOfMonth = DateTime(
      focusedMonth.year,
      focusedMonth.month + 1,
      0,
    );
    final firstWeekday = firstDayOfMonth.weekday % 7;
    final daysInMonth = lastDayOfMonth.day;

    final previousMonth = DateTime(focusedMonth.year, focusedMonth.month - 1);
    final daysInPreviousMonth = DateTime(
      previousMonth.year,
      previousMonth.month + 1,
      0,
    ).day;

    List<Widget> dayWidgets = [];
    final cellWidth = (size.width - (size.width * 0.1) - 40) / 7;

    for (int i = firstWeekday - 1; i >= 0; i--) {
      dayWidgets.add(
        _buildCalendarDay(
          (daysInPreviousMonth - i).toString(),
          cellWidth: cellWidth,
          isPreviousMonth: true,
          onTap: null,
        ),
      );
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(focusedMonth.year, focusedMonth.month, day);
      final isToday =
          date.year == selectedDate.year &&
          date.month == selectedDate.month &&
          date.day == selectedDate.day;
      final weekday = date.weekday % 7;
      final isWeekend = weekday == 0 || weekday == 6;
      dayWidgets.add(
        _buildCalendarDay(
          day.toString(),
          cellWidth: cellWidth,
          isToday: isToday,
          isWeekend: isWeekend,
          onTap: () => _onDateTap(date),
        ),
      );
    }
    final remainingCells = (7 - (dayWidgets.length % 7)) % 7;
    for (int i = 1; i <= remainingCells; i++) {
      dayWidgets.add(
        _buildCalendarDay(
          i.toString(),
          cellWidth: cellWidth,
          isNextMonth: true,
          onTap: null,
        ),
      );
    }

    return Wrap(spacing: 0, runSpacing: 6, children: dayWidgets);
  }

  Widget _buildCalendarDay(
    String day, {
    required double cellWidth,
    bool isToday = false,
    bool isWeekend = false,
    bool isPreviousMonth = false,
    bool isNextMonth = false,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      width: cellWidth,
      height: cellWidth,
      child: Center(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: cellWidth * 0.75,
            height: cellWidth * 0.75,
            decoration: BoxDecoration(
              gradient: isToday
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                    )
                  : null,
              shape: BoxShape.circle,
              boxShadow: isToday
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                day,
                style: TextStyle(
                  color: isToday
                      ? Colors.white
                      : (isPreviousMonth || isNextMonth)
                      ? const Color(0xFFD1D5DB)
                      : isWeekend
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF111827),
                  fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
