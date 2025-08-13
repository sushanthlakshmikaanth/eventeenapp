import 'package:flutter/material.dart';
import '../theme/app_styles.dart';
import '../widgets/sidebar_navigation.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_navigation.dart';
import 'home_screen.dart';
import 'event_organizers_screen.dart';
import 'vendors_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedSidebarIndex = 0;
  int _selectedBottomIndex = 0;

  final List<Widget> _sidebarScreens = [
    const HomeContent(),
    const Center(child: Text('Messages')),
    const Center(child: Text('Calendar')),
    const Center(child: Text('Bookmarks')),
    const Center(child: Text('Settings')),
  ];

  final List<Widget> _bottomScreens = [
    const HomeContent(),
    const VendorsScreen(),
    const Center(child: Text('Explore')),
    const Center(child: Text('Schedule')),
    const Center(child: Text('AI Agent')),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: !isDesktop
          ? Drawer(
              child: SidebarNavigation(
                selectedIndex: _selectedSidebarIndex,
                onItemSelected: (index) {
                  setState(() {
                    _selectedSidebarIndex = index;
                  });
                  Navigator.pop(context);
                },
              ),
            )
          : null,
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                if (isDesktop)
                  SidebarNavigation(
                    selectedIndex: _selectedSidebarIndex,
                    onItemSelected: (index) {
                      setState(() {
                        _selectedSidebarIndex = index;
                      });
                    },
                  ),
                Expanded(
                  child: isDesktop
                      ? _sidebarScreens[_selectedSidebarIndex]
                      : _bottomScreens[_selectedBottomIndex],
                ),
              ],
            ),
          ),
          if (!isDesktop)
            CustomBottomNavigation(
              selectedIndex: _selectedBottomIndex,
              onItemSelected: (index) {
                setState(() {
                  _selectedBottomIndex = index;
                });
              },
            ),
        ],
      ),
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppHeader(
          onMenuPressed: MediaQuery.of(context).size.width <= 768
              ? () => Scaffold.of(context).openDrawer()
              : null,
        ),
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chennai, India',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 16),
              Container(
                height: 48,
                decoration: AppDecorations.searchBarDecoration,
                child: const Row(
                  children: [
                    SizedBox(width: 16),
                    Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search vendors, services...',
                          hintStyle: AppTextStyles.body2,
                          border: InputBorder.none,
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.videocam,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Videographer',
                            style: AppTextStyles.body2.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.camera_alt,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Photographer',
                            style: AppTextStyles.body2.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Wedding Season Special',
                              style: AppTextStyles.heading1.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Get exclusive discounts on wedding packages',
                              style: AppTextStyles.body2.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text('Explore'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Image.asset(
                        'assets/image1.png',
                        height: 120,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.celebration,
                              size: 60,
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Event Organisers',
                      style: AppTextStyles.heading2,
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EventOrganizersScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'See all',
                        style: AppTextStyles.body2.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _EventOrganizerCard(
                        title: 'International Band Music',
                        location: 'Chennai, India',
                        price: '₹15,000 - ₹18,000',
                        rating: '+20 Going',
                        imageColor: Colors.pink[100]!,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _EventOrganizerCard(
                        title: 'Jo Malone London\'s',
                        location: 'Chennai, India',
                        price: '₹15,000 - ₹18,000',
                        rating: '+20 Going',
                        imageColor: Colors.orange[100]!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EventOrganizerCard extends StatelessWidget {
  final String title;
  final String location;
  final String price;
  final String rating;
  final Color imageColor;

  const _EventOrganizerCard({
    required this.title,
    required this.location,
    required this.price,
    required this.rating,
    required this.imageColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: imageColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    icon: const Icon(Icons.bookmark_border),
                    onPressed: () {},
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.heading3,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  price,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Stack(
                      children: List.generate(
                        3,
                        (index) => Container(
                          margin: EdgeInsets.only(left: index * 20.0),
                          child: CircleAvatar(
                            radius: 12,
                            backgroundImage: NetworkImage(
                              'https://placekitten.com/${200 + index}/${200 + index}',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 60),
                    Text(
                      rating,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
