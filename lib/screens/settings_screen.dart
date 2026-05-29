import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:local_auth/local_auth.dart';
import '../providers/theme_provider.dart';
import '../providers/app_preferences_provider.dart';
import '../utils/translations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _rememberMe = true;

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, AppPreferencesProvider>(
      builder: (context, themeProvider, preferencesProvider, child) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              "Settings".tr(context),
              style: TextStyle(
                color:
                    Theme.of(context).textTheme.headlineSmall?.color ??
                    Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _sectionHeader("Appearance".tr(context), context),
              _buildToggleTile(
                "Dark Mode".tr(context),
                Icons.dark_mode_outlined,
                themeProvider.isDarkMode,
                (v) {
                  themeProvider.setDarkMode(v);
                },
                context,
              ),
              const SizedBox(height: 24),
              _sectionHeader("Security".tr(context), context),
              _buildToggleTile(
                "Face ID / Biometrics".tr(context),
                Icons.fingerprint_rounded,
                preferencesProvider.useBiometrics,
                (v) async {
                  if (v) {
                    final LocalAuthentication auth = LocalAuthentication();
                    try {
                      final bool isSupported = await auth.isDeviceSupported();
                      final bool canCheck = await auth.canCheckBiometrics;
                      if (!isSupported || !canCheck) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Biometric authentication is not supported or set up on this device."),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                        return;
                      }

                      final bool didAuthenticate = await auth.authenticate(
                        localizedReason: 'Verify your identity to enable biometric login',
                        biometricOnly: true,
                      );

                       if (didAuthenticate && context.mounted) {
                        final messenger = ScaffoldMessenger.of(context);
                        await preferencesProvider.setUseBiometrics(true);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text("Face ID / Biometrics enabled successfully!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Biometric verification error: ${e.toString()}"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  } else {
                    if (context.mounted) {
                      final messenger = ScaffoldMessenger.of(context);
                      await preferencesProvider.setUseBiometrics(false);
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text("Face ID / Biometrics disabled."),
                          backgroundColor: Colors.black,
                        ),
                      );
                    }
                  }
                },
                context,
              ),
              _buildToggleTile(
                "Remember Me".tr(context),
                Icons.lock_outline_rounded,
                _rememberMe,
                (v) => setState(() => _rememberMe = v),
                context,
              ),
              const SizedBox(height: 24),
              _sectionHeader("Regional".tr(context), context),
              _buildDropdownTile(
                "Language".tr(context),
                Icons.language_rounded,
                preferencesProvider.selectedLanguage,
                ["English", "Malay", "Arabic", "French"],
                (v) {
                  preferencesProvider.setLanguage(v!);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Language changed successfully".tr(context, listen: false)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
                context,
              ),
              _buildDropdownTile(
                "Currency".tr(context),
                Icons.attach_money_rounded,
                preferencesProvider.selectedCurrency,
                ["USD (\$)", "MYR (RM)", "EUR (€)", "GBP (£)", "LKR (Rs)"],
                (v) => preferencesProvider.setCurrency(v!),
                context,
              ),
              const SizedBox(height: 24),
              _sectionHeader("About".tr(context), context),
              _buildInfoTile("App Version".tr(context), "1.0.0", context: context),
              _buildInfoTile(
                "Terms of Service".tr(context),
                "",
                onTap: () => _showPolicyDialog(
                  context,
                  "Terms of Service".tr(context, listen: false),
                  "By using MY.LINE, you agree to our Terms of Service.\n\n1. You must be at least 13 years old.\n2. You are responsible for your account.\n3. We reserve the right to modify these terms at any time.\n\nPlease read our full terms on our website for more detailed information.",
                ),
                context: context,
              ),
              _buildInfoTile(
                "Privacy Policy".tr(context),
                "",
                onTap: () => _showPolicyDialog(
                  context,
                  "Privacy Policy".tr(context, listen: false),
                  "Your privacy is important to us.\n\n1. We collect information to provide better services.\n2. We do not sell your personal data to third parties.\n3. You have the right to request deletion of your data.\n\nFor full details, please refer to our Privacy Policy page on our website.",
                ),
                context: context,
              ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionHeader(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color:
              Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black87,
        ),
      ),
    );
  }

  void _showPolicyDialog(BuildContext context, String title, String content) {
    final String closeText = "Close".tr(context, listen: false);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(dialogContext).cardColor,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text(content, style: const TextStyle(height: 1.5, fontSize: 14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(closeText, style: TextStyle(color: Theme.of(dialogContext).textTheme.bodyLarge?.color ?? Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildToggleTile(
    String title,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).iconTheme.color),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    IconData icon,
    String value,
    List<String> options,
    Function(String?) onChanged,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).iconTheme.color),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            items: options
                .map(
                  (o) => DropdownMenuItem(
                    value: o,
                    child: Text(o, style: const TextStyle(fontSize: 13)),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(
    String title,
    String value, {
    VoidCallback? onTap,
    required BuildContext context,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                value.isNotEmpty
                    ? Text(
                        value,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodySmall?.color,
                          fontSize: 13,
                        ),
                      )
                    : Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
