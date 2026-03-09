import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:provider/provider.dart';

import 'package:food_donate/foodDonationScreen/food_donation_service.dart';
import 'package:food_donate/providers/user_provider.dart';
import 'food_model.dart';

// Helper class to manage state for each individual food item added dynamically
class FoodItemFormData {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  double freshnessScore = 9.0;
  List<File> pickedImages = [];
  DateTime preparationTime = DateTime.now();
  DateTime expiryExpectedTime = DateTime.now().add(const Duration(hours: 6));
}

class DonateFoodScreen extends StatefulWidget {
  static const routeName = "/DonateFood";
  const DonateFoodScreen({super.key});

  @override
  State<DonateFoodScreen> createState() => _DonateFoodScreenState();
}

class _DonateFoodScreenState extends State<DonateFoodScreen> {
  final FoodDonationService _foodService = FoodDonationService();
  final ImagePicker _picker = ImagePicker();

  // Contact Details Controllers
  final TextEditingController _managerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _altPhoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // List to hold multiple food items state
  final List<FoodItemFormData> _foodItemsList = [FoodItemFormData()];

  bool _isFetchingLocation = false;
  bool _isUploading = false;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    // Fetch user details from Provider at the start and pre-fill fields
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Provider.of<UserProvider>(context, listen: false).user;
      if (user.id.isNotEmpty) {
        setState(() {
          _managerNameController.text = user.name;
          _phoneController.text = user.contact;
        });
      }
    });
  }

  @override
  void dispose() {
    _managerNameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _addressController.dispose();
    for (var item in _foodItemsList) {
      item.nameController.dispose();
      item.quantityController.dispose();
    }
    super.dispose();
  }

  void _addNewFoodItem() {
    setState(() {
      _foodItemsList.add(FoodItemFormData());
    });
  }

  void _removeFoodItem(int index) {
    if (_foodItemsList.length > 1) {
      setState(() {
        _foodItemsList.removeAt(index);
      });
    }
  }

  Future<void> _pickImage(int itemIndex) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image != null) {
      setState(() {
        _foodItemsList[itemIndex].pickedImages.add(File(image.path));
      });
    }
  }

  Future<void> _selectDateTime(BuildContext context, int index, bool isPrepTime) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          final selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
          if (isPrepTime) {
            _foodItemsList[index].preparationTime = selectedDateTime;
          } else {
            _foodItemsList[index].expiryExpectedTime = selectedDateTime;
          }
        });
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      _lat = position.latitude;
      _lng = position.longitude;
      List<Placemark> placemarks = await placemarkFromCoordinates(_lat!, _lng!);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        _addressController.text = "${place.street}, ${place.locality}, ${place.postalCode}";
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _handleDonation() async {
    if (_lat == null || _managerNameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill contact details and fetch location"), behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      List<FoodItem> finalFoodItems = [];
      double totalQty = 0;

      for (var itemData in _foodItemsList) {
        if (itemData.nameController.text.isEmpty || itemData.pickedImages.isEmpty) {
          throw "Each item must have a name and at least one image";
        }

        List<String> imageUrls = [];

        for (var imageFile in itemData.pickedImages) {
          String fileName = path.basename(imageFile.path);
          Reference storageRef = FirebaseStorage.instance
              .ref()
              .child('donations/${DateTime.now().millisecondsSinceEpoch}_$fileName');

          UploadTask uploadTask = storageRef.putFile(imageFile);
          TaskSnapshot snapshot = await uploadTask;
          String downloadUrl = await snapshot.ref.getDownloadURL();
          imageUrls.add(downloadUrl);
        }

        double qty = double.tryParse(itemData.quantityController.text) ?? 0.0;
        totalQty += qty;

        finalFoodItems.add(FoodItem(
          name: itemData.nameController.text,
          quantityKg: qty,
          freshnessScore: itemData.freshnessScore.toInt(),
          preparationTime: itemData.preparationTime,
          expiryExpectedTime: itemData.expiryExpectedTime,
          images: imageUrls,
        ));
      }

      final userProviderInstance = Provider.of<UserProvider>(context, listen: false);
      String id = userProviderInstance.user.id;

      if (id.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("User ID is missing. Please log out and log in again."), behavior: SnackBarBehavior.floating)
          );
        }
        setState(() => _isUploading = false);
        return;
      }

      FoodDonation donation = FoodDonation(
        userId: id,
        eventManagerName: _managerNameController.text,
        address: _addressController.text,
        latitude: _lat!,
        longitude: _lng!,
        foodItems: finalFoodItems,
        totalQuantityKg: totalQty,
        phoneNumber: _phoneController.text,
        alternativePhoneNumber: _altPhoneController.text,
      );

      if (mounted) {
        _foodService.donateFood(context: context, donation: donation);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF6366F1);
    const Color accentColor = Color(0xFF4F46E5);
    const Color backgroundColor = Color(0xFFF9FAFB);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Food Donation", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionHeader(icon: Icons.contact_phone_rounded, title: "Contact Information", subtitle: "Provide pickup coordinator details"),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      children: [
                        _CustomTextField(label: "Event Manager Name", hint: "e.g. Rajesh Events", controller: _managerNameController, icon: Icons.person_outline),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: _CustomTextField(label: "Phone Number", hint: "Primary phone", controller: _phoneController, icon: Icons.phone_outlined, keyboardType: TextInputType.phone)),
                            const SizedBox(width: 12),
                            Expanded(child: _CustomTextField(label: "Alt Phone", hint: "Alternative", controller: _altPhoneController, icon: Icons.phone_android_outlined, keyboardType: TextInputType.phone)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _CustomTextField(label: "Pickup Address", hint: "Full location details", controller: _addressController, icon: Icons.map_outlined, maxLines: 2),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _isFetchingLocation ? null : _getCurrentLocation,
                            icon: _isFetchingLocation ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location, size: 18),
                            label: Text(_isFetchingLocation ? "Fetching..." : "Use Current Location"),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionHeader(icon: Icons.fastfood_rounded, title: "Food Details", subtitle: "What are you donating today?"),
                  const SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _foodItemsList.length,
                    itemBuilder: (context, index) => _buildFoodItemCard(index, primaryColor),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _addNewFoodItem,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("Add Another Item", style: TextStyle(fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          _buildBottomAction(accentColor),
        ],
      ),
    );
  }

  Widget _buildFoodItemCard(int index, Color primaryColor) {
    var item = _foodItemsList[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(color: Color(0xFFF9FAFB), borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("ITEM #${index + 1}", style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Colors.blueGrey)),
                if (_foodItemsList.length > 1) IconButton(onPressed: () => _removeFoodItem(index), icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 20)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CustomTextField(label: "Food Name", hint: "e.g. Vegetable Biryani", controller: item.nameController),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _CustomTextField(label: "Quantity (kg)", hint: "0.0", controller: item.quantityController, keyboardType: TextInputType.number)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Freshness: ${item.freshnessScore.toInt()}/10", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          Slider(value: item.freshnessScore, min: 0, max: 10, activeColor: primaryColor, onChanged: (v) => setState(() => item.freshnessScore = v)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTimePicker("Preparation Time", item.preparationTime, () => _selectDateTime(context, index, true))),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTimePicker("Expiry Time", item.expiryExpectedTime, () => _selectDateTime(context, index, false))),
                  ],
                ),
                const SizedBox(height: 16),
                const Text("Food Images", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: item.pickedImages.length + 1,
                    itemBuilder: (context, imgIndex) {
                      if (imgIndex == 0) {
                        return GestureDetector(
                          onTap: () => _pickImage(index),
                          child: Container(
                            width: 90, margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                            child: const Icon(Icons.add_a_photo_outlined, color: Colors.grey),
                          ),
                        );
                      }
                      return Stack(
                        children: [
                          Container(
                            width: 90, margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), image: DecorationImage(image: FileImage(item.pickedImages[imgIndex - 1]), fit: BoxFit.cover)),
                          ),
                          Positioned(top: 4, right: 16, child: GestureDetector(onTap: () => setState(() => item.pickedImages.removeAt(imgIndex - 1)), child: const CircleAvatar(radius: 10, backgroundColor: Colors.black54, child: Icon(Icons.close, size: 12, color: Colors.white)))),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePicker(String label, DateTime value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.indigo),
                const SizedBox(width: 8),
                Text(DateFormat('MMM d, hh:mm a').format(value), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(Color accentColor) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
      child: ElevatedButton(
        onPressed: _isUploading ? null : _handleDonation,
        style: ElevatedButton.styleFrom(backgroundColor: accentColor, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: _isUploading ? const CircularProgressIndicator(color: Colors.white) : const Text("Confirm & Submit Donation", style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _SectionHeader({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0xFF6366F1).withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: const Color(0xFF6366F1), size: 22)),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ],
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData? icon;
  final TextInputType keyboardType;
  final int maxLines;

  const _CustomTextField({required this.label, required this.hint, required this.controller, this.icon, this.keyboardType = TextInputType.text, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, size: 20) : null,
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
          ),
        ),
      ],
    );
  }
}
