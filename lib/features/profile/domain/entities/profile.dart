import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:velvet/core/theme/app_colors.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.loyaltyPoints,
    required this.loyaltyLevel,
    required this.totalTrips,
    required this.totalKm,
    required this.totalCO2Saved,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int loyaltyPoints;
  final String loyaltyLevel; // 'green', 'silver', 'gold'
  final int totalTrips;
  final double totalKm;
  final double totalCO2Saved;

  String get fullName => '$firstName $lastName';

  String get initials =>
      '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'
          .toUpperCase();

  String get levelLabel {
    switch (loyaltyLevel) {
      case 'silver':
        return 'Argent';
      case 'gold':
        return 'Or';
      default:
        return 'Vert';
    }
  }

  Color get levelColor {
    switch (loyaltyLevel) {
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'gold':
        return const Color(0xFFD4A853);
      default:
        return AppColors.success;
    }
  }

  int get pointsToNextLevel {
    if (loyaltyLevel == 'green') return 1000 - loyaltyPoints;
    if (loyaltyLevel == 'silver') return 5000 - loyaltyPoints;
    return 0;
  }

  double get progressToNextLevel {
    if (loyaltyLevel == 'green') return loyaltyPoints / 1000.0;
    if (loyaltyLevel == 'silver') {
      return (loyaltyPoints - 1000) / 4000.0;
    }
    return 1.0;
  }

  String get nextLevelLabel {
    if (loyaltyLevel == 'green') return 'Argent';
    if (loyaltyLevel == 'silver') return 'Or';
    return 'Or';
  }

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        loyaltyPoints,
        loyaltyLevel,
        totalTrips,
        totalKm,
        totalCO2Saved,
      ];
}
