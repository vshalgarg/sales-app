import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/storage/app_storage.dart';
import '../../dialogs/general_closing_popup.dart';
import '../../../core/auth/auth_manager.dart';

class NewCustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const NewCustomAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  State<NewCustomAppBar> createState() => _NewCustomAppBarState();
}

class _NewCustomAppBarState extends State<NewCustomAppBar> {
  String email = "";

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final value = await AppStorage.getEmail();

    if (!mounted) return;

    setState(() {
      email = value ?? "";
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,

      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Image.asset('assets/images/img.png', fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 5),
          const Text(
            "Hisabio",
            style: TextStyle(
              color: AppColors.primaryPurple,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout, size: 30),
          onPressed: () {
            ExitConfirmationDialog.show(
              context,
              bodyText: "Are you sure you want to logout?",
              icon: Icons.logout,
              saveButtonText: "Logout",
              discardButtonText: "Cancel",
              isLogout: true,
              onSave: () async {
                await AuthManager().logout();
              },

              onDiscard: () {
                Navigator.pop(context);
              },
            );
          },
        ),
      ],
    );
  }
}
