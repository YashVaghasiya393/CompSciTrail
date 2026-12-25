
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user__service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AppUser _currentUser;
  late final TextEditingController _nameCtrl;

  final _userService = UserService();
  final _auth = AuthService();

  bool _saving = false;
  bool _hasChangesSaved = false;
  bool _isError = false;

  String? _bannerMessage;

  @override
  void initState() {
    super.initState();

    _currentUser = widget.user;
    _nameCtrl = TextEditingController(
      text: widget.user.displayName,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }
  
  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final name = _nameCtrl.text.trim();

    if (name.length < 2) {
      setState(() {
        _isError = true;
        _bannerMessage = 'Please enter a valid display name.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _bannerMessage = null;
    });

    try {
      final updatedUser = _currentUser.copyWith(
        displayName: name,
      );

      await _userService.upadteOwnProfile(updatedUser);

      if (!mounted) return;

      setState(() {
        _currentUser = updatedUser;
        _hasChangesSaved = true;
        _isError = false;
        _bannerMessage = 'Profile changes saved.';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isError = true;
        _bannerMessage =
        'Could not save changes. Check your connection.';
      });
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
  
  Future<void> _logout() async {
    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
            (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not log out. Please try again.'),
        ),
      );
    }
  }
  
  void _goBack() {
    Navigator.of(context).pop(
      _hasChangesSaved ? _currentUser : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: _goBack,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back,
                                  size: 20,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Text(
                              'Edit profile',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),
                        
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Signed in as',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF475569),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _currentUser.email,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF0FF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _currentUser.role.name.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF05297A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),
                        
                        if (_bannerMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _isError
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFF0FDFA),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: _isError
                                    ? const Color(0xFFFECACA)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isError
                                      ? Icons.error_outline
                                      : Icons.check_circle_outline,
                                  size: 18,
                                  color: _isError
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF0D9488),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _bannerMessage!,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: _isError
                                          ? const Color(0xFF991B1B)
                                          : const Color(0xFF003732),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        
                        const Text(
                          'Display name',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),

                        TextField(
                          controller: _nameCtrl,
                          enabled: !_saving,
                          textInputAction: TextInputAction.done,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF0F172A),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Your full name',
                            hintStyle: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              size: 18,
                              color: Color(0xFF475569),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: Color(0xFF1E3A8A),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                        
                        const Text(
                          'UK region',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 8),

                        _RegionRow(
                          label: 'Scotland',
                          regionKey: 'scotland',
                          selectedRegion: _currentUser.region,
                          isAvailable: true,
                        ),
                        const SizedBox(height: 8),

                        _RegionRow(
                          label: 'England',
                          regionKey: 'england',
                          selectedRegion: _currentUser.region,
                          isAvailable: false,
                        ),
                        const SizedBox(height: 8),

                        _RegionRow(
                          label: 'Wales',
                          regionKey: 'wales',
                          selectedRegion: _currentUser.region,
                          isAvailable: false,
                        ),
                        const SizedBox(height: 8),

                        _RegionRow(
                          label: 'Northern Ireland',
                          regionKey: 'northernIreland',
                          selectedRegion: _currentUser.region,
                          isAvailable: false,
                        ),

                        const SizedBox(height: 24),
                        
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _saving
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Text(
                              'Save changes',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Divider(
                          height: 1,
                          color: Color(0xFFE2E8F0),
                        ),

                        const SizedBox(height: 20),
                        
                        SizedBox(
                          height: 44,
                          child: OutlinedButton.icon(
                            onPressed: _logout,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF991B1B),
                              side: const BorderSide(
                                color: Color(0xFFFECACA),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(
                              Icons.logout,
                              size: 18,
                            ),
                            label: const Text(
                              'Log out',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Region row
class _RegionRow extends StatelessWidget {
  final String label;
  final String regionKey;
  final String selectedRegion;
  final bool isAvailable;

  const _RegionRow({
    required this.label,
    required this.regionKey,
    required this.selectedRegion,
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    final selected = selectedRegion == regionKey;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: isAvailable ? Colors.white : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected
              ? const Color(0xFF1E3A8A)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isAvailable ? Colors.white : const Color(0xFFF1F5F9),
              border: Border.all(
                color: selected
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFCBD5E1),
                width: selected ? 5 : 1.5,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight:
                isAvailable ? FontWeight.w600 : FontWeight.w400,
                color: isAvailable
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF475569),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: isAvailable
                  ? const Color(0xFFF0FDFA)
                  : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isAvailable) ...[
                  const CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(0xFF0D9488),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  isAvailable ? 'Available' : 'Coming soon',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isAvailable
                        ? const Color(0xFF003732)
                        : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
