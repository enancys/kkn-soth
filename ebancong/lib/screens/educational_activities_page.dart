// pages/educational_activities_page.dart
import 'package:flutter/material.dart';
import '../models/educational_activity_model.dart';
import '../services/educational_activity_service.dart';
import '../widgets/educational_activity_card.dart';
import '../widgets/add_educational_activity_dialog.dart';
import './educational_activity_detail_page.dart';

class EducationalActivitiesPage extends StatefulWidget {
  final int? childId;
  final String? childName;

  const EducationalActivitiesPage({super.key, this.childId, this.childName});

  @override
  State<EducationalActivitiesPage> createState() =>
      _EducationalActivitiesPageState();
}

class _EducationalActivitiesPageState extends State<EducationalActivitiesPage> {
  late Future<List<EducationalActivity>> _activitiesFuture;
  final List<EducationalActivity> _allActivities = [];
  final List<EducationalActivity> _filteredActivities = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadActivities();
    _searchController.addListener(_filterActivities);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadActivities() {
    setState(() {
      _activitiesFuture = EducationalActivityService.getActivities();
    });
  }

  void _filterActivities() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredActivities.clear();
        _filteredActivities.addAll(_allActivities);
      } else {
        _filteredActivities.clear();
        _filteredActivities.addAll(
          _allActivities.where(
            (activity) =>
                activity.title.toLowerCase().contains(query) ||
                activity.description?.toLowerCase().contains(query) == true ||
                activity.location?.toLowerCase().contains(query) == true ||
                activity.childName.toLowerCase().contains(query),
          ),
        );
      }
    });
  }

  void _showAddActivityDialog() {
    showDialog(
      context: context,
      builder: (context) => AddEducationalActivityDialog(
        onActivityAdded: _loadActivities,
        initialChildId: widget.childId,
      ),
    );
  }

  void _refreshData() {
    _loadActivities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.childName != null
              ? 'Aktivitas ${widget.childName}'
              : 'Aktivitas Edukasi',
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            onPressed: _showAddActivityDialog,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari aktivitas...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _filterActivities();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),

          // Activities List
          Expanded(
            child: FutureBuilder<List<EducationalActivity>>(
              future: _activitiesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingState();
                }

                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                // Update data
                _allActivities.clear();
                _allActivities.addAll(snapshot.data!);
                if (_filteredActivities.isEmpty) {
                  _filteredActivities.addAll(_allActivities);
                }

                // Filter by childId jika ada
                final activitiesToShow = widget.childId != null
                    ? _filteredActivities
                          .where(
                            (activity) => activity.childId == widget.childId,
                          )
                          .toList()
                    : _filteredActivities;

                if (activitiesToShow.isEmpty) {
                  return _buildEmptyState(
                    message: widget.childId != null
                        ? 'Tidak ada aktivitas untuk ${widget.childName}'
                        : 'Tidak ada aktivitas yang sesuai dengan pencarian',
                  );
                }

                return _buildActivitiesList(activitiesToShow);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddActivityDialog,
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // Di educational_activities_page.dart - UPDATE _buildActivitiesList
  Widget _buildActivitiesList(List<EducationalActivity> activities) {
    // Sort by date (newest first)
    activities.sort((a, b) => b.date.compareTo(a.date));

    return RefreshIndicator(
      onRefresh: () async {
        _loadActivities();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: activities.length,
        itemBuilder: (context, index) {
          final activity = activities[index];
          return GestureDetector(
            onTap: () {
              _showActivityDetail(activity);
            },
            child: EducationalActivityCard(
              activity: activity,
              onEdit: () => _showEditActivityDialog(activity),
              onDelete: () => _showDeleteDialog(activity),
            ),
          );
        },
      ),
    );
  }

  // ⭐⭐ TAMBAHKAN METHOD INI ⭐⭐
  void _showActivityDetail(EducationalActivity activity) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EducationalActivityDetailPage(activity: activity),
      ),
    );
  }

  void _showEditActivityDialog(EducationalActivity activity) {
    showDialog(
      context: context,
      builder: (context) => AddEducationalActivityDialog(
        onActivityAdded: _loadActivities,
        activityToEdit: activity,
      ),
    );
  }

  void _showDeleteDialog(EducationalActivity activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Aktivitas'),
        content: Text('Yakin ingin menghapus aktivitas "${activity.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteActivity(activity);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteActivity(EducationalActivity activity) async {
    try {
      await EducationalActivityService.deleteActivity(activity.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Aktivitas "${activity.title}" berhasil dihapus'),
            backgroundColor: Colors.green.shade500,
          ),
        );
        _loadActivities();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus aktivitas: $e'),
            backgroundColor: Colors.red.shade500,
          ),
        );
      }
    }
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 120,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 80,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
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

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Terjadi Kesalahan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loadActivities,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({String? message}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.celebration_rounded,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum Ada Aktivitas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message ?? 'Tambahkan aktivitas edukasi pertama Anda',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showAddActivityDialog,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Aktivitas'),
          ),
        ],
      ),
    );
  }
}
