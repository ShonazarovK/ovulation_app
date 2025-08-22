import 'package:flutter/material.dart';

class SettingCard extends StatelessWidget {
  final String title;
  final String? value;
  final IconData icon;
  final bool showArrow;
  final Color primaryColor;
  final VoidCallback? onTap;

  const SettingCard({
    super.key,
    required this.title,
    this.value,
    required this.icon,
    this.showArrow = false,
    required this.primaryColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryColor),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          subtitle: value != null
              ? Text(
            value!,
            style: const TextStyle(fontSize: 14),
          )
              : null,
          trailing: showArrow
              ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey)
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        ),
      ),
    );
  }
}