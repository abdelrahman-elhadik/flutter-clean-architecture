import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/constants.dart';

class ProfilePic extends StatelessWidget {
  const ProfilePic({
    super.key,
  });

  Future<void> _pickAndUploadImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 70,
      );

      if (image != null) {
        final success = await authProvider.uploadProfilePicture(image.path);
        if (success && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile picture updated successfully!")),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(authProvider.error ?? "Failed to upload image")),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error picking image: $e")),
        );
      }
    }
  }

  void _showPickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        final isDarkMode = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 50,
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.white24 : Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Profile Photo",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : kTextColor,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Choose how you want to update your picture",
                textAlign: TextAlign.center,
                style: TextStyle(color: kSecondaryColor),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOption(
                    context,
                    icon: Icons.camera_alt_rounded,
                    label: "Camera",
                    onTap: () {
                      _pickAndUploadImage(context, ImageSource.camera);
                      Navigator.of(context).pop();
                    },
                  ),
                  _buildOption(
                    context,
                    icon: Icons.photo_library_rounded,
                    label: "Gallery",
                    onTap: () {
                      _pickAndUploadImage(context, ImageSource.gallery);
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption(BuildContext context,
      {required IconData icon, required String label, required VoidCallback onTap}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kPrimaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: kPrimaryColor, size: 30),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white70 : kTextColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        final user = auth.user;
        final imageUrl = user?.profilePicture;

        ImageProvider imageProvider;
        if (imageUrl != null && imageUrl.isNotEmpty) {
          if (imageUrl.startsWith('http')) {
            imageProvider = NetworkImage(imageUrl);
          } else {
            imageProvider = NetworkImage("$kBaseUrl$imageUrl");
          }
        } else {
          imageProvider = const AssetImage("assets/images/Profile Image.png");
        }

        return SizedBox(
          height: 115,
          width: 115,
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              CircleAvatar(
                backgroundImage: imageProvider,
              ),
              if (auth.isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                ),
              Positioned(
                right: -16,
                bottom: 0,
                child: SizedBox(
                  height: 46,
                  width: 46,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                        side: BorderSide(
                          color: Theme.of(context).scaffoldBackgroundColor,
                        ),
                      ),
                      backgroundColor: Theme.of(context).brightness == Brightness.light
                          ? const Color(0xFFF5F6F9)
                          : const Color(0xFF1E1E1E),
                    ),
                    onPressed: () => _showPickerOptions(context),
                    child: SvgPicture.asset(
                      "assets/icons/Camera Icon.svg",
                      colorFilter: ColorFilter.mode(
                        Theme.of(context).brightness == Brightness.light
                            ? kSecondaryColor
                            : Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}
