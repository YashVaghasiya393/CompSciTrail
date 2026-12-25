
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class TeacherDashboard extends StatefulWidget {
  final AppUser user;

  const TeacherDashboard({super.key, required this.user});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  late AppUser _user;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    String prefix;

    if (hour < 12) {
      prefix = 'Good morning';
    } else if (hour < 17) {
      prefix = 'Good afternoon';
    } else {
      prefix = 'Good evening';
    }

    final firstName = _user.displayName.trim().split(' ').first;

    return '$prefix, ${firstName.isEmpty ? 'Teacher' : firstName}';
  }

  String _regionLabel(String key) {
    switch (key) {
      case 'scotland':
        return 'Scotland';
      case 'england':
        return 'England';
      case 'wales':
        return 'Wales';
      case 'northernIreland':
        return 'Northern Ireland';
      default:
        return 'Scotland';
    }
  }

  Future<void> _openProfile() async {
    final updated = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(user: _user),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _user = updated;
      });
    }
  }

  Future<void> _logout() async {
    await AuthService().signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check teacher account
    if (_user.role != UserRole.teacher) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Access denied',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'This dashboard is restricted to teacher accounts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _logout,
                  child: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox(
              width: double.infinity,
              child: _selectedIndex == 0
                  ? _HomeTab(
                greeting: _greeting(),
                regionLabel: _regionLabel(_user.region),
                onOpenRegions: () {
                  setState(() {
                    _selectedIndex = 1;
                  });
                },
              )
                  : _selectedIndex == 1
                  ? _RegionsTab(
                selectedRegion: _user.region,
              )
                  : _SavedTab(),
            ),
          ),
        ),
      ),

      bottomNavigationBar: _TeacherBottomNav(
        selectedIndex: _selectedIndex,
        onTap: (index) {
          if (index == 3) {
            _openProfile();
          } else {
            setState(() {
              _selectedIndex = index;
            });
          }
        },
      ),
    );
  }
}

// HOME TAB

class _HomeTab extends StatelessWidget {
  final String greeting;
  final String regionLabel;
  final VoidCallback onOpenRegions;

  const _HomeTab({
    required this.greeting,
    required this.regionLabel,
    required this.onOpenRegions,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        // Greeting
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 30 / 24,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Computing Science · Teacher',
                    style: TextStyle(
                      fontSize: 14,
                      height: 21 / 14,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(0xFF0D9488),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    regionLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF003732),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Regions heading
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'UK curriculum regions',
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                letterSpacing: -0.15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              '1 of 4 live',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF475569),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Region cards
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.28,
          children: [
            _RegionGridCard(
              name: 'Scotland',
              curriculum: 'CfE · N5 & Higher',
              isAvailable: true,
              onTap: onOpenRegions,
            ),
            const _RegionGridCard(
              name: 'England',
              curriculum: 'KS3 – KS5',
              isAvailable: false,
            ),
            const _RegionGridCard(
              name: 'Wales',
              curriculum: 'WJEC GCSE',
              isAvailable: false,
            ),
            const _RegionGridCard(
              name: 'Northern Ireland',
              curriculum: 'CCEA',
              isAvailable: false,
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Saved resources heading
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Saved resources',
              style: TextStyle(
                fontSize: 16,
                height: 22 / 16,
                letterSpacing: -0.15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              '0 items',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF475569),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        const _HorizontalEmptyCard(
          icon: Icons.bookmark_border,
          title: 'No saved resources yet',
          subtitle:
          'Bookmark lessons, past papers, or starter tasks from Scotland topics.',
        ),

        const SizedBox(height: 24),

        // Notices
        const Text(
          'Notices',
          style: TextStyle(
            fontSize: 16,
            height: 22 / 16,
            letterSpacing: -0.15,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),

        const SizedBox(height: 10),

        const _HorizontalEmptyCard(
          icon: Icons.notifications_none,
          title: 'No new notices',
          subtitle: 'SQA updates and curriculum notes will appear here.',
        ),
      ],
    );
  }
}

// REGIONS TAB

class _RegionsTab extends StatelessWidget {
  final String selectedRegion;

  const _RegionsTab({
    required this.selectedRegion,
  });

  @override
  Widget build(BuildContext context) {
    final regions = [
      ('Scotland', 'scotland', 'CfE · N5 & Higher', true),
      ('England', 'england', 'KS3 – KS5', false),
      ('Wales', 'wales', 'WJEC GCSE', false),
      ('Northern Ireland', 'northernIreland', 'CCEA', false),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        const Text(
          'UK curriculum regions',
          style: TextStyle(
            fontSize: 24,
            height: 30 / 24,
            letterSpacing: -0.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'Scotland is available now. Other UK regions are coming soon.',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
          ),
        ),

        const SizedBox(height: 20),

        for (final region in regions)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: region.$4
                  ? Colors.white
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedRegion == region.$2
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        region.$1,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: region.$4
                              ? const Color(0xFF0F172A)
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        region.$3,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusChip(isAvailable: region.$4),
              ],
            ),
          ),
      ],
    );
  }
}

// SAVED TAB

class _SavedTab extends StatelessWidget {
  const _SavedTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: const [
        Text(
          'Saved resources',
          style: TextStyle(
            fontSize: 24,
            height: 30 / 24,
            letterSpacing: -0.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),

        SizedBox(height: 4),

        Text(
          '0 items bookmarked',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF475569),
          ),
        ),

        SizedBox(height: 20),

        _HorizontalEmptyCard(
          icon: Icons.bookmark_border,
          title: 'No saved resources yet',
          subtitle:
          'Bookmark lessons, past papers, or starter tasks from Scotland topics.',
        ),
      ],
    );
  }
}

// REGION GRID CARD

class _RegionGridCard extends StatelessWidget {
  final String name;
  final String curriculum;
  final bool isAvailable;
  final VoidCallback? onTap;

  const _RegionGridCard({
    required this.name,
    required this.curriculum,
    required this.isAvailable,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isAvailable ? Colors.white : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isAvailable
                  ? const Color(0xFF1E3A8A)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isAvailable
                                ? const Color(0xFF0F172A)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                      if (isAvailable)
                        const Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Color(0xFF1E3A8A),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    curriculum,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              _StatusChip(isAvailable: isAvailable),
            ],
          ),
        ),
      ),
    );
  }
}

// STATUS CHIP

class _StatusChip extends StatelessWidget {
  final bool isAvailable;

  const _StatusChip({
    required this.isAvailable,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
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
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isAvailable
                  ? const Color(0xFF003732)
                  : const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

// EMPTY CARD

class _HorizontalEmptyCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _HorizontalEmptyCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              icon,
              size: 18,
              color: const Color(0xFF475569),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Color(0xFF475569),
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

// BOTTOM NAVIGATION

class _TeacherBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _TeacherBottomNav({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home, 'Home'),
      (Icons.public_outlined, Icons.public, 'Regions'),
      (Icons.bookmark_border, Icons.bookmark, 'Saved'),
      (Icons.person_outline, Icons.person, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: List.generate(items.length, (index) {
              final active = index == selectedIndex;

              final color = active
                  ? const Color(0xFF1E3A8A)
                  : const Color(0xFF475569);

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFEFF0FF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Icon(
                          active ? items[index].$2 : items[index].$1,
                          size: 20,
                          color: color,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        items[index].$3,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
