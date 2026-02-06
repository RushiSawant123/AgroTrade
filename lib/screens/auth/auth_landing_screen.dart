import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../localization/app_language.dart';
import '../role_selection_screen.dart';
import 'phone_otp_screen.dart';

class AuthLandingScreen extends StatefulWidget {
  const AuthLandingScreen({super.key});

  @override
  State<AuthLandingScreen> createState() => _AuthLandingScreenState();
}

class _AuthLandingScreenState extends State<AuthLandingScreen> {
  @override
  void initState() {
    super.initState();
    // ✅ Load saved language once
    AppLanguage.loadLanguage();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLanguage.localeNotifier,
      builder: (context, locale, _) {
        return Localizations.override(
          context: context,
          locale: locale,
          child: Builder(
            builder: (context) {
              final t = AppLocalizations.of(context)!;

              return Scaffold(
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // 🌍 LANGUAGE BUTTON
                        Align(
                          alignment: Alignment.topRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.language),
                            label: Text(t.selectLanguage),
                            onPressed: _showLanguageSheet,
                          ),
                        ),

                        const Spacer(),

                        // 🟢 APP TITLE
                        Text(
                          t.appTitle,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // 🔹 TAGLINE
                        Text(
                          t.appTagline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 48),

                        // 🟢 REGISTER BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RoleSelectionScreen(),
                                ),
                              );
                            },
                            child: Text(t.register),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 🔹 LOGIN BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PhoneOtpScreen(
                                    farmerData: {},
                                    isLogin: true,
                                    role: 'farmer',
                                  ),
                                ),
                              );
                            },
                            child: Text(t.login),
                          ),
                        ),

                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // 🌍 Language selector
  void _showLanguageSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _languageTile('English', const Locale('en')),
          _languageTile('मराठी', const Locale('mr')),
        ],
      ),
    );
  }

  Widget _languageTile(String label, Locale locale) {
    return ListTile(
      title: Text(label),
      onTap: () async {
        // ✅ Save + update globally
        await AppLanguage.changeLanguage(locale);
        Navigator.pop(context);
      },
    );
  }
}
