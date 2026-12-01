import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hisabio/app/navigation/app_navigator.dart';
import 'package:hisabio/app/transitions/splash_entry_transition.dart';
import 'package:hisabio/core/constants/app_colors.dart';
import 'package:hisabio/shared/services/loading_service.dart';

class MyApp extends StatelessWidget {
  final Widget initialScreen;

  const MyApp({
    super.key,
    required this.initialScreen,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.navigatorKey,
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        textTheme: GoogleFonts.nunitoTextTheme(
          ThemeData.light().textTheme,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryPurple,
        ),
      ),

      builder: (context, child) {
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),

            ValueListenableBuilder<bool>(
              valueListenable: LoadingService.isLoading,
              builder: (context, isLoading, _) {
                if (!isLoading) {
                  return const SizedBox.shrink();
                }

                return Positioned.fill(
                  child: Container(
                    color: Colors.white.withValues(alpha: 0.45),
                    child: Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(15),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primaryPurple,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },

      home: SplashEntryTransition(
        child: initialScreen,
      ),
    );
  }
}