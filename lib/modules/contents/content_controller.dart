import 'dart:async';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jambomama_nigeria_admin_portal/core/firebase/firebase_reference.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/content_model.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/firebase_error.dart';
import 'package:jambomama_nigeria_admin_portal/shared/utils/toast.dart';
import 'package:jambomama_nigeria_admin_portal/core/theme/colors.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/app_text.dart';
import 'package:jambomama_nigeria_admin_portal/shared/widgets/custom_app_button.dart';
import 'package:material_ui/material_ui.dart';

class ContentController extends GetxController {
  final supportedLanguages = const ['en', 'fr', 'pt', 'sw'];

  final languageNames = const {
    'en': 'English 🇬🇧',
    'fr': 'French 🇫🇷',
    'pt': 'Portuguese 🇵🇹',
    'sw': 'Swahili 🇰🇪',
  };

  // Reactive state
  final contentsList = <ContentModel>[].obs;
  final isLoading = true.obs;
  final loadError = RxnString();
  final isSaving = false.obs;
  final isUploadingImage = false.obs;
  final updatingStatusIds = <String>{}.obs;
  final deletingIds = <String>{}.obs;

  // Image Selection State
  final selectedImageBytes = Rxn<Uint8List>();
  final selectedImageName = RxnString();
  final selectedImageContentType = RxnString();
  final ImagePicker _picker = ImagePicker();

  // Filter state
  final searchQuery = ''.obs;
  final selectedModuleFilter = 'All'.obs;
  final selectedTypeFilter = 'All'.obs;
  final selectedStatusFilter = 'All'.obs;
  final selectedPreviewLanguage = 'en'.obs;

  // Search controller
  late TextEditingController searchController;

  // Form state & controllers
  final editingContent = Rxn<ContentModel>();
  final selectedFormLanguage = 'en'.obs;
  final isActive = true.obs;

  late TextEditingController moduleController;
  late TextEditingController subTypeController;
  late TextEditingController typeController;
  late TextEditingController displayOrderController;
  late TextEditingController imageUrlController;

  final titleControllers = <String, TextEditingController>{};
  final firstParagraphControllers = <String, TextEditingController>{};
  final secParagraphControllers = <String, TextEditingController>{};
  final thirdParagraphControllers = <String, TextEditingController>{};
  final timeTextControllers = <String, TextEditingController>{};

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _contentsSubscription;
  int _contentsLoadGeneration = 0;
  String _filteredContentsSignature = '';
  List<ContentModel> _filteredContentsCache = const [];
  int _cachedActiveCount = 0;
  int _cachedInactiveCount = 0;
  List<String> _cachedAvailableModules = const ['All'];
  List<String> _cachedAvailableTypes = const ['All'];
  String _cachedMetadataSignature = '';

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    moduleController = TextEditingController();
    subTypeController = TextEditingController();
    typeController = TextEditingController();
    displayOrderController = TextEditingController(text: '0');
    imageUrlController = TextEditingController();

    for (var lang in supportedLanguages) {
      titleControllers[lang] = TextEditingController();
      firstParagraphControllers[lang] = TextEditingController();
      secParagraphControllers[lang] = TextEditingController();
      thirdParagraphControllers[lang] = TextEditingController();
      timeTextControllers[lang] = TextEditingController();
    }

    _subscribeToContents();
  }

  @override
  void onClose() {
    _contentsLoadGeneration++;
    _contentsSubscription?.cancel();
    searchController.dispose();
    moduleController.dispose();
    subTypeController.dispose();
    typeController.dispose();
    displayOrderController.dispose();
    imageUrlController.dispose();

    for (var c in titleControllers.values) {
      c.dispose();
    }
    for (var c in firstParagraphControllers.values) {
      c.dispose();
    }
    for (var c in secParagraphControllers.values) {
      c.dispose();
    }
    for (var c in thirdParagraphControllers.values) {
      c.dispose();
    }
    for (var c in timeTextControllers.values) {
      c.dispose();
    }
    super.onClose();
  }

  void _subscribeToContents() {
    final generation = ++_contentsLoadGeneration;
    isLoading.value = true;
    loadError.value = null;
    _contentsSubscription = FirebaseReference.contents.snapshots().listen(
      (snapshot) {
        if (generation != _contentsLoadGeneration || isClosed) return;
        final items = snapshot.docs
            .map((doc) => ContentModel.fromFirestore(doc))
            .toList();

        // Sort by displayOrder ascending, then by createdAt descending
        items.sort((a, b) {
          final orderCompare = a.displayOrder.compareTo(b.displayOrder);
          if (orderCompare != 0) return orderCompare;
          if (a.createdAt != null && b.createdAt != null) {
            return b.createdAt!.compareTo(a.createdAt!);
          }
          return 0;
        });

        contentsList.assignAll(items);
        _cachedMetadataSignature = '';
        isLoading.value = false;
        loadError.value = null;
      },
      onError: (error) {
        if (generation != _contentsLoadGeneration || isClosed) return;
        isLoading.value = false;
        loadError.value = FirebaseError.handle(error);
      },
    );
  }

  void retryLoading() {
    _contentsSubscription?.cancel();
    _subscribeToContents();
  }

  // Filtered List Getter
  List<ContentModel> get filteredContents {
    final query = searchQuery.value.trim().toLowerCase();
    final moduleFilter = selectedModuleFilter.value;
    final typeFilter = selectedTypeFilter.value;
    final statusFilter = selectedStatusFilter.value;
    final sourceSignature = contentsList
        .map((item) => '${item.id}:${identityHashCode(item)}')
        .join('|');
    final signature =
        '$sourceSignature|$query|$moduleFilter|$typeFilter|$statusFilter';

    if (signature == _filteredContentsSignature) {
      return _filteredContentsCache;
    }

    final results = contentsList.where((item) {
      // Module filter
      if (moduleFilter != 'All' && item.module != moduleFilter) {
        return false;
      }

      // Type filter
      if (typeFilter != 'All' && item.type != typeFilter) {
        return false;
      }

      // Status filter
      if (statusFilter == 'Active' && !item.isActive) return false;
      if (statusFilter == 'Inactive' && item.isActive) return false;

      // Text Search query
      if (query.isNotEmpty) {
        final matchesModule = item.module.toLowerCase().contains(query);
        final matchesSubType = item.subType.toLowerCase().contains(query);
        final matchesType = item.type.toLowerCase().contains(query);

        bool matchesTitle =
            item.title.values.any((text) => text.toLowerCase().contains(query));
        bool matchesFirst = item.firstParagraph.values
            .any((text) => text.toLowerCase().contains(query));
        bool matchesSec = item.secParagraph.values
            .any((text) => text.toLowerCase().contains(query));
        bool matchesThird = item.thirdParagraph.values
            .any((text) => text.toLowerCase().contains(query));
        bool matchesTime = item.timeText.values
            .any((text) => text.toLowerCase().contains(query));

        return matchesModule ||
            matchesSubType ||
            matchesType ||
            matchesTitle ||
            matchesFirst ||
            matchesSec ||
            matchesThird ||
            matchesTime;
      }

      return true;
    }).toList();
    _filteredContentsSignature = signature;
    _filteredContentsCache = results;
    return results;
  }

  // Stats getters
  void _ensureCachedMetadata() {
    final signature = contentsList
        .map((item) =>
            '${item.id}|${item.isActive}|${item.module.trim()}|${item.type.trim()}')
        .join('~');
    if (_cachedMetadataSignature == signature) return;
    _cachedMetadataSignature = signature;
    _cachedActiveCount = contentsList.where((item) => item.isActive).length;
    _cachedInactiveCount = contentsList.where((item) => !item.isActive).length;

    final modules = <String>{'All'};
    final types = <String>{'All'};
    for (final item in contentsList) {
      if (item.module.trim().isNotEmpty) modules.add(item.module.trim());
      if (item.type.trim().isNotEmpty) types.add(item.type.trim());
    }
    _cachedAvailableModules = modules.toList();
    _cachedAvailableTypes = types.toList();
  }

  int get totalCount {
    _ensureCachedMetadata();
    return contentsList.length;
  }

  int get activeCount {
    _ensureCachedMetadata();
    return _cachedActiveCount;
  }

  int get inactiveCount {
    _ensureCachedMetadata();
    return _cachedInactiveCount;
  }

  List<String> get availableModules {
    _ensureCachedMetadata();
    return _cachedAvailableModules;
  }

  List<String> get availableTypes {
    _ensureCachedMetadata();
    return _cachedAvailableTypes;
  }

  // Image Selection & Upload methods
  Future<void> pickContentImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        selectedImageBytes.value = bytes;
        selectedImageName.value = pickedFile.name;
        selectedImageContentType.value =
            _imageContentType(pickedFile.mimeType, pickedFile.name);
        AppToast.info(
            'Image selected. Click "Save Content" to upload and save.');
      }
    } catch (e) {
      AppToast.error('Failed to select image from gallery.');
    }
  }

  void removeSelectedImage() {
    selectedImageBytes.value = null;
    selectedImageName.value = null;
    selectedImageContentType.value = null;
    imageUrlController.clear();
  }

  String _imageContentType(String? mimeType, String fileName) {
    if (mimeType != null && mimeType.startsWith('image/')) return mimeType;
    switch (fileName.split('.').last.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      case 'heic':
        return 'image/heic';
      case 'heif':
        return 'image/heif';
      default:
        return 'image/jpeg';
    }
  }

  String _imageExtension(String contentType) {
    switch (contentType.toLowerCase()) {
      case 'image/png':
        return 'png';
      case 'image/webp':
        return 'webp';
      case 'image/gif':
        return 'gif';
      case 'image/heic':
        return 'heic';
      case 'image/heif':
        return 'heif';
      default:
        return 'jpg';
    }
  }

  // Form management
  void resetForm() {
    editingContent.value = null;
    selectedFormLanguage.value = 'en';
    isActive.value = true;

    selectedImageBytes.value = null;
    selectedImageName.value = null;
    selectedImageContentType.value = null;

    moduleController.text = 'mothers';
    subTypeController.text = 'baby_development';
    typeController.text = 'educative';
    displayOrderController.text = (contentsList.length + 1).toString();
    imageUrlController.clear();

    for (var lang in supportedLanguages) {
      titleControllers[lang]?.clear();
      firstParagraphControllers[lang]?.clear();
      secParagraphControllers[lang]?.clear();
      thirdParagraphControllers[lang]?.clear();
      timeTextControllers[lang]?.clear();
    }
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedModuleFilter.value = 'All';
    selectedTypeFilter.value = 'All';
    selectedStatusFilter.value = 'All';
  }

  void populateForm(ContentModel content) {
    editingContent.value = content;
    selectedFormLanguage.value = 'en';
    isActive.value = content.isActive;

    selectedImageBytes.value = null;
    selectedImageName.value = null;
    selectedImageContentType.value = null;

    moduleController.text = content.module;
    subTypeController.text = content.subType;
    typeController.text = content.type;
    displayOrderController.text = content.displayOrder.toString();
    imageUrlController.text = content.imageUrl;

    for (var lang in supportedLanguages) {
      titleControllers[lang]?.text = content.title[lang] ?? '';
      firstParagraphControllers[lang]?.text =
          content.firstParagraph[lang] ?? '';
      secParagraphControllers[lang]?.text = content.secParagraph[lang] ?? '';
      thirdParagraphControllers[lang]?.text =
          content.thirdParagraph[lang] ?? '';
      timeTextControllers[lang]?.text = content.timeText[lang] ?? '';
    }
  }

  bool isLanguageFilled(String lang) {
    final t = titleControllers[lang]?.text.trim() ?? '';
    final f = firstParagraphControllers[lang]?.text.trim() ?? '';
    return t.isNotEmpty || f.isNotEmpty;
  }

  Future<void> submitContent(BuildContext context) async {
    if (isSaving.value) return;
    final module = moduleController.text.trim();
    final subType = subTypeController.text.trim();
    final type = typeController.text.trim();
    final displayOrder = int.tryParse(displayOrderController.text.trim());
    if (displayOrder == null || displayOrder < 0) {
      AppToast.error('Display order must be a non-negative whole number.');
      return;
    }

    if (module.isEmpty) {
      AppToast.error('Please specify a module (e.g. mothers)');
      return;
    }

    if (type.isEmpty) {
      AppToast.error('Please specify a content type (e.g. educative)');
      return;
    }

    // Ensure at least English or one language title is populated
    final hasAnyTitle =
        titleControllers.values.any((c) => c.text.trim().isNotEmpty);
    if (!hasAnyTitle) {
      AppToast.error('Please enter a title for at least one language.');
      return;
    }

    final Map<String, String> titleMap = {};
    final Map<String, String> firstParagraphMap = {};
    final Map<String, String> secParagraphMap = {};
    final Map<String, String> thirdParagraphMap = {};
    final Map<String, String> timeTextMap = {};

    for (var lang in supportedLanguages) {
      final titleVal = titleControllers[lang]?.text.trim() ?? '';
      final firstVal = firstParagraphControllers[lang]?.text.trim() ?? '';
      final secVal = secParagraphControllers[lang]?.text.trim() ?? '';
      final thirdVal = thirdParagraphControllers[lang]?.text.trim() ?? '';
      final timeVal = timeTextControllers[lang]?.text.trim() ?? '';

      if (titleVal.isNotEmpty) titleMap[lang] = titleVal;
      if (firstVal.isNotEmpty) firstParagraphMap[lang] = firstVal;
      if (secVal.isNotEmpty) secParagraphMap[lang] = secVal;
      if (thirdVal.isNotEmpty) thirdParagraphMap[lang] = thirdVal;
      if (timeVal.isNotEmpty) timeTextMap[lang] = timeVal;
    }

    try {
      isSaving.value = true;
      String finalImageUrl = imageUrlController.text.trim();

      // Upload newly picked image to Firebase Storage if present
      if (selectedImageBytes.value != null) {
        isUploadingImage.value = true;
        final contentType = selectedImageContentType.value ?? 'image/jpeg';
        final extension = _imageExtension(contentType);
        final storageRef = FirebaseReference.storage.ref().child(
              'contents/images/${DateTime.now().millisecondsSinceEpoch}_${selectedImageName.value ?? "content"}.$extension',
            );

        final uploadTask = await storageRef.putData(
          selectedImageBytes.value!,
          SettableMetadata(contentType: contentType),
        );
        finalImageUrl = await uploadTask.ref.getDownloadURL();
        isUploadingImage.value = false;
      }

      final data = <String, dynamic>{
        'displayOrder': displayOrder,
        'imageUrl': finalImageUrl,
        'isActive': isActive.value,
        'module': module,
        'subType': subType,
        'type': type,
        'title': titleMap,
        'firstParagraph': firstParagraphMap,
        'secParagraph': secParagraphMap,
        'thirdParagraph': thirdParagraphMap,
        'timeText': timeTextMap,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (editingContent.value == null) {
        data['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseReference.contents.add(data);
        if (!isClosed) AppToast.success('Content added successfully!');
      } else {
        await FirebaseReference.contents
            .doc(editingContent.value!.id)
            .update(data);
        if (!isClosed) AppToast.success('Content updated successfully!');
      }

      if (!isClosed && context.mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!isClosed) FirebaseError.handle(e);
    } finally {
      isSaving.value = false;
      isUploadingImage.value = false;
    }
  }

  Future<void> toggleActiveStatus(ContentModel content) async {
    if (updatingStatusIds.contains(content.id)) return;
    try {
      updatingStatusIds.add(content.id);
      final newStatus = !content.isActive;
      await FirebaseReference.contents.doc(content.id).update({
        'isActive': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      AppToast.info(
        newStatus ? 'Content marked as active' : 'Content marked as inactive',
      );
    } catch (e) {
      FirebaseError.handle(e);
    } finally {
      updatingStatusIds.remove(content.id);
    }
  }

  Future<void> deleteContent(ContentModel content, BuildContext context) async {
    if (deletingIds.contains(content.id)) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                color: Colors.redAccent, size: 28),
            SizedBox(width: 10),
            AppText(
              text: 'Delete Content',
              size: 18,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
        content: AppText(
          text:
              'Are you sure you want to delete "${content.getTitle()}"?\nThis action cannot be undone.',
          size: 14,
          color: AppColors.textSecondary,
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomAppButton(
                onTap: () => Navigator.of(ctx).pop(false),
                color: Colors.grey.shade200,
                textColor: AppColors.textPrimary,
                title: 'Cancel',
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(width: 12),
              CustomAppButton(
                onTap: () => Navigator.of(ctx).pop(true),
                color: Colors.redAccent,
                textColor: Colors.white,
                title: 'Delete',
                borderRadius: BorderRadius.circular(10),
              ),
            ],
          ),
        ],
      ),
    );

    if (confirm == true) {
      deletingIds.add(content.id);
      try {
        await FirebaseReference.contents.doc(content.id).delete();
        AppToast.success('Content deleted successfully.');
      } catch (e) {
        FirebaseError.handle(e);
      } finally {
        deletingIds.remove(content.id);
      }
    }
  }
}
