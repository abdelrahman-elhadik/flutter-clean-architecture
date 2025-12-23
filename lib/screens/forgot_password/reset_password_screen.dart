import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/components/default_button.dart';
import 'package:shop_app/components/form_error.dart';
import 'package:shop_app/providers/auth_provider.dart';
import 'package:shop_app/screens/sign_in/sign_in_screen.dart';
import 'package:shop_app/size_config.dart';
import '../../../constants.dart';

class ResetPasswordScreen extends StatefulWidget {
  static String routeName = "/reset_password";
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  String? otp, password, confirmPassword;
  final List<String> errors = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password"),
      ),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: getProportionateScreenWidth(20)),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: SizeConfig.screenHeight * 0.04),
                  Text(
                    "Reset Password",
                    style: TextStyle(
                      fontSize: getProportionateScreenWidth(28),
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Enter the OTP sent to your email and \nyour new password",
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: SizeConfig.screenHeight * 0.06),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          keyboardType: TextInputType.number,
                          onSaved: (newValue) => otp = newValue,
                          validator: (value) => (value == null || value.isEmpty) ? "Enter OTP" : null,
                          decoration: const InputDecoration(
                            labelText: "OTP Code",
                            hintText: "Enter 4-digit code",
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        SizedBox(height: getProportionateScreenHeight(30)),
                        TextFormField(
                          obscureText: true,
                          onSaved: (newValue) => password = newValue,
                          onChanged: (value) => password = value,
                          validator: (value) => (value == null || value.isEmpty) ? kPassNullError : null,
                          decoration: const InputDecoration(
                            labelText: "New Password",
                            hintText: "Enter new password",
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        SizedBox(height: getProportionateScreenHeight(30)),
                        TextFormField(
                          obscureText: true,
                          onSaved: (newValue) => confirmPassword = newValue,
                          validator: (value) => value != password ? kMatchPassError : null,
                          decoration: const InputDecoration(
                            labelText: "Confirm Password",
                            hintText: "Re-enter password",
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                          ),
                        ),
                        SizedBox(height: getProportionateScreenHeight(30)),
                        FormError(errors: errors),
                        SizedBox(height: getProportionateScreenHeight(40)),
                        Consumer<AuthProvider>(
                          builder: (context, auth, _) => auth.isLoading
                              ? const CircularProgressIndicator()
                              : DefaultButton(
                                  text: "Reset Password",
                                  onPressed: () async {
                                    if (_formKey.currentState!.validate()) {
                                      _formKey.currentState!.save();
                                      final success = await auth.resetPassword(
                                        email: widget.email,
                                        otp: otp!,
                                        newPassword: password!,
                                      );
                                      if (success && mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text("Password reset successful")),
                                        );
                                        Navigator.pushNamedAndRemoveUntil(
                                          context,
                                          SignInScreen.routeName,
                                          (route) => false,
                                        );
                                      } else if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(auth.error ?? "Reset failed")),
                                        );
                                      }
                                    }
                                  },
                                ),
                        ),
                      ],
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
