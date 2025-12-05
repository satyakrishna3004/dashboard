// lib/screens/registration_screen.dart
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/location_viewmodel.dart';
import 'main_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> controllers = {
    'name': TextEditingController(),
    'email': TextEditingController(),
    'phone': TextEditingController(),
    'password': TextEditingController(),
    'confirm': TextEditingController(),
  };
  late AnimationController _locationController;

  @override
  void initState() {
    super.initState();
    _locationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _locationController.dispose();
    for (var c in controllers.values) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationVM = Provider.of<LocationViewModel>(context, listen: false);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Lottie.asset(
              'assets/lottie/register_animation.json',
              height: 280,
              repeat: true,
            ),
            Text(
              "Create Account",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 30),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _field("Full Name", Icons.person, controllers['name']!),
                  const SizedBox(height: 16),
                  _field("Email", Icons.email, controllers['email']!),
                  const SizedBox(height: 16),
                  _field("Phone", Icons.phone, controllers['phone']!),
                  const SizedBox(height: 16),
                  _field(
                    "Password",
                    Icons.lock,
                    controllers['password']!,
                    isPassword: true,
                  ),
                  const SizedBox(height: 16),
                  _field(
                    "Confirm Password",
                    Icons.lock_outline,
                    controllers['confirm']!,
                    isPassword: true,
                  ),
                  const SizedBox(height: 30),
                  GestureDetector(
                    onTap: () async {
                      await locationVM.getCurrentLocation();
                      _locationController.forward(from: 0);
                    },
                    child: Lottie.asset(
                      'assets/lottie/location.json',
                      controller: _locationController,
                      height: 100,
                      onLoaded: (comp) {
                        _locationController.duration = comp.duration;
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        if (controllers['password']!.text !=
                            controllers['confirm']!.text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Passwords do not match"),
                            ),
                          );
                          return;
                        }
                        Provider.of<AuthViewModel>(
                          context,
                          listen: false,
                        ).register(
                          controllers['name']!.text,
                          controllers['email']!.text,
                          controllers['phone']!.text,
                          controllers['password']!.text,
                        );
                        Navigator.pushReplacement(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => const MainScreen(),
                            transitionsBuilder: (_, a, __, c) =>
                                FadeTransition(opacity: a, child: c),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text(
                      "Register Now",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.grey[100],
      ),
      validator: (v) => v!.isEmpty ? 'Required' : null,
    );
  }
}
