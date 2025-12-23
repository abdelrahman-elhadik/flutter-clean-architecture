import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/components/default_button.dart';
import 'package:shop_app/providers/auth_provider.dart';

import '../../../../constants.dart';
import '../../../../size_config.dart';

class MyAccountForm extends StatefulWidget {
  const MyAccountForm({super.key});

  @override
  State<MyAccountForm> createState() => _MyAccountFormState();
}

class _MyAccountFormState extends State<MyAccountForm> {
  final _formKey = GlobalKey<FormState>();
  
  // Individual editing states
  bool isEditingFirstName = false;
  bool isEditingLastName = false;
  bool isEditingPhone = false;
  bool isEditingAddress = false;

  // Temporary values for editing
  String? firstName;
  String? lastName;
  String? phoneNumber;
  String? address;

  @override
  void initState() {
    super.initState();
    _resetValues();
  }

  void _resetValues() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user != null) {
      firstName = user.firstName;
      lastName = user.lastName;
      phoneNumber = user.phone;
      address = user.address;
    }
  }

  Future<void> _updateField(String fieldName, dynamic value) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    
    // Check if value is actually different
    final user = auth.user;
    if (user != null) {
      final currentValue = fieldName == "firstName" ? user.firstName :
                          fieldName == "lastName" ? user.lastName :
                          fieldName == "phone" ? user.phone :
                          fieldName == "address" ? user.address : null;
      
      if (value == currentValue) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No change detected")),
        );
        _toggleEdit(fieldName, false);
        return;
      }
    }

    // Unify Validation
    if (fieldName == "phone" && !phoneValidatorRegExp.hasMatch(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(kInvalidPhoneNumberError)),
      );
      return;
    }

    final success = await auth.updateUserProfile({fieldName: value});
    if (success && mounted) {
      if (auth.needsOtpForPhone && fieldName == "phone") {
        _showPhoneOtpDialog(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${fieldName.replaceAll(RegExp(r'(?=[A-Z])'), ' ')} updated")),
        );
        _toggleEdit(fieldName, false);
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? "Update failed")),
      );
    }
  }

  void _toggleEdit(String field, bool value) {
    setState(() {
      if (field == "firstName") isEditingFirstName = value;
      if (field == "lastName") isEditingLastName = value;
      if (field == "phone") isEditingPhone = value;
      if (field == "address") isEditingAddress = value;
      if (!value) _resetValues(); // Reset values if canceling
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          buildFieldRow(
            label: "First Name",
            value: firstName,
            isEditing: isEditingFirstName,
            onEdit: () => _toggleEdit("firstName", true),
            onCancel: () => _toggleEdit("firstName", false),
            onSave: (val) => _updateField("firstName", firstName),
            onChanged: (val) => setState(() => firstName = val),
            iconPath: "assets/icons/User.svg",
          ),
          const SizedBox(height: 20),
          buildFieldRow(
            label: "Last Name",
            value: lastName,
            isEditing: isEditingLastName,
            onEdit: () => _toggleEdit("lastName", true),
            onCancel: () => _toggleEdit("lastName", false),
            onSave: (val) => _updateField("lastName", lastName),
            onChanged: (val) => setState(() => lastName = val),
            iconPath: "assets/icons/User.svg",
          ),
          const SizedBox(height: 20),
          buildFieldRow(
            label: "Phone Number",
            value: phoneNumber,
            isEditing: isEditingPhone,
            onEdit: () => _toggleEdit("phone", true),
            onCancel: () => _toggleEdit("phone", false),
            onSave: (val) => _updateField("phone", phoneNumber),
            onChanged: (val) => setState(() => phoneNumber = val),
            iconPath: "assets/icons/Phone.svg",
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 20),
          buildFieldRow(
            label: "Address",
            value: address,
            isEditing: isEditingAddress,
            onEdit: () => _toggleEdit("address", true),
            onCancel: () => _toggleEdit("address", false),
            onSave: (val) => _updateField("address", address),
            onChanged: (val) => setState(() => address = val),
            iconPath: "assets/icons/Location point.svg",
          ),
        ],
      ),
    );
  }

  Widget buildFieldRow({
    required String label,
    required String? value,
    required bool isEditing,
    required VoidCallback onEdit,
    required VoidCallback onCancel,
    required Function(String) onSave,
    required Function(String) onChanged,
    required String iconPath,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: isEditing ? kPrimaryColor.withOpacity(0.08) : Colors.grey.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isEditing ? kPrimaryColor : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextFormField(
              enabled: isEditing,
              initialValue: value,
              keyboardType: keyboardType,
              onChanged: onChanged,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(
                  color: isEditing ? kPrimaryColor : kSecondaryColor,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (!isEditing)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: onEdit,
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(Icons.edit_outlined, color: kPrimaryColor, size: 22),
                ),
              ),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onCancel,
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.redAccent,
                    child: Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => onSave(value ?? ""),
                  child: const CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  void _showPhoneOtpDialog(BuildContext context) {
    String otpCode = "";
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Verify Phone Change"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("An OTP has been sent to your server CLI to verify your new phone number."),
            const SizedBox(height: 20),
            TextField(
              keyboardType: TextInputType.number,
              maxLength: 4,
              onChanged: (value) => otpCode = value,
              decoration: const InputDecoration(
                labelText: "OTP Code",
                hintText: "Enter 4-digit code",
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _toggleEdit("phone", false);
            },
            child: const Text("Cancel"),
          ),
          Consumer<AuthProvider>(
            builder: (context, auth, _) => auth.isLoading 
              ? const CircularProgressIndicator()
              : TextButton(
                  onPressed: () async {
                    if (otpCode.length == 4) {
                      final success = await auth.finalizePhoneUpdate(otpCode);
                      if (success && context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Phone number updated successfully")),
                        );
                        _toggleEdit("phone", false);
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(auth.error ?? "Verification failed")),
                        );
                      }
                    }
                  },
                  child: const Text("Verify"),
                ),
          ),
        ],
      ),
    );
  }
}
