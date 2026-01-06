import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shimmer/shimmer.dart';

class MenuSection extends StatefulWidget {
  const MenuSection({super.key});

  @override
  State<MenuSection> createState() => _MenuSectionState();
}

class _MenuSectionState extends State<MenuSection> {
  List<dynamic> menus = [];
  bool isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    fetchMenus();
  }

  Future<void> fetchMenus() async {
    const url = "https://soth-ebancong.my.id/api/menus";

    try {
      await Future.delayed(const Duration(milliseconds: 800));

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          menus = data["data"];
          isLoading = false;
          _hasError = false;
        });
      } else {
        setState(() {
          isLoading = false;
          _hasError = true;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: _buildContent(context, constraints),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, BoxConstraints constraints) {
    if (isLoading) {
      return _buildShimmerLoading(context);
    }

    if (_hasError) {
      return _buildErrorState(context);
    }

    // Ambil hanya 6 menu pertama
    final displayedMenus = menus.take(6).toList();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _getHorizontalPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with subtle animation
          _buildSectionHeader(context),
          SizedBox(height: _getSpacing(context, 8, 12, 16)),

          // Menu Grid
          _buildMenuGrid(displayedMenus, context),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 375;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 600),
      opacity: isLoading ? 0 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Menu Utama",
            style: TextStyle(
              fontSize: _getFontSize(context, 20, 24, 28),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: isSmallScreen ? -0.3 : -0.5,
              height: 1.2,
            ),
          ),
          SizedBox(height: isSmallScreen ? 2 : 4),
          Text(
            "Pilih menu yang Anda butuhkan",
            style: TextStyle(
              fontSize: _getFontSize(context, 12, 14, 16),
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGrid(List<dynamic> menus, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(context);
    final isSmallScreen = screenWidth < 375;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: _getSpacing(context, 8, 12, 16),
        mainAxisSpacing: _getSpacing(context, 12, 16, 20),
        childAspectRatio: _getChildAspectRatio(context),
      ),
      itemCount: menus.length,
      itemBuilder: (context, index) {
        final menu = menus[index];
        String? iconUrl = menu['icon_url'] != null
            ? "https://soth-ebancong.my.id/storage/${menu['icon_url']}"
            : null;

        return _buildMenuCard(menu, iconUrl, context, index);
      },
    );
  }

  Widget _buildMenuCard(
    Map<String, dynamic> menu,
    String? iconUrl,
    BuildContext context,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 375;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          if (menu["route_name"] != null) {
            Navigator.pushNamed(context, "${menu['route_name']}");
          }
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(isSmallScreen ? 16 : 20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isSmallScreen ? 0.05 : 0.08),
                blurRadius: isSmallScreen ? 12 : 16,
                offset: const Offset(0, 4),
                spreadRadius: -2,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated icon container
                _buildAnimatedIcon(iconUrl, context),
                SizedBox(height: isSmallScreen ? 8 : 12),

                // Menu name
                _buildMenuName(menu["name"] ?? "-", context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(String? iconUrl, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 375;
    final iconSize = screenWidth < 375 ? 56 : 64;
    final innerIconSize = screenWidth < 375 ? 24 : 32;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: iconSize.toDouble(),
      height: iconSize.toDouble(),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blueAccent.withOpacity(0.15),
            Colors.lightBlueAccent.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
        boxShadow: [
          BoxShadow(
            color: Colors.blueAccent.withOpacity(0.1),
            blurRadius: isSmallScreen ? 6 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: iconUrl != null
                ? Image.network(
                    iconUrl,
                    height: innerIconSize.toDouble(),
                    width: innerIconSize.toDouble(),
                    headers: {'User-Agent': 'Flutter-App', 'Accept': 'image/*'},
                    errorBuilder: (_, __, ___) => _buildFallbackIcon(context),
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        width: innerIconSize * 0.5,
                        height: innerIconSize * 0.5,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blueAccent,
                          ),
                        ),
                      );
                    },
                  )
                : _buildFallbackIcon(context),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 16),
                onTap: () {},
                splashColor: Colors.blueAccent.withOpacity(0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackIcon(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final iconSize = screenWidth < 375 ? 24 : 32;

    return Icon(
      Icons.widgets_outlined,
      size: iconSize.toDouble(),
      color: Colors.blueAccent,
    );
  }

  Widget _buildMenuName(String name, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 375;
    final isLargeScreen = screenWidth > 600;

    return Flexible(
      child: Text(
        name,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: isSmallScreen ? 11 : (isLargeScreen ? 13 : 12),
          fontWeight: FontWeight.w600,
          color: Colors.black87,
          height: 1.4,
        ),
        maxLines: isSmallScreen ? 1 : 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildShimmerLoading(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(context);
    final isSmallScreen = screenWidth < 375;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _getHorizontalPadding(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isSmallScreen ? 100 : 120,
                  height: isSmallScreen ? 24 : 28,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                Container(
                  width: isSmallScreen ? 150 : 180,
                  height: isSmallScreen ? 14 : 16,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(isSmallScreen ? 6 : 8),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: _getSpacing(context, 16, 20, 24)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: _getSpacing(context, 8, 12, 16),
              mainAxisSpacing: _getSpacing(context, 12, 16, 20),
              childAspectRatio: _getChildAspectRatio(context),
            ),
            itemBuilder: (context, index) {
              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      isSmallScreen ? 16 : 20,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 375;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _getHorizontalPadding(context),
        vertical: isSmallScreen ? 20 : 40,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            width: isSmallScreen ? 80 : 100,
            height: isSmallScreen ? 80 : 100,
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              size: isSmallScreen ? 36 : 48,
              color: Colors.redAccent,
            ),
          ),
          SizedBox(height: isSmallScreen ? 16 : 24),
          Text(
            "Gagal Memuat Menu",
            style: TextStyle(
              fontSize: _getFontSize(context, 16, 18, 20),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 20 : 0),
            child: Text(
              "Terjadi kesalahan saat mengambil data",
              style: TextStyle(
                fontSize: _getFontSize(context, 12, 14, 16),
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: isSmallScreen ? 16 : 24),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                isLoading = true;
                _hasError = false;
              });
              fetchMenus();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(isSmallScreen ? 10 : 12),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 20 : 24,
                vertical: isSmallScreen ? 12 : 14,
              ),
            ),
            icon: Icon(Icons.refresh, size: isSmallScreen ? 18 : 20),
            label: Text(
              "Coba Lagi",
              style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for responsive design

  double _getHorizontalPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return 12; // Very small phones
    if (screenWidth < 375) return 14; // Small phones
    if (screenWidth < 414) return 16; // Medium phones
    return 20; // Large phones and tablets
  }

  double _getFontSize(
    BuildContext context,
    double small,
    double medium,
    double large,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return small;
    if (screenWidth < 414) return medium;
    return large;
  }

  double _getSpacing(
    BuildContext context,
    double small,
    double medium,
    double large,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 360) return small;
    if (screenWidth < 414) return medium;
    return large;
  }

  int _getCrossAxisCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 320) return 2; // Very small screens
    if (screenWidth < 375) return 3;
    if (screenWidth < 600) return 3;
    if (screenWidth < 900) return 4;
    return 6; // Large tablets
  }

  double _getChildAspectRatio(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < 320) return 0.75; // Very small screens
    if (screenWidth < 375) return 0.8;
    if (screenWidth < 600) return 0.85;
    return 0.9; // Tablets and larger
  }
}
