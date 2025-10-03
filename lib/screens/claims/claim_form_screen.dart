import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'dart:convert';
import '../../core/theme/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_modal.dart';
import '../../models/claim_model.dart';
import '../../services/hive_service.dart';
import '../../services/image_service.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_service.dart';

class ClaimFormScreen extends ConsumerStatefulWidget {
  final String? claimId;

  const ClaimFormScreen({super.key, this.claimId});

  @override
  ConsumerState<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends ConsumerState<ClaimFormScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _policyNumberController = TextEditingController();
  final _descriptionController = TextEditingController();

  IncidentType _selectedIncidentType = IncidentType.accident;
  List<File> _selectedImages = [];
  List<String> _imageUrls = [];
  bool _isSubmitting = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    if (widget.claimId != null) {
      _loadClaimForEditing();
    }
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _policyNumberController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadClaimForEditing() async {
    try {
      final claim = HiveService.getClaim(widget.claimId!);
      if (claim != null) {
        _policyNumberController.text = claim.policyNumber;
        _descriptionController.text = claim.description;
        _selectedIncidentType = claim.incidentType;
        _imageUrls = claim.photoUrls;
        setState(() {});
      }
    } catch (e) {
      print('Error loading claim for editing: $e');
    }
  }

  Future<void> _pickImages() async {
    try {
      final source = await CustomModal.showImagePickerBottomSheet(
        context: context,
        allowCamera: true,
        allowGallery: true,
      );

      if (source != null) {
        List<File> newImages = [];

        if (source == ImageSource.camera) {
          final image = await ImageService.capturePhoto();
          if (image != null) {
            newImages.add(image);
          }
        } else {
          final images =
              await ImageService.pickMultiplePhotosFromGallery(maxImages: 5);
          newImages.addAll(images);
        }

        if (newImages.isNotEmpty) {
          // Compress images
          final compressedImages = await ImageService.compressImages(newImages);

          setState(() {
            _selectedImages.addAll(compressedImages);
            // Limit to 5 images total
            if (_selectedImages.length > 5) {
              _selectedImages = _selectedImages.take(5).toList();
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        await CustomModal.showErrorDialog(
          context: context,
          title: 'Image Selection Failed',
          message: 'Failed to pick photos from gallery: $e',
        );
      }
    }
  }

  Future<void> _removeImage(int index) async {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingImage(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  Future<List<String>> _processImages() async {
    List<String> processedUrls = List.from(_imageUrls);

    for (final file in _selectedImages) {
      try {
        // Convert image to base64 for local storage
        final bytes = await file.readAsBytes();
        final base64String = base64Encode(bytes);
        final dataUrl = 'data:image/jpeg;base64,$base64String';
        processedUrls.add(dataUrl);
      } catch (e) {
        print('Error processing image: $e');
      }
    }

    return processedUrls;
  }

  Future<void> _submitClaim() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      // Get current user ID
      final currentUser = AuthService.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }
      final userId = currentUser.id;

      // Process images
      final processedImageUrls = await _processImages();

      ClaimModel claim;

      if (widget.claimId != null) {
        // Editing existing claim
        final existingClaim = HiveService.getClaim(widget.claimId!);
        if (existingClaim == null) {
          throw Exception('Claim not found');
        }

        claim = existingClaim.copyWith(
          policyNumber: _policyNumberController.text.trim(),
          incidentType: _selectedIncidentType,
          description: _descriptionController.text.trim(),
          photoUrls: processedImageUrls,
          updatedAt: DateTime.now(),
        );
      } else {
        // Creating new claim
        claim = ClaimModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          policyNumber: _policyNumberController.text.trim(),
          incidentType: _selectedIncidentType,
          description: _descriptionController.text.trim(),
          photoUrls: processedImageUrls,
          createdAt: DateTime.now(),
          isOffline: false, // Now saving to Supabase
          status: ClaimStatus.submitted, // Submitted status for Supabase
        );
      }

      // Save to local storage
      await HiveService.saveClaim(claim);

      // Also save to Supabase
      print('🔍 DEBUG: Starting Supabase save process...');
      print('🔍 DEBUG: Current user: ${AuthService.currentUser?.email}');
      print('🔍 DEBUG: Current user ID: ${AuthService.currentUser?.id}');

      try {
        print('🔍 DEBUG: Attempting to save claim to Supabase...');
        print('🔍 DEBUG: Claim data: ${claim.toJson()}');

        if (widget.claimId != null) {
          // Update existing claim in Supabase
          print('🔍 DEBUG: Updating existing claim in Supabase');
          await SupabaseService.updateClaim(claim);
        } else {
          // Create new claim in Supabase
          print('🔍 DEBUG: Creating new claim in Supabase');
          final result = await SupabaseService.createClaim(claim);
          print('🔍 DEBUG: Supabase createClaim returned: $result');
        }
        print('🔍 DEBUG: Claim saved to Supabase successfully');
      } catch (e) {
        print('🔍 DEBUG: Error saving claim to Supabase: $e');
        print('🔍 DEBUG: Error type: ${e.runtimeType}');
        print('🔍 DEBUG: Full error details: $e');
        print('🔍 DEBUG: Stack trace: ${StackTrace.current}');
        // Don't fail the entire submission if Supabase fails
        // The claim is still saved locally
      }

      if (mounted) {
        final action = widget.claimId != null ? 'Updated' : 'Created';
        await CustomModal.showSuccessDialog(
          context: context,
          title: 'Claim $action',
          message: 'Your claim has been ${action.toLowerCase()} successfully!',
          onPressed: () => context.go('/claims'),
        );
      }
    } catch (e) {
      if (mounted) {
        await CustomModal.showErrorDialog(
          context: context,
          title: 'Submission Failed',
          message: e.toString(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.claimId != null ? 'Edit Claim' : 'New Claim'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        actions: [
          if (_isSubmitting)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: NetworkImage(
              'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=2070&q=80',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.98),
              ],
            ),
          ),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPolicyNumberField(),
                  const SizedBox(height: 16),
                  _buildIncidentTypeField(),
                  const SizedBox(height: 16),
                  _buildDescriptionField(),
                  const SizedBox(height: 16),
                  _buildImageSection(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPolicyNumberField() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value * 20,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _policyNumberController,
                decoration: InputDecoration(
                  labelText: 'Policy Number',
                  hintText: 'Enter your insurance policy number',
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.secondaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.credit_card,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your policy number';
                  }
                  return null;
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIncidentTypeField() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value * 30,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Incident Type',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: DropdownButtonFormField<IncidentType>(
                    value: _selectedIncidentType,
                    decoration: InputDecoration(
                      prefixIcon: Container(
                        margin: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor,
                              AppTheme.secondaryColor,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.category,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                    items: IncidentType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(
                          _getIncidentTypeDisplayName(type),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedIncidentType = value);
                      }
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select an incident type';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDescriptionField() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _slideAnimation.value * 40,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe what happened in detail...',
                  prefixIcon: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor,
                          AppTheme.secondaryColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.description,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please provide a description of the incident';
                  }
                  if (value.trim().length < 10) {
                    return 'Description must be at least 10 characters';
                  }
                  return null;
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Photos (Optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '${_imageUrls.length + _selectedImages.length}/5',
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_imageUrls.isEmpty && _selectedImages.isEmpty)
          Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.lightGreyColor,
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              onTap: _pickImages,
              borderRadius: BorderRadius.circular(12),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 32,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap to add photos',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imageUrls.length +
                      _selectedImages.length +
                      ((_imageUrls.length + _selectedImages.length) < 5
                          ? 1
                          : 0),
                  itemBuilder: (context, index) {
                    final totalImages =
                        _imageUrls.length + _selectedImages.length;
                    if (index == totalImages) {
                      return Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppTheme.lightGreyColor,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: _pickImages,
                          borderRadius: BorderRadius.circular(12),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add,
                                size: 24,
                                color: AppTheme.textSecondary,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Add More',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Determine if this is an existing image or a new one
                    final bool isExistingImage = index < _imageUrls.length;
                    final imageIndex =
                        isExistingImage ? index : index - _imageUrls.length;

                    return Container(
                      width: 120,
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: isExistingImage
                                ? Image.network(
                                    _imageUrls[imageIndex],
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 120,
                                        height: 120,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.broken_image,
                                          size: 40,
                                          color: Colors.grey,
                                        ),
                                      );
                                    },
                                  )
                                : Image.file(
                                    _selectedImages[imageIndex],
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => isExistingImage
                                  ? _removeExistingImage(imageIndex)
                                  : _removeImage(imageIndex),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppTheme.errorColor,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap photos to remove them',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return CustomButton(
      text: 'Submit Claim',
      onPressed: _isSubmitting ? null : _submitClaim,
      isLoading: _isSubmitting,
      icon: Icons.send,
    );
  }

  String _getIncidentTypeDisplayName(IncidentType type) {
    switch (type) {
      case IncidentType.accident:
        return 'Accident';
      case IncidentType.theft:
        return 'Theft';
      case IncidentType.fire:
        return 'Fire';
      case IncidentType.naturalDisaster:
        return 'Natural Disaster';
      case IncidentType.vandalism:
        return 'Vandalism';
      case IncidentType.waterDamage:
        return 'Water Damage';
      case IncidentType.other:
        return 'Other';
    }
  }
}
