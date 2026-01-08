import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeEnvironment extends StatelessWidget {
  const HomeEnvironment({super.key});

  Future<void> _authenticate(BuildContext context) async {
    final auth = LocalAuthentication();
    final isSupported = await auth.isDeviceSupported();

    if (!isSupported) {
      _showSnack(context, 'Biometric authentication not supported.', Colors.red);
      return;
    }

    try {
      final authenticated = await auth.authenticate(
        localizedReason: 'Scan to access NexusOS',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (authenticated && context.mounted) {
        Navigator.pushNamed(context, '/dashboard');
      } else if (context.mounted) {
        _showSnack(context, 'Access Denied', Colors.redAccent);
      }
    } catch (e) {
      _showSnack(context, 'Error: ${e.toString()}', Colors.redAccent);
    }
  }

  void _showSnack(BuildContext context, String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 100,
                  color: Colors.cyanAccent,
                ),
                const SizedBox(height: 24),

                Text(
                  'ACCESS NEXUS',
                  style: GoogleFonts.orbitron(
                    color: Colors.cyanAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  'Biometric Authentication Required',
                  style: GoogleFonts.orbitron(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 32),
                GestureDetector(
                  onTap: () => _authenticate(context),
                  child: Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [Colors.cyanAccent, Colors.blueAccent],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.cyanAccent.withOpacity(0.6),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.fingerprint, size: 36, color: Colors.black),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Touch or Face to Unlock',
                  style: GoogleFonts.orbitron(
                    color: Colors.grey,
                    fontSize: 10,
                    letterSpacing: 1.1,
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
