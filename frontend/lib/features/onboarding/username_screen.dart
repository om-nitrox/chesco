import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../navigation/bottom_nav.dart';
import 'package:frontend/core/session/app_session.dart';


class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final controller = TextEditingController();
  bool loading = false;
  String? error;

  Future<void> submit() async {
    if (controller.text.isEmpty) {
      setState(() => error = "Enter Chess.com username");
      return;
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await ApiClient.dio.post(
        "/users/create",
        data: {"chessComUsername": controller.text},
      );

      final userId = res.data["_id"];

      // TEMP storage (next step: SharedPreferences)
      AppSession.userId = userId;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BottomNav()),
      );
    } catch (e) {
      setState(() => error = "User creation failed");
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Enter your Chess.com username",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: "e.g. erik",
              ),
            ),

            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading ? null : submit,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}
