// widgets/add_educational_activity_dialog.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/educational_activity_model.dart';
import '../services/educational_activity_service.dart';
import '../services/childern_service.dart';

class AddEducationalActivityDialog extends StatefulWidget {
  final VoidCallback onActivityAdded;
  final EducationalActivity? activityToEdit;
  final int? initialChildId;

  const AddEducationalActivityDialog({
    super.key,
    required this.onActivityAdded,
    this.activityToEdit,
    this.initialChildId,
  });

  @override
  State<AddEducationalActivityDialog> createState() =>
      _AddEducationalActivityDialogState();
}

class _AddEducationalActivityDialogState
    extends State<AddEducationalActivityDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  File? _selectedImage;
  int? _selectedChildId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  List<Map<String, dynamic>> _children = [];

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadChildren();
    _initializeForm();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    if (widget.activityToEdit != null) {
      _titleController.text = widget.activityToEdit!.title;
      _descriptionController.text = widget.activityToEdit!.description ?? '';
      _locationController.text = widget.activityToEdit!.location ?? '';
      _selectedChildId = widget.activityToEdit!.childId;
      _selectedDate = widget.activityToEdit!.date;
      _dateController.text = _formatDate(widget.activityToEdit!.date);
    } else if (widget.initialChildId != null) {
      _selectedChildId = widget.initialChildId;
    }
  }

  Future<void> _loadChildren() async {
    try {
      final children = await ChildrenService.getChildren();
      setState(() {
        _children = children; // ✅ Already List<Map<String, dynamic>>
      });

      // Jika hanya ada 1 child dan tidak ada initial selection, auto select
      if (_children.length == 1 && _selectedChildId == null) {
        _selectedChildId = _children.first['id']; // ✅ Access as map key
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat data anak: $e'),
            backgroundColor: Colors.red.shade500,
          ),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: Colors.red.shade500,
          ),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.purple,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih anak terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> formData = {
        'child_id': _selectedChildId!,
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'date': _selectedDate.toIso8601String().split('T')[0],
        'location': _locationController.text.trim(),
      };

      if (widget.activityToEdit != null) {
        // Update existing activity
        await EducationalActivityService.updateActivity(
          widget.activityToEdit!.id,
          formData,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Aktivitas berhasil diupdate'),
              backgroundColor: Colors.green.shade500,
            ),
          );
        }
      } else {
        // Create new activity
        await EducationalActivityService.createActivity(formData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Aktivitas berhasil dibuat'),
              backgroundColor: Colors.green.shade500,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onActivityAdded();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan aktivitas: $e'),
            backgroundColor: Colors.red.shade500,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.activityToEdit != null;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Aktivitas' : 'Tambah Aktivitas',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Photo Picker
              _buildPhotoPicker(),

              const SizedBox(height: 20),

              // Child Selection
              _buildChildDropdown(),

              const SizedBox(height: 16),

              // Title Field
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Aktivitas *',
                  hintText: 'Contoh: Menggambar, Menyanyi, dll.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Judul aktivitas harus diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Date Field
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Tanggal Aktivitas *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today_rounded),
                  suffixIcon: IconButton(
                    onPressed: _selectDate,
                    icon: const Icon(Icons.arrow_drop_down_rounded),
                  ),
                ),
                onTap: _selectDate,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal aktivitas harus diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Location Field
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi (Opsional)',
                  hintText: 'Contoh: Ruang Kelas, Taman, dll.',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on_rounded),
                ),
              ),

              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                  hintText: 'Deskripsikan aktivitas yang dilakukan...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading
                          ? null
                          : () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(isEditing ? 'Update' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Foto Aktivitas (Opsional)',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 150,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _selectedImage!,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                : widget.activityToEdit?.photoUrl != null &&
                      widget.activityToEdit!.photoUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      widget.activityToEdit!.photoUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    ),
                  )
                : _buildPlaceholder(),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_rounded, size: 40, color: Colors.grey),
        SizedBox(height: 8),
        Text('Tap untuk menambah foto', style: TextStyle(color: Colors.grey)),
      ],
    );
  }

  // Di add_educational_activity_dialog.dart - UPDATE _buildChildDropdown()
  Widget _buildChildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Anak *',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButton<int>(
            value: _selectedChildId,
            isExpanded: true,
            underline: const SizedBox(),
            hint: const Text('Pilih anak'),
            items: _children.map((child) {
              // ✅ FIX: Access as map, not as object
              return DropdownMenuItem<int>(
                value: child['id'], // ✅ Access as map key
                child: Text(child['name'] ?? 'Unknown'), // ✅ Access as map key
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedChildId = value;
              });
            },
          ),
        ),
        if (_children.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Tidak ada data anak',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
