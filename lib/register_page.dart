import 'package:flutter/material.dart';
import 'services/storage_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isObscure = true;
  bool _isConfirmObscure = true;
  bool _isLoading = false;
  bool _isAgreed = false;

  String? _selectedPosition;
  final List<String> _positions = ['Security', 'Pramubakti'];

  // Validation states
  String? _nameError;
  String? _positionError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _agreementError;

  bool _nameTouched = false;
  bool _positionTouched = false;
  bool _emailTouched = false;
  bool _passwordTouched = false;
  bool _confirmPasswordTouched = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Fade animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );

    // Slide animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    _fadeController.forward();
    _slideController.forward();

    // Add listeners for real-time validation
    _nameController.addListener(_validateName);
    _emailController.addListener(_validateEmail);
    _passwordController.addListener(_validatePassword);
    _confirmPasswordController.addListener(_validateConfirmPassword);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _validateName() {
    if (!_nameTouched) return;

    setState(() {
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        _nameError = 'Nama tidak boleh kosong';
      } else if (name.length < 3) {
        _nameError = 'Nama minimal 3 karakter';
      } else {
        _nameError = null;
      }
    });
  }

  void _validatePosition() {
    if (!_positionTouched) return;

    setState(() {
      if (_selectedPosition == null || _selectedPosition!.isEmpty) {
        _positionError = 'Posisi harus dipilih';
      } else {
        _positionError = null;
      }
    });
  }

  void _validateEmail() {
    if (!_emailTouched) return;

    setState(() {
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        _emailError = 'Email tidak boleh kosong';
      } else if (!email.contains('@')) {
        _emailError = 'Email harus mengandung karakter @';
      } else if (!email.contains('.')) {
        _emailError = 'Email harus mengandung domain yang valid';
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        _emailError = 'Format email tidak valid';
      } else {
        _emailError = null;
      }
    });
  }

  void _validatePassword() {
    if (!_passwordTouched) return;

    setState(() {
      final password = _passwordController.text;
      if (password.isEmpty) {
        _passwordError = 'Password tidak boleh kosong';
      } else if (password.length < 6) {
        _passwordError = 'Password minimal 6 karakter';
      } else {
        _passwordError = null;
      }
    });

    // Re-validate confirm password if already touched
    if (_confirmPasswordTouched) {
      _validateConfirmPassword();
    }
  }

  void _validateConfirmPassword() {
    if (!_confirmPasswordTouched) return;

    setState(() {
      final confirmPassword = _confirmPasswordController.text;
      if (confirmPassword.isEmpty) {
        _confirmPasswordError = 'Konfirmasi password tidak boleh kosong';
      } else if (confirmPassword != _passwordController.text) {
        _confirmPasswordError = 'Password tidak cocok';
      } else {
        _confirmPasswordError = null;
      }
    });
  }

  bool _isFormValid() {
    return _nameError == null &&
        _positionError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmPasswordError == null &&
        _nameController.text.isNotEmpty &&
        _selectedPosition != null &&
        _emailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _isAgreed;
  }

  Future<void> _handleRegister() async {
    setState(() {
      _nameTouched = true;
      _positionTouched = true;
      _emailTouched = true;
      _passwordTouched = true;
      _confirmPasswordTouched = true;
    });

    _validateName();
    _validatePosition();
    _validateEmail();
    _validatePassword();
    _validateConfirmPassword();

    if (!_isAgreed) {
      setState(() {
        _agreementError = 'Anda harus menyetujui data yang diinputkan';
      });
      _showSnackBar(
        'Mohon centang persetujuan data',
        Colors.red,
        Icons.error_outline,
      );
      return;
    } else {
      setState(() {
        _agreementError = null;
      });
    }

    if (!_isFormValid()) {
      _showSnackBar(
        'Mohon perbaiki kesalahan pada form',
        Colors.red,
        Icons.error_outline,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final name = _nameController.text.trim();
      final position = _selectedPosition ?? 'User';

      // Register menggunakan local storage
      final registerSuccess = await StorageService.registerUser(
        email: email,
        password: password,
        name: name,
        position: position,
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (!registerSuccess) {
          _showSnackBar(
            'Email sudah terdaftar. Gunakan email lain.',
            Colors.red,
            Icons.error_outline,
          );
          return;
        }

        print('✅ User registered successfully: $email');
        _showSnackBar(
          'Registrasi berhasil! Silakan login',
          Colors.green,
          Icons.check_circle_outline,
        );

        // Navigate back to login
        await Future.delayed(const Duration(milliseconds: 500));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        print('❌ Registration error: $e');
        _showSnackBar(
          'Registrasi gagal: ${e.toString()}',
          Colors.red,
          Icons.error_outline,
        );
      }
    }
  }

  void _showSnackBar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              'assets/WhatsApp Image 2026-01-14 at 12.27.48.jpeg',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),

                    // Back Button
                    Align(
                      alignment: Alignment.topLeft,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: Color(0xFF667eea),
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Register Form Card
                    SlideTransition(
                      position: _slideAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: _buildRegisterCard(),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Buat Akun',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Daftar untuk memulai',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 18),

            // Name Field
            _buildInputField(
              controller: _nameController,
              label: 'Nama Lengkap',
              hint: 'Masukkan nama Anda',
              icon: Icons.person_outline,
              keyboardType: TextInputType.name,
              error: _nameError,
              onTap: () => setState(() => _nameTouched = true),
            ),

            const SizedBox(height: 14),

            // Position Dropdown
            _buildDropdownField(),

            const SizedBox(height: 14),

            // Email Field
            _buildInputField(
              controller: _emailController,
              label: 'Email',
              hint: 'nama@example.com',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              error: _emailError,
              onTap: () => setState(() => _emailTouched = true),
            ),

            const SizedBox(height: 14),

            // Password Field
            _buildInputField(
              controller: _passwordController,
              label: 'Password',
              hint: 'Masukkan password',
              icon: Icons.lock_outline,
              isPassword: true,
              error: _passwordError,
              onTap: () => setState(() => _passwordTouched = true),
            ),

            const SizedBox(height: 14),

            // Confirm Password Field
            _buildInputField(
              controller: _confirmPasswordController,
              label: 'Konfirmasi Password',
              hint: 'Masukkan ulang password',
              icon: Icons.lock_outline,
              isPassword: true,
              isConfirmPassword: true,
              error: _confirmPasswordError,
              onTap: () => setState(() => _confirmPasswordTouched = true),
            ),

            const SizedBox(height: 14),

            // Agreement Checkbox
            _buildAgreementCheckbox(),

            const SizedBox(height: 16),

            // Register Button
            _buildRegisterButton(),

            const SizedBox(height: 12),

            // Login Link
            _buildLoginLink(),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool isPassword = false,
    bool isConfirmPassword = false,
    String? error,
    VoidCallback? onTap,
  }) {
    final hasError = error != null && error.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 6),

        // Error message
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: hasError ? 24 : 0,
          child: hasError
              ? Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 14,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        error,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
        ),

        // Input field
        Container(
          decoration: BoxDecoration(
            color: hasError ? Colors.red.withOpacity(0.05) : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasError ? Colors.red : Colors.grey[300]!,
              width: hasError ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText:
                isPassword &&
                (isConfirmPassword ? _isConfirmObscure : _isObscure),
            keyboardType: keyboardType,
            onTap: onTap,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(
                icon,
                color: hasError ? Colors.red : const Color(0xFF667eea),
                size: 20,
              ),
              suffixIcon: isPassword
                  ? IconButton(
                      icon: Icon(
                        (isConfirmPassword ? _isConfirmObscure : _isObscure)
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isConfirmPassword) {
                            _isConfirmObscure = !_isConfirmObscure;
                          } else {
                            _isObscure = !_isObscure;
                          }
                        });
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF667eea),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          disabledBackgroundColor: Colors.grey[300],
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Daftar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.check_rounded, size: 18),
                ],
              ),
      ),
    );
  }

  Widget _buildBackToLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF667eea),
          side: const BorderSide(color: Color(0xFF667eea), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Kembali ke Login',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    final hasError = _positionError != null && _positionError!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Posisi',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3436),
          ),
        ),
        const SizedBox(height: 6),

        // Error message
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: hasError ? 24 : 0,
          child: hasError
              ? Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 14,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _positionError!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
        ),

        // Dropdown field
        Container(
          decoration: BoxDecoration(
            color: hasError ? Colors.red.withOpacity(0.05) : Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: hasError ? Colors.red : Colors.grey[300]!,
              width: hasError ? 1.5 : 1,
            ),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedPosition,
            decoration: InputDecoration(
              hintText: 'Pilih posisi Anda',
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(
                Icons.work_outline,
                color: hasError ? Colors.red : const Color(0xFF667eea),
                size: 20,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.grey[600],
            ),
            isExpanded: true,
            items: _positions.map((String position) {
              return DropdownMenuItem<String>(
                value: position,
                child: Text(
                  position,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedPosition = newValue;
                _positionTouched = true;
              });
              _validatePosition();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAgreementCheckbox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Error message for agreement
        if (_agreementError != null && _agreementError!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                const Icon(Icons.error_outline, size: 14, color: Colors.red),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _agreementError!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Checkbox
        Container(
          decoration: BoxDecoration(
            color: _agreementError != null
                ? Colors.red.withOpacity(0.05)
                : const Color(0xFF667eea).withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _agreementError != null
                  ? Colors.red
                  : const Color(0xFF667eea).withOpacity(0.3),
              width: _agreementError != null ? 1.5 : 1,
            ),
          ),
          child: CheckboxListTile(
            value: _isAgreed,
            onChanged: (bool? value) {
              setState(() {
                _isAgreed = value ?? false;
                if (_isAgreed) {
                  _agreementError = null;
                }
              });
            },
            activeColor: const Color(0xFF667eea),
            checkColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 2,
            ),
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Saya setuju dengan data yang diinputkan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2D3436),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Sudah punya akun? ',
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
        ),
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Text(
            'Masuk di sini',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF667eea),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
