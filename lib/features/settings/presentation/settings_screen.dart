import 'package:flutter/material.dart';
import 'package:seeyourtask/core/constants/app_assets.dart';
import 'package:seeyourtask/core/constants/app_colors.dart';
import 'package:seeyourtask/common/widgets/cards/app_surface_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Text(
          'Application Settings',
          style: TextStyle(
            color: AppColors.offWhite,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Workspace preferences and integration settings',
          style: TextStyle(
            color: AppColors.mutedSilver,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 16),
        AppSurfaceCard(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Supabase Integration',
                style: TextStyle(
                  color: AppColors.offWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Follow the SUPABASE_SETUP.md guide in your project root to connect live PostgreSQL and Auth.',
                style: TextStyle(
                  color: AppColors.mutedSilver,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        AppSurfaceCard(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Image(
                image: AssetImage(AppAssets.logoVariant1),
                height: 40,
                width: 40,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SeeYourTask',
                      style: TextStyle(
                        color: AppColors.offWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Version 1.1a • Mobile Agile Management',
                      style: TextStyle(
                        color: AppColors.softAqua,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
