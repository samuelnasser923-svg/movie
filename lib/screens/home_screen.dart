import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/nav_icons.dart';
import '../widgets/poster_card.dart';
import '../widgets/script_heading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _featuredPosters = <String>[
    'assets/images/posters/baby_driver.jpg',
    'assets/images/posters/1917.png',
    'assets/images/posters/cap_tws.jpg',
  ];

  static const List<String> _actionPosters = <String>[
    'assets/images/posters/cap_tfa.jpg',
    'assets/images/posters/dark_knight.jpg',
    'assets/images/posters/black_widow.jpg',
  ];

  final PageController _pageController = PageController(
    viewportFraction: 0.58,
    initialPage: 1,
  );

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHero(width),
                  const SizedBox(height: 2),
                  _buildWatchNow(width),
                  const SizedBox(height: 4),
                  _buildActionHeader(),
                  const SizedBox(height: 10),
                  _buildActionRow(width),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildHero(double width) {
    final double heroHeight = width * 1.16;
    final double carouselTop = width * 0.31;
    final double carouselHeight = heroHeight - carouselTop;

    return SizedBox(
      height: heroHeight,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: 24,
                      sigmaY: 24,
                      tileMode: TileMode.decal,
                    ),
                    child: Image.asset(
                      _featuredPosters[1],
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  const ColoredBox(color: Color(0xCC0C0C0C)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xE60C0C0C),
                          Color(0x660C0C0C),
                          AppColors.background,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 64,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: width * 1.3,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Text(
                    '1917',
                    style: TextStyle(
                      fontFamily: 'Anton',
                      fontSize: 220,
                      height: 1,
                      letterSpacing: 1,
                      color: const Color(0xFF2B2B2B),
                      shadows: const <Shadow>[
                        Shadow(
                          color: Color(0x33000000),
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: ScriptHeading(
                text: 'Announcements...',
                width: width * 0.90,
                height: 115,
                fontFamily: 'Caveat',
                variationWeight: 700,
              ),
            ),
          ),
          Positioned(
            top: carouselTop,
            left: 0,
            right: 0,
            height: carouselHeight,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _featuredPosters.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (BuildContext context, int index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: PosterCard(
                        image: _featuredPosters[index],
                        width: width * 0.55,
                        radius: 18,
                        badgeCompact: false,
                        badgeTop: 6,
                        badgeLeft: 8,
                      ),
                    ),
                  ),
                  builder: (BuildContext context, Widget? child) {
                    final double page = _pageController.hasClients
                        ? (_pageController.page ?? 1)
                        : 1;
                    final double distance = (index - page)
                        .abs()
                        .clamp(0.0, 1.0);

                    return Transform.translate(
                      offset: Offset(0, 18 * distance),
                      child: Transform.scale(
                        scale: 1 - (0.035 * distance),
                        child: child,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchNow(double width) {
    return SizedBox(
      height: 140,
      child: Transform.translate(
        offset: const Offset(0, -20),
        child: Align(
          alignment: Alignment.topCenter,
          child: ScriptHeading(
            text: 'Watch Now',
            width: width * 0.84,
            height: 130,
            fontFamily: 'CaveatBrush',
          ),
        ),
      ),
    );
  }

  Widget _buildActionHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        height: 24,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Action',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 1,
                color: AppColors.textPrimary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'See More',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: AppColors.yellow,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: AppColors.yellow,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow(double width) {
    final double cardWidth = width * 0.345;

    return SizedBox(
      height: cardWidth * 1.5,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _actionPosters.length,
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(width: 14);
        },
        itemBuilder: (BuildContext context, int index) {
          return PosterCard(
            image: _actionPosters[index],
            width: cardWidth,
            radius: 16,
            badgeTop: 8,
            badgeLeft: 8,
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return Positioned(
      left: 10,
      right: 10,
      bottom: 0,
      child: Container(
        height: 86,
        decoration: BoxDecoration(
          color: AppColors.navBar,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            _navItem(
              HomeNavIcon(
                color: AppColors.yellow,
                holeColor: AppColors.navBar,
              ),
            ),
            _navItem(
              SearchNavIcon(
                color: Colors.white,
                holeColor: AppColors.navBar,
              ),
            ),
            _navItem(
              TagNavIcon(holeColor: AppColors.navBar),
            ),
            _navItem(const ProfileNavIcon()),
          ],
        ),
      ),
    );
  }

  Widget _navItem(Widget icon) {
    return Expanded(
      child: Center(child: icon),
    );
  }
}
