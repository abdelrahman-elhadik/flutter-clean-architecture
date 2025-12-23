import 'package:flutter/material.dart';
import 'package:shop_app/components/default_button.dart';
import 'package:shop_app/size_config.dart';
import 'package:shop_app/constants.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/providers/theme_provider.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/providers/notification_provider.dart';

class Body extends StatefulWidget {
  const Body({super.key});

  @override
  State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: getProportionateScreenWidth(20), vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Push Notifications",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) => SwitchListTile(
              title: const Text("Allow Notifications"),
              subtitle:
                  const Text("Receive updates about your orders and offers"),
              value: notificationProvider.isNotificationEnabled,
              activeColor: kPrimaryColor,
              onChanged: (value) {
                notificationProvider.setNotificationEnabled(value);
              },
            ),
          ),
          const Divider(),
          const Text(
            "Appearance",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) => SwitchListTile(
              title: const Text("Dark Mode"),
              subtitle: const Text("Enable dark theme for the application"),
              value: themeProvider.isDarkMode,
              activeColor: kPrimaryColor,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text("Change Email"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => showUpdateDialog(
              context,
              title: "Change Email",
              label: "New Email",
              fieldName: "email",
              keyboardType: TextInputType.emailAddress,
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text("Change Password"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => showUpdateDialog(
              context,
              title: "Change Password",
              label: "New Password",
              fieldName: "password",
              isPassword: true,
            ),
          ),
          const Divider(),
          SizedBox(height: SizeConfig.screenHeight * 0.05),
          const Text(
            "Danger Zone",
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
          ),
          SizedBox(height: getProportionateScreenHeight(20)),
          DefaultButton(
            text: "Delete Account",
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Account?"),
                  content: const Text(
                      "Are you sure you want to delete your account? This action cannot be undone."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        // Implement delete account logic here
                        Navigator.pop(context);
                      },
                      child: const Text("Delete", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void showUpdateDialog(
    BuildContext context, {
    required String title,
    required String label,
    required String fieldName,
    bool isPassword = false,
    TextInputType? keyboardType,
  }) {
    String currentPassword = "";
    String newValue = "";
    String confirmValue = "";
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  obscureText: true,
                  onChanged: (value) => currentPassword = value,
                  validator: (value) =>
                      value!.isEmpty ? "Enter current password" : null,
                  decoration: const InputDecoration(
                    labelText: "Current Password",
                    hintText: "Verify it's you",
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  obscureText: isPassword,
                  keyboardType: keyboardType,
                  onChanged: (value) => newValue = value,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter $label";
                    }
                    if (isPassword && value.length < kMinPasswordLength) {
                      return kShortPassError;
                    }
                    if (fieldName == "email" && !emailValidatorRegExp.hasMatch(value)) {
                      return kInvalidEmailError;
                    }
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: label,
                    hintText: "Enter $label",
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                ),
                if (isPassword) ...[
                  const SizedBox(height: 20),
                  TextFormField(
                    obscureText: true,
                    onChanged: (value) => confirmValue = value,
                    validator: (value) =>
                        value != newValue ? "Passwords don't match" : null,
                    decoration: const InputDecoration(
                      labelText: "Confirm New Password",
                      hintText: "Re-enter new password",
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final auth = Provider.of<AuthProvider>(context, listen: false);
                
                // Google Standard: Detect if the value is actually different
                final currentUser = auth.user!;
                if (fieldName == "email" && newValue == currentUser.email) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("This is already your email address.")),
                  );
                  return;
                }
                
                final success = await auth.updateUserProfile({
                  "currentPassword": currentPassword,
                  fieldName: newValue,
                });
                if (success && context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("$title successful")),
                  );
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(auth.error ?? "Update failed")),
                  );
                }
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
