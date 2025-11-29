import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spike_poc/src/features/nutrition_analysis/domain/enums/analysis_mode.dart';
import 'package:spike_poc/src/features/nutrition_analysis/presentation/bloc/upload/nutrition_upload_state.dart';
import 'dart:ui';

import '../../../../core/constants/app_errors.dart';
import '../../../../core/constants/app_texts.dart';
import '../../../../core/utils/image_picker_service.dart';
import '../../../../di/injection.dart';
import '../bloc/upload/nutrition_upload_cubit.dart';

class AnalyzeFoodPage extends StatefulWidget {
  const AnalyzeFoodPage({super.key});

  @override
  State<AnalyzeFoodPage> createState() => _AnalyzeFoodPageState();
}

class _AnalyzeFoodPageState extends State<AnalyzeFoodPage> {
  final _formKey = GlobalKey<FormState>();
  final _countryController = TextEditingController(text: 'us');
  final _languageController = TextEditingController(text: 'en');
  final _bodyUrlController = TextEditingController();
  final ImagePickerService _imagePickerService = sl<ImagePickerService>();
  AnalysisMode _analysisMode = AnalysisMode.precise;
  bool _includeIngredients = true;
  bool _includeDishDescription = true;
  bool _includeNutriScore = true;
  bool _waitOnProcess = true;

  bool showInstructions = false;
  bool _ignoreCache = false;
  File? _selectedImageFile;
  String? _fileName;
  double? _fileSizeMb;
  bool _isPickingImage = false;
  NutritionUploadCubit? _uploadCubit;
  final Set<String> _selectedFields = {
    'energy_kcal',
    'protein_g',
    'fat_total_g',
    'carbohydrate_g',
  };

  static const _availableFields = [
    'energy_kcal',
    'protein_g',
    'fat_total_g',
    'carbohydrate_g',
    'fiber_total_dietary_g',
    'sugars_total_g',
    'sodium_mg',
    'potassium_mg',
    'calcium_mg',
    'iron_mg',
    'vitamin_c_mg',
    'vitamin_a_rae_mcg',
  ];

  @override
  void initState() {
    super.initState();
    // Open SSE stream when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _uploadCubit = context.read<NutritionUploadCubit>();
        _uploadCubit?.openStream();
      }
    });
  }

  @override
  void dispose() {
    _uploadCubit?.closeStream();
    _countryController.dispose();
    _languageController.dispose();
    _bodyUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NutritionUploadCubit, NutritionUploadState>(
      listener: (context, state) {
        if (state.status == UploadStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red.withOpacity(0.8),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state.status == UploadStatus.success && state.record != null) {
          Navigator.of(context).pop(state.record);
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state.status == UploadStatus.uploading ||
            state.status == UploadStatus.pending ||
            state.status == UploadStatus.processing;
        return AbsorbPointer(
          absorbing: isSubmitting,
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                color: Colors.white,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              title: const Text(
                AppTexts.analyzePageTitle,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            body: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(color: Color(0xFF121212)),
                  child: SafeArea(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          _buildImageGuidelinesCard(),
                          const SizedBox(height: 32),
                          _buildImageSection(),
                          const SizedBox(height: 20),
                          _buildGlassCard(child: _buildAnalysisSettings()),
                          const SizedBox(height: 20),
                          _buildGlassCard(
                            child: _buildNutritionFieldsSection(),
                          ),
                          const SizedBox(height: 20),
                          _buildGlassCard(child: _buildLocalizationSection()),
                          const SizedBox(height: 32),
                          _buildSubmitButton(isSubmitting),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                // Progress indicator overlay
                if (isSubmitting) _buildProgressOverlay(state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressOverlay(NutritionUploadState state) {
    String statusText = '';
    IconData statusIcon = Icons.hourglass_empty;

    switch (state.status) {
      case UploadStatus.uploading:
        statusText = 'Uploading image...';
        statusIcon = Icons.cloud_upload;
        break;
      case UploadStatus.uploaded:
        statusText = 'Image uploaded, waiting for analysis...';
        statusIcon = Icons.check_circle;
        break;
      case UploadStatus.pending:
        statusText = state.message ?? 'Analysis pending...';
        statusIcon = Icons.schedule;
        break;
      case UploadStatus.processing:
        statusText = state.message ?? 'Analyzing nutrition data...';
        statusIcon = Icons.analytics;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Material(
        color: Colors.black.withOpacity(0.6),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.4),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Status icon with animation
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          statusIcon,
                          color: Colors.greenAccent,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Status text
                      Text(
                        statusText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: state.progress / 100,
                          minHeight: 10,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.greenAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Percentage
                      Text(
                        '${state.progress}%',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final hasImage = _selectedImageFile != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withOpacity(0.15),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            children: [
              // IMAGE PREVIEW
              if (hasImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 260,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.greenAccent.withOpacity(0.4),
                        width: 2,
                      ),
                    ),
                    child: Image.file(_selectedImageFile!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 16),

                // FILE NAME + SIZE
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.greenAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$_fileName (${_fileSizeMb?.toStringAsFixed(2)} MB)',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ] else ...[
                // EMPTY STATE
                Container(
                  height: 230,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.greenAccent.withOpacity(0.3),
                      width: 1.8,
                    ),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_photo_alternate,
                          size: 70,
                          color: Colors.greenAccent,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No image selected',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // BUTTONS
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isPickingImage ? null : _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent.withOpacity(0.25),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 3,
                        shadowColor: Colors.greenAccent.withOpacity(0.5),
                      ),
                      icon: Icon(
                        _isPickingImage
                            ? Icons.hourglass_empty
                            : Icons.photo_library,
                        color: Colors.greenAccent,
                      ),
                      label: Text(
                        _isPickingImage
                            ? AppTexts.pickingImage
                            : AppTexts.chooseFromGallery,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (hasImage) ...[
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: _clearImage,
                      icon: const Icon(Icons.delete_outline),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.25),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 20),
              const Divider(color: Colors.white24),
              const SizedBox(height: 20),

              // URL INPUT
              TextFormField(
                controller: _bodyUrlController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: AppTexts.imageUrlLabel,
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'Or paste image URL here',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  prefixIcon: const Icon(Icons.link, color: Colors.greenAccent),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.08),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Colors.greenAccent,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.tune, color: Colors.white, size: 24),
            SizedBox(width: 12),
            Text(
              'Analysis Settings',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<AnalysisMode>(
          value: _analysisMode,
          dropdownColor: Colors.purple.shade900,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: AppTexts.analysisModeLabel,
            labelStyle: const TextStyle(color: Colors.white70),
            prefixIcon: const Icon(Icons.speed, color: Colors.white70),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          items:
              AnalysisMode.values
                  .map(
                    (mode) => DropdownMenuItem(
                      value: mode,
                      child: Text(
                        mode == AnalysisMode.precise
                            ? AppTexts.analysisPrecise
                            : AppTexts.analysisFast,
                      ),
                    ),
                  )
                  .toList(),
          onChanged: (mode) {
            if (mode != null) setState(() => _analysisMode = mode);
          },
        ),
        const SizedBox(height: 16),
        _buildGlassSwitch(
          value: _waitOnProcess,
          onChanged: (value) => setState(() => _waitOnProcess = value),
          title: AppTexts.waitForProcessing,
          icon: Icons.hourglass_bottom,
        ),
        _buildGlassSwitch(
          value: _includeIngredients,
          onChanged: (value) => setState(() => _includeIngredients = value),
          title: AppTexts.includeIngredients,
          icon: Icons.restaurant_menu,
        ),
        _buildGlassSwitch(
          value: _includeDishDescription,
          onChanged: (value) => setState(() => _includeDishDescription = value),
          title: AppTexts.includeDishDescription,
          icon: Icons.description,
        ),
        _buildGlassSwitch(
          value: _includeNutriScore,
          onChanged: (value) => setState(() => _includeNutriScore = value),
          title: AppTexts.includeNutriScore,
          icon: Icons.grade,
        ),
        _buildGlassSwitch(
          value: _ignoreCache,
          onChanged: (value) => setState(() => _ignoreCache = value),
          title: AppTexts.ignoreCache,
          icon: Icons.refresh,
        ),
      ],
    );
  }

  Widget _buildGlassSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
    required String title,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: SwitchListTile.adaptive(
          value: value,
          onChanged: onChanged,
          title: Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ),
          activeColor: Colors.greenAccent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
        ),
      ),
    );
  }

  Widget _buildNutritionFieldsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.local_dining, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            const Text(
              'Nutrition Fields',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => setState(() => _selectedFields.clear()),
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            TextButton(
              onPressed:
                  () => setState(() {
                    _selectedFields
                      ..clear()
                      ..addAll(_availableFields);
                  }),
              child: const Text('All', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              _availableFields.map((field) {
                final isSelected = _selectedFields.contains(field);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedFields.remove(field);
                      } else {
                        _selectedFields.add(field);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? Colors.greenAccent.withOpacity(0.3)
                              : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected
                                ? Colors.greenAccent
                                : Colors.white.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected)
                          const Icon(
                            Icons.check_circle,
                            color: Colors.greenAccent,
                            size: 16,
                          ),
                        if (isSelected) const SizedBox(width: 6),
                        Text(
                          field,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight:
                                isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildLocalizationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.language, color: Colors.white, size: 24),
            SizedBox(width: 12),
            Text(
              'Localization',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _countryController,
                maxLength: 2,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Country',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'us',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  prefixIcon: const Icon(Icons.flag, color: Colors.white70),
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length != 2) {
                    return 'Enter 2-letter code';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _languageController,
                maxLength: 2,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Language',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'en',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                  prefixIcon: const Icon(
                    Icons.translate,
                    color: Colors.white70,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length != 2) {
                    return 'Enter 2-letter code';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isSubmitting) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.greenAccent, Colors.tealAccent],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: isSubmitting ? null : () => _handleSubmit(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        icon: Icon(
          isSubmitting ? Icons.hourglass_empty : Icons.cloud_upload,
          color: Colors.black87,
        ),
        label: Text(
          isSubmitting ? AppTexts.uploading : AppTexts.sendForAnalysis,
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildImageGuidelinesCard() {
    return GestureDetector(
      onTap: () => setState(() => showInstructions = !showInstructions),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      AppTexts.guidelinesHeader,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      showInstructions
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.white70,
                    ),
                  ],
                ),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child:
                      showInstructions
                          ? Column(
                            children: [
                              const SizedBox(height: 12),
                              _buildGuideline(
                                Icons.center_focus_strong,
                                AppTexts.guidelinesCenter,
                              ),
                              _buildGuideline(
                                Icons.cleaning_services,
                                AppTexts.guidelinesRemove,
                              ),
                              _buildGuideline(
                                Icons.wb_sunny,
                                AppTexts.guidelinesLighting,
                              ),
                              _buildGuideline(
                                Icons.photo_size_select_large,
                                AppTexts.guidelinesSize,
                              ),
                              _buildGuideline(
                                Icons.rotate_90_degrees_ccw,
                                AppTexts.guidelinesAngle,
                              ),
                            ],
                          )
                          : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuideline(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white60, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    setState(() => _isPickingImage = true);
    try {
      final result = await _imagePickerService.pickImage();
      if (result == null) return;

      if (result.exceedsLimit) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppErrors.imageTooLarge)));
        return;
      }

      setState(() {
        _selectedImageFile = result.file;
        _fileName = result.fileName;
        _fileSizeMb = result.sizeMb;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppErrors.imagePickFailed)));
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _clearImage() {
    setState(() {
      _selectedImageFile = null;
      _fileName = null;
      _fileSizeMb = null;
    });
  }

  void _handleSubmit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedImageFile == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text(AppErrors.imageRequired)));
      return;
    }

    try {
      context.read<NutritionUploadCubit>().uploadImage(_selectedImageFile!);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppErrors.unableToSubmit} $error')),
      );
    }
  }
}
