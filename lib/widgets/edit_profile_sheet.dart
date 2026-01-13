import 'package:flutter/material.dart';

class EditProfileSheet extends StatefulWidget {
  final String currentUsername;
  final List<String> currentInterests;
  final String? currentLocation;
  final String? currentBio;

  const EditProfileSheet({
    super.key,
    required this.currentUsername,
    required this.currentInterests,
    this.currentLocation,
    this.currentBio,
  });

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late TextEditingController _usernameController;
  late TextEditingController _interestController;
  late TextEditingController _locationController;
  late TextEditingController _bioController;
  late List<String> _interests;

  // Colors from your palette
  final Color _deepTeal = const Color(0xFF004E64);
  final Color _coralPink = const Color(0xFFFF6B6B);
  final Color _offWhite = const Color(0xFFFAF9F6);

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUsername);
    _interestController = TextEditingController();
    _locationController = TextEditingController(text: widget.currentLocation);
    _bioController = TextEditingController(text: widget.currentBio);
    _interests = List.from(widget.currentInterests);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _interestController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _addInterest() {
    if (_interestController.text.isNotEmpty) {
      setState(() {
        _interests.add(_interestController.text.trim());
        _interestController.clear();
      });
    }
  }

  void _removeInterest(String interest) {
    setState(() {
      _interests.remove(interest);
    });
  }

  @override
  Widget build(BuildContext context) {
    // This container gives the glass/modal look
    return Container(
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: _offWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header with "Drag Handle"
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Edit Profile",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _deepTeal,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 30),

            // 2. Profile Photo Upload UI
            Center(
              child: Stack(
                children: [
                  // The Avatar
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(
                        color: _deepTeal.withValues(alpha: 0.2),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _deepTeal.withValues(alpha: 0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      backgroundColor: const Color(0xFFFF9B9B),
                      child: Text(
                        widget.currentUsername.isNotEmpty
                            ? widget.currentUsername[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // The Edit Icon Badge
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () {
                        // TODO: Trigger Image Picker here
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _coralPink,
                          shape: BoxShape.circle,
                          border: Border.all(color: _offWhite, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: _coralPink.withValues(alpha: 0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 3. Username Field
            _buildLabel("Username"),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: _inputDecoration(
                "Enter your username",
                Icons.person_outline,
              ),
            ),
            const SizedBox(height: 16),

            // 3b. Location Field
            _buildLabel("Location"),
            const SizedBox(height: 8),
            TextField(
              controller: _locationController,
              decoration: _inputDecoration(
                "Enter location",
                Icons.location_on_outlined,
              ),
            ),
            const SizedBox(height: 16),

            // 3c. Bio Field
            _buildLabel("Bio"),
            const SizedBox(height: 8),
            TextField(
              controller: _bioController,
              maxLines: 4,
              minLines: 2,
              decoration: _inputDecoration(
                "Tell us about yourself...",
                Icons.edit_note,
              ),
            ),
            const SizedBox(height: 25),

            // 4. Interests Section
            _buildLabel("Interests"),
            const SizedBox(height: 8),
            // The Chip Display Area
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _interests.map((interest) {
                return Chip(
                  label: Text(interest),
                  labelStyle: TextStyle(color: _deepTeal),
                  backgroundColor: _deepTeal.withValues(alpha: 0.1),
                  deleteIcon: Icon(Icons.close, size: 16, color: _deepTeal),
                  onDeleted: () => _removeInterest(interest),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: _deepTeal.withValues(alpha: 0.2)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            // The "Add Interest" Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _interestController,
                    decoration: _inputDecoration(
                      "Add an interest",
                      Icons.star_outline,
                    ),
                    onSubmitted: (_) => _addInterest(),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _addInterest,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _deepTeal,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // 5. Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  // Return the new data to the previous screen
                  Navigator.pop(context, {
                    'username': _usernameController.text,
                    'interests': _interests,
                    'location': _locationController.text,
                    'bio': _bioController.text,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _coralPink,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  shadowColor: _coralPink.withValues(alpha: 0.5),
                ),
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper for Input Styling to match your "Glass/Clean" theme
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.black54),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.black54),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _deepTeal, width: 2),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black,
        letterSpacing: 0.5,
      ),
    );
  }
}
