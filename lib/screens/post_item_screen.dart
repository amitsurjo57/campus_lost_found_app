import 'dart:io';

import 'package:campus_lost_found/services/api_service.dart';
import 'package:cloudinary_api/uploader/cloudinary_uploader.dart';
import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:cloudinary_api/src/request/model/uploader_params.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

import '../models/post_model.dart';
import '../models/user_model.dart';
import '../utils/app_theme.dart';

class PostItemScreen extends StatefulWidget {
  final UserModel? currentUser;

  const PostItemScreen({super.key, this.currentUser});

  static const List<String> categories = [
    'Electronics',
    'Books & Stationery',
    'Clothing & Apparel',
    'Accessories',
    'ID & Cards',
    'Keys',
    'Other',
  ];

  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  bool _inProgress = false;
  final _formKey = GlobalKey<FormState>();
  XFile? imageFile;

  String _postType = 'Lost';
  late String _category;

  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController(
    text: DateTime.now().toString().split(' ').first,
  );

  @override
  void initState() {
    super.initState();
    _category = PostItemScreen.categories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (imageFile == null) return;

    _inProgress = true;
    setState(() {});

    Cloudinary cloudinary = Cloudinary.fromCloudName(cloudName: "xvxliwso");

    final response = await cloudinary.uploader().upload(
      File(imageFile!.path),
      params: UploadParams(uploadPreset: "preset", type: "raw", unsigned: true),
    );

    final assetUrl = response?.data?.secureUrl;

    Logger().i(assetUrl);

    if (assetUrl == null) return;

    final newItem = PostModel(
      itemTitle: _titleController.text.trim(),
      itemCategory: _category,
      itemDescription: _descriptionController.text.trim(),
      itemPhoto: assetUrl,
      campusBuilding: _locationController.text.trim(),
      date: _dateController.text.trim(),
      uid: '3a49cc20-df6d-11f1-b341-a2aaf09e3ccd',
      postType: _postType,
    );

    await ApiService.createPost(postModel: newItem);

    _inProgress = false;
    setState(() {});

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Post')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Post Type Selection (Lost vs Found)
                  const Text(
                    'Post Type',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Lost',
                        label: Text('LOST ITEM'),
                        icon: Icon(Icons.search),
                      ),
                      ButtonSegment(
                        value: 'Found',
                        label: Text('FOUND ITEM'),
                        icon: Icon(Icons.check_circle_outline),
                      ),
                    ],
                    selected: {_postType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        _postType = newSelection.first;
                      });
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return _postType == 'Lost'
                              ? AppTheme.lostColor
                              : AppTheme.foundColor;
                        }
                        return null;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return AppTheme.textPrimary;
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Item Title
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Item Title *',
                      hintText: 'e.g. Black Leather Wallet, iPhone 14 Pro',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter a title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Category Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Item Category *',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: PostItemScreen.categories.map((cat) {
                      return DropdownMenuItem(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Item Type Dropdow

                  // Location
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Campus Location / Building *',
                      hintText: 'e.g. Science Building 2nd Floor, Main Gym',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please specify the location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date
                  TextFormField(
                    controller: _dateController,
                    decoration: const InputDecoration(
                      labelText: 'Date (YYYY-MM-DD) *',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter the date';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Photo URL (Optional)
                  imageFile == null
                      ? InkWell(
                          onTap: () async {
                            ImagePicker picker = ImagePicker();
                            imageFile = await picker.pickImage(
                              source: ImageSource.gallery,
                            );

                            if (imageFile == null) return;

                            setState(() {});
                          },
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                width: 2,
                                color: Colors.deepPurpleAccent,
                              ),
                            ),
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.all(4),
                            child: Row(
                              spacing: 8,
                              children: [
                                Icon(Icons.image),
                                Text("Upload image"),
                              ],
                            ),
                          ),
                        )
                      : Image.file(File(imageFile!.path)),
                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Detailed Description',
                      hintText: 'Provide any specific markings, color, brand, or details...',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Submit Button
                  Visibility(
                    visible: !_inProgress,
                    replacement: Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    ),
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: _postType == 'Lost'
                            ? AppTheme.lostColor
                            : AppTheme.foundColor,
                      ),
                      child: Text(
                        'POST ${_postType.toUpperCase()} ITEM',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
