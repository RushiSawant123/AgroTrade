import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../localization/app_language.dart';
import 'package:agrotrade_new/screens/helper/register/helper_basic_details_screen.dart';
import 'buyer/new user/buyer_basic_details_screen.dart';
import 'farmer/farmer_basic_details_screen.dart';
import 'auth/phone_otp_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  @override
  void initState() {
    super.initState();
    // ✅ Load cached language
    AppLanguage.loadLanguage();
  }

  // ---------------- ROLE SELECTION ----------------
  void _onRoleSelected(BuildContext context, String role) {
    if (role == "farmer") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const FarmerBasicDetailsScreen(),
        ),
      );
      return;
    }

    if (role == "buyer") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const BuyerBasicDetailsScreen(),
        ),
      );
      return;
    }

    if (role == "helper") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const HelperBasicDetailsScreen(),
        ),
      );
      return;
    }

    final t = AppLocalizations.of(context)!;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          t.roleComingSoon(role), // ✅ positional (manual localization)
        ),
      ),
    );
  }

  // ---------------- LOGIN ----------------
  void _onLoginTap(BuildContext context) {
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
                appBar: AppBar(
                  title: Text(t.selectRoleTitle),
                  centerTitle: true,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.language),
                      onPressed: _showLanguageSheet,
                    ),
                  ],
                ),
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),

                      Text(
                        t.whoAreYou,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        t.chooseRoleSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),

                      const SizedBox(height: 28),

                      // ================= FARMER =================
                      RoleCard(
                        icon: Icons.agriculture,
                        title: t.farmer,
                        subtitle: t.farmerSubtitle,
                        color: Colors.green,
                        onTap: () => _onRoleSelected(context, "farmer"),
                      ),

                      // ================= BUYER =================
                      RoleCard(
                        icon: Icons.shopping_cart,
                        title: t.buyer,
                        subtitle: t.buyerSubtitle,
                        color: Colors.blue,
                        onTap: () => _onRoleSelected(context, "buyer"),
                      ),

                      // ================= HELPER =================
                      RoleCard(
                        icon: Icons.support_agent,
                        title: t.helper,
                        subtitle: t.helperSubtitle,
                        color: Colors.orange,
                        onTap: () => _onRoleSelected(context, "helper"),
                      ),

                      const Spacer(),

                      TextButton(
                        onPressed: () => _onLoginTap(context),
                        child: Text(t.alreadyUserLogin),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ---------------- LANGUAGE SWITCH ----------------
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

// =======================================================
// ROLE CARD WIDGET
// =======================================================

class RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
