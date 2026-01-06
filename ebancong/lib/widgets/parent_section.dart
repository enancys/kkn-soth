// widgets/parent_section.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../services/parent_service.dart';

class ParentSection extends StatefulWidget {
  const ParentSection({super.key});

  @override
  State<ParentSection> createState() => _ParentSectionState();
}

class _ParentSectionState extends State<ParentSection>
    with SingleTickerProviderStateMixin {
  late Future<Map<String, dynamic>?> _parentFuture;
  bool _isHovered = false;

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _borderRadiusAnimation;
  late Animation<double> _shadowAnimation;
  late Animation<Color?> _gradientAnimation1;
  late Animation<Color?> _gradientAnimation2;

  @override
  void initState() {
    super.initState();

    // Setup animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Staggered animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
          ),
        );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );

    _borderRadiusAnimation = Tween<double>(begin: 30, end: 20).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _shadowAnimation = Tween<double>(begin: 0, end: 20).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _gradientAnimation1 = ColorTween(
      begin: Colors.blue.shade50,
      end: Colors.blue.shade100,
    ).animate(_animationController);

    _gradientAnimation2 = ColorTween(
      begin: Colors.purple.shade50,
      end: Colors.purple.shade100,
    ).animate(_animationController);

    _loadParentData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadParentData() async {
    try {
      print('🔄 Starting to load parent data...');

      final isLoggedIn = await AuthService.isLoggedIn();
      final token = await AuthService.getToken();
      final userData = await AuthService.getUser();

      if (!isLoggedIn || token == null || userData == null) {
        print('❌ User not properly logged in or data missing');
        setState(() {
          _parentFuture = Future.value(null);
        });
        return;
      }

      print('✅ User is logged in, loading parent data...');

      setState(() {
        _parentFuture = ParentService.getMyParent();
      });

      // Start animation with delay
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _animationController.forward();
        }
      });
    } catch (e) {
      print('❌ Error in _loadParentData: $e');
      setState(() {
        _parentFuture = Future.error(e.toString());
      });
    }
  }

  void _refreshData() {
    _animationController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _parentFuture = ParentService.getMyParent();
        });
        _animationController.forward();
      }
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi';
    } else if (hour < 15) {
      return 'Selamat Siang';
    } else if (hour < 19) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  Widget _buildAnimatedCard({required Widget child}) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value * (_isHovered ? 1.02 : 1.0),
            child: Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.translate(
                offset: _slideAnimation.value,
                child: child,
              ),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(_isHovered ? -0.05 : 0.0),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final isMediumScreen = screenWidth < 600;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 12 : 16,
        vertical: 8,
      ),
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _parentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState(isSmallScreen);
          }

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString(), isSmallScreen);
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return _buildNotLoggedInState(isSmallScreen);
          }

          final parentData = snapshot.data!;
          return _buildParentCard(parentData, isSmallScreen, isMediumScreen);
        },
      ),
    );
  }

  Widget _buildParentCard(
    Map<String, dynamic> parentData,
    bool isSmallScreen,
    bool isMediumScreen,
  ) {
    final String displayName = _getDisplayName(parentData);

    return _buildAnimatedCard(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_borderRadiusAnimation.value),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _gradientAnimation1.value ?? Colors.blue.shade50,
              _gradientAnimation2.value ?? Colors.purple.shade50,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.15),
              blurRadius: _shadowAnimation.value,
              spreadRadius: _shadowAnimation.value * 0.2,
              offset: Offset(0, _shadowAnimation.value * 0.2),
            ),
            if (_isHovered)
              BoxShadow(
                color: Colors.blue.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(_borderRadiusAnimation.value),
          child: InkWell(
            onTap: () {
              // Add tap feedback
              _animationController.reverse().then((_) {
                _animationController.forward();
              });
            },
            borderRadius: BorderRadius.circular(_borderRadiusAnimation.value),
            child: Container(
              padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  _borderRadiusAnimation.value,
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Avatar Section with animation
                  _buildAvatarSection(isSmallScreen),
                  SizedBox(width: isSmallScreen ? 12 : 16),

                  // User Info Section
                  Expanded(
                    child: _buildUserInfoSection(
                      displayName,
                      isSmallScreen,
                      isMediumScreen,
                    ),
                  ),

                  // Action Button
                  _buildActionButton(isSmallScreen),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection(bool isSmallScreen) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      width: isSmallScreen ? 50 : 60,
      height: isSmallScreen ? 50 : 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.withOpacity(0.9),
            Colors.purple.withOpacity(0.7),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
          if (_isHovered)
            BoxShadow(
              color: Colors.purple.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              Icons.family_restroom_rounded,
              size: isSmallScreen ? 24 : 28,
              color: Colors.white,
            ),
          ),
          // Pulsating circle effect
          if (_animationController.status == AnimationStatus.forward)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Opacity(
                    opacity: 1.0 - _animationController.value,
                    child: Transform.scale(
                      scale: 1.0 + _animationController.value * 0.3,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection(
    String displayName,
    bool isSmallScreen,
    bool isMediumScreen,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting with fade in
        FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            _getGreeting(),
            style: TextStyle(
              fontSize: isSmallScreen ? 11 : 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Name with slide in
        SlideTransition(
          position: _slideAnimation,
          child: Text(
            displayName,
            style: TextStyle(
              fontSize: isSmallScreen
                  ? 16
                  : isMediumScreen
                  ? 18
                  : 20,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
              height: 1.2,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 6),

        // Role badge with scale animation
        ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 10 : 12,
              vertical: isSmallScreen ? 3 : 4,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.blue.withOpacity(0.15),
                  Colors.purple.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.3), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.family_restroom_rounded,
                  size: isSmallScreen ? 10 : 12,
                  color: Colors.blue,
                ),
                SizedBox(width: isSmallScreen ? 4 : 6),
                Text(
                  'Orang Tua',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 10 : 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(bool isSmallScreen) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isSmallScreen ? 36 : 40,
      height: isSmallScreen ? 36 : 40,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(_isHovered ? 0.95 : 0.85),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isHovered ? 0.15 : 0.05),
            blurRadius: _isHovered ? 12 : 8,
            offset: const Offset(0, 2),
          ),
          if (_isHovered)
            BoxShadow(
              color: Colors.blue.withOpacity(0.2),
              blurRadius: 15,
              spreadRadius: 2,
            ),
        ],
      ),
      child: IconButton(
        onPressed: () {
          // Add haptic feedback
          HapticFeedback.lightImpact();
          _refreshData();
        },
        icon: AnimatedRotation(
          duration: const Duration(milliseconds: 500),
          turns: _parentFuture == null ? 0 : 1,
          child: Icon(
            Icons.refresh_rounded,
            size: isSmallScreen ? 18 : 20,
            color: Colors.blue.shade700,
          ),
        ),
        padding: EdgeInsets.zero,
        splashRadius: isSmallScreen ? 18 : 20,
      ),
    );
  }

  String _getDisplayName(Map<String, dynamic> parentData) {
    return parentData['parent_name'] ??
        parentData['greeting_name'] ??
        parentData['name'] ??
        'Orang Tua';
  }

  Widget _buildLoadingState(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Animated avatar skeleton
          Container(
            width: isSmallScreen ? 50 : 60,
            height: isSmallScreen ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Animated greeting skeleton
                _buildSkeleton(
                  width: 80,
                  height: 12,
                  borderRadius: 6,
                  isSmallScreen: isSmallScreen,
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                // Animated name skeleton
                _buildSkeleton(
                  width: 120,
                  height: isSmallScreen ? 16 : 18,
                  borderRadius: 8,
                  isSmallScreen: isSmallScreen,
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                // Animated role skeleton
                _buildSkeleton(
                  width: 60,
                  height: 20,
                  borderRadius: 10,
                  isSmallScreen: isSmallScreen,
                ),
              ],
            ),
          ),
          // Animated refresh button skeleton
          Container(
            width: isSmallScreen ? 36 : 40,
            height: isSmallScreen ? 36 : 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton({
    required double width,
    required double height,
    required double borderRadius,
    required bool isSmallScreen,
  }) {
    return Container(
      width: width * (isSmallScreen ? 0.9 : 1.0),
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: LinearProgressIndicator(
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
          minHeight: height,
        ),
      ),
    );
  }

  Widget _buildErrorState(String error, bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Error icon with animation
          Container(
            width: isSmallScreen ? 50 : 60,
            height: isSmallScreen ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.red.shade100, width: 2),
            ),
            child: Center(
              child: Icon(
                Icons.error_outline_rounded,
                size: isSmallScreen ? 24 : 28,
                color: Colors.red.shade400,
              ),
            ),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Terjadi Kesalahan",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 2 : 4),
                Text(
                  error.length > 50 ? "${error.substring(0, 50)}..." : error,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 12,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                // Animated retry button
                GestureDetector(
                  onTap: _refreshData,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 10 : 12,
                      vertical: isSmallScreen ? 5 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.1),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: isSmallScreen ? 12 : 14,
                          color: Colors.blue.shade600,
                        ),
                        SizedBox(width: isSmallScreen ? 4 : 6),
                        Text(
                          "Coba Lagi",
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotLoggedInState(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Login icon with animation
          Container(
            width: isSmallScreen ? 50 : 60,
            height: isSmallScreen ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.orange.shade100, width: 2),
            ),
            child: Center(
              child: Icon(
                Icons.login_rounded,
                size: isSmallScreen ? 24 : 28,
                color: Colors.orange.shade400,
              ),
            ),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Silakan Login",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 2 : 4),
                Text(
                  "Login untuk melihat data orang tua",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 11 : 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                SizedBox(height: isSmallScreen ? 6 : 8),
                // Animated refresh button
                GestureDetector(
                  onTap: _refreshData,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 10 : 12,
                      vertical: isSmallScreen ? 5 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.1),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: isSmallScreen ? 12 : 14,
                          color: Colors.blue.shade600,
                        ),
                        SizedBox(width: isSmallScreen ? 4 : 6),
                        Text(
                          "Refresh",
                          style: TextStyle(
                            fontSize: isSmallScreen ? 11 : 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.blue.shade600,
                          ),
                        ),
                      ],
                    ),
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
