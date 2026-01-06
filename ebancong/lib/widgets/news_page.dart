import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/news_service.dart';
import '../models/news_model.dart';
import '../widgets/news_card.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage>
    with SingleTickerProviderStateMixin {
  final NewsService newsService = NewsService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  List<NewsModel> _newsList = [];
  List<NewsModel> _filteredNewsList = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSearching = false;
  String _selectedCategory = 'Semua';
  String _selectedSubCategory = 'semua';

  // Modern color palette
  final Color _primaryColor = const Color(0xFF6366F1);
  final Color _secondaryColor = const Color(0xFF8B5CF6);
  final Color _backgroundColor = const Color(0xFFF8FAFC);
  final Color _surfaceColor = Colors.white;
  final Color _textPrimary = const Color(0xFF1F2937);
  final Color _textSecondary = const Color(0xFF6B7280);

  final List<Map<String, dynamic>> _categories = [
    {
      'label': 'Semua',
      'icon': Icons.all_inclusive_rounded,
      'gradient': [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    },
    {
      'label': 'Artikel',
      'icon': Icons.article_rounded,
      'gradient': [Color(0xFF3B82F6), Color(0xFF60A5FA)],
    },
    {
      'label': 'Video',
      'icon': Icons.video_library_rounded,
      'gradient': [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
    },
    {
      'label': 'Materi',
      'icon': Icons.menu_book_rounded,
      'gradient': [Color(0xFFF59E0B), Color(0xFFFBBF24)],
    },
    {
      'label': 'Kegiatan',
      'icon': Icons.event_rounded,
      'gradient': [Color(0xFF10B981), Color(0xFF34D399)],
    },
  ];

  final List<Map<String, dynamic>> _subCategories = [
    {
      'label': 'Semua',
      'value': 'semua',
      'icon': Icons.all_inclusive_rounded,
      'color': Color(0xFF9CA3AF),
    },
    {
      'label': 'Kesehatan',
      'value': 'kesehatan',
      'icon': Icons.health_and_safety_rounded,
      'color': Color(0xFFEF4444),
    },
    {
      'label': 'MPASI',
      'value': 'mpasi',
      'icon': Icons.fastfood_rounded,
      'color': Color(0xFFF59E0B),
    },
    {
      'label': 'Pendidikan',
      'value': 'pendidikan',
      'icon': Icons.school_rounded,
      'color': Color(0xFF3B82F6),
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _loadNews();
    _searchController.addListener(_onSearchChanged);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final news = await newsService.getNews(perPage: 20);
      await Future.delayed(const Duration(milliseconds: 300)); // Smooth delay
      setState(() {
        _newsList = news;
        _filteredNewsList = news;
      });
      _animationController.forward();
    } catch (e) {
      print('Error loading news: $e');
      setState(() {
        _hasError = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _isSearching = query.isNotEmpty;
    });
    _filterNews();
  }

  void _filterNews() {
    final query = _searchController.text.toLowerCase();
    final category = _selectedCategory;
    final subCategory = _selectedSubCategory;

    setState(() {
      _filteredNewsList = _newsList.where((news) {
        final matchesCategory =
            category == 'Semua' || news.category == category;
        final matchesSubCategory =
            subCategory == 'semua' ||
            (news.subCategory.toLowerCase() == subCategory);
        final matchesSearch =
            query.isEmpty ||
            news.title.toLowerCase().contains(query) ||
            (news.excerpt.toLowerCase().contains(query) ?? false);

        return matchesCategory && matchesSubCategory && matchesSearch;
      }).toList();
    });
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      if (category != 'Semua') {
        _selectedSubCategory = 'semua';
      }
    });
    _filterNews();
  }

  void _onSubCategorySelected(String subCategory) {
    setState(() {
      _selectedSubCategory = subCategory;
    });
    _filterNews();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
    });
    _filterNews();
  }

  Future<void> _onRefresh() async {
    await _loadNews();
  }

  void _navigateToDetail(NewsModel news) {
    Navigator.pushNamed(context, '/news_detail', arguments: news);
  }

  Widget _buildModernSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              style: TextStyle(
                fontSize: 16,
                color: _textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              decoration: InputDecoration(
                hintText: 'Cari artikel, video, materi...',
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: Icon(
                    Icons.search_rounded,
                    color: _primaryColor,
                    size: 24,
                  ),
                ),
                suffixIcon: _isSearching
                    ? IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade100,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            color: Colors.grey.shade600,
                            size: 18,
                          ),
                        ),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 18,
                ),
                isDense: true,
              ),
              cursorColor: _primaryColor,
              cursorWidth: 1.5,
              cursorHeight: 20,
            ),
          ),
          if (!_isSearching)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: IconButton(
                onPressed: () {
                  // Filter action
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_primaryColor, _secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.filter_list_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 56,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category['label'];

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _onCategorySelected(category['label']),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isSelected
                      ? LinearGradient(
                          colors: category['gradient'],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  color: isSelected ? null : Colors.transparent,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: (_categories[index]['gradient'][0] as Color)
                                .withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : Colors.grey.shade200,
                      width: 1.5,
                    ),
                    color: isSelected ? null : _surfaceColor,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Icon(
                          category['icon'],
                          size: 20,
                          color: isSelected ? Colors.white : _textPrimary,
                          key: ValueKey(isSelected),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category['label'],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : _textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubCategoryChips() {
    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _subCategories.length,
        itemBuilder: (context, index) {
          final subCategory = _subCategories[index];
          final isSelected = _selectedSubCategory == subCategory['value'];
          final isDisabled = _selectedCategory != 'Semua';

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isDisabled
                    ? null
                    : () => _onSubCategorySelected(subCategory['value']),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? subCategory['color'] as Color
                        : isDisabled
                        ? Colors.grey.shade50
                        : _surfaceColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : isDisabled
                          ? Colors.grey.shade200
                          : Colors.grey.shade200,
                      width: 1.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: (subCategory['color'] as Color)
                                  .withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        subCategory['icon'],
                        size: 18,
                        color: isSelected
                            ? Colors.white
                            : isDisabled
                            ? Colors.grey.shade400
                            : subCategory['color'] as Color,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        subCategory['label'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : isDisabled
                              ? Colors.grey.shade400
                              : _textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNewsGrid(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = _getCrossAxisCount(screenWidth);

    return Padding(
      padding: EdgeInsets.only(
        left: _getGridPadding(screenWidth),
        right: _getGridPadding(screenWidth),
        bottom: 32,
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: _getGridSpacing(screenWidth),
          mainAxisSpacing: _getGridSpacing(screenWidth),
          childAspectRatio: _getAspectRatio(screenWidth, crossAxisCount),
        ),
        itemCount: _filteredNewsList.length,
        itemBuilder: (context, index) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Transform.translate(
              offset: Offset(0, index * 20.0),
              child: NewsCard(
                news: _filteredNewsList[index],
                onTap: () => _navigateToDetail(_filteredNewsList[index]),
                showCategoryBadge: true,
                showAuthorInfo: true,
                showDateInfo: true,
                showExcerpt: true,
              ),
            ),
          );
        },
      ),
    );
  }

  int _getCrossAxisCount(double screenWidth) {
    if (screenWidth > 1200) return 4;
    if (screenWidth > 900) return 3;
    if (screenWidth > 600) return 2;
    return 1;
  }

  double _getGridSpacing(double screenWidth) {
    if (screenWidth > 1200) return 24;
    if (screenWidth > 900) return 20;
    if (screenWidth > 600) return 16;
    return 12;
  }

  double _getGridPadding(double screenWidth) {
    if (screenWidth > 1200) return 32;
    if (screenWidth > 900) return 24;
    if (screenWidth > 600) return 20;
    return 16;
  }

  double _getAspectRatio(double screenWidth, int crossAxisCount) {
    if (screenWidth > 1200) return 0.85;
    if (screenWidth > 900) return 0.9;
    if (screenWidth > 600) return 1.05;
    return 1.4;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    _primaryColor.withOpacity(0.1),
                    _secondaryColor.withOpacity(0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                Icons.article_outlined,
                size: 64,
                color: _primaryColor,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Belum ada berita',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: -0.5,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Berita akan muncul di sini',
              style: TextStyle(
                fontSize: 16,
                color: _textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
                shadowColor: Colors.transparent,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Refresh',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: NestedScrollView(
        controller: _scrollController,
        physics: const ClampingScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Modern App Bar
            SliverAppBar(
              expandedHeight: 180,
              floating: true,
              pinned: true,
              snap: false,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_primaryColor, _secondaryColor],
                      stops: [0.0, 0.8],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 24,
                        right: 24,
                        top: 16,
                        bottom: 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'Berita & Artikel',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Informasi terkini untuk keluarga sehat',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w400,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(child: _buildModernSearchBar()),

            // Results Counter
            if (_isSearching && _filteredNewsList.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '${_filteredNewsList.length} hasil ditemukan',
                    style: TextStyle(
                      fontSize: 15,
                      color: _textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

            // Category Section
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Kategori',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCategoryChips(),
                ],
              ),
            ),

            // Sub Category Section
            if (_selectedCategory == 'Semua')
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'Sub Kategori',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSubCategoryChips(),
                  ],
                ),
              ),

            // Loading indicator
            if (_isLoading)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 80),
                  child: Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: _primaryColor,
                            backgroundColor: _primaryColor.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Memuat berita...',
                          style: TextStyle(
                            color: _textSecondary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ];
        },
        body: _isLoading
            ? _buildLoadingSkeleton()
            : RefreshIndicator(
                onRefresh: _onRefresh,
                color: _primaryColor,
                backgroundColor: _surfaceColor,
                displacement: 40,
                edgeOffset: 20,
                child: _filteredNewsList.isEmpty
                    ? SingleChildScrollView(child: _buildEmptyState())
                    : _buildNewsGrid(context),
              ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: EdgeInsets.all(
        _getGridPadding(MediaQuery.of(context).size.width),
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: _surfaceColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 20,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 24,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 24,
                      width: 250,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      height: 16,
                      width: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
