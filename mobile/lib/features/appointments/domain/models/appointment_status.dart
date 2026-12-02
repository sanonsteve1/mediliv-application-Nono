import 'package:flutter/material.dart';
import 'package:mediliv/core/constants/app_colors.dart';

enum AppointmentStatus {
  enAttente,
  confirme,
  reporte,
  termine,
  annule,
  refuse,
}

extension AppointmentStatusX on AppointmentStatus {
  String get labelFr {
    switch (this) {
      case AppointmentStatus.enAttente:
        return 'En attente de confirmation';
      case AppointmentStatus.confirme:
        return 'Confirmé';
      case AppointmentStatus.reporte:
        return 'Reporté';
      case AppointmentStatus.termine:
        return 'Terminé';
      case AppointmentStatus.annule:
        return 'Annulé';
      case AppointmentStatus.refuse:
        return 'Refusé';
    }
  }

  Color get color {
    switch (this) {
      case AppointmentStatus.enAttente:
        return const Color(0xFFE8A317);
      case AppointmentStatus.confirme:
        return AppColors.primary;
      case AppointmentStatus.reporte:
        return AppColors.secondary;
      case AppointmentStatus.termine:
        return const Color(0xFF4C8BF5);
      case AppointmentStatus.annule:
      case AppointmentStatus.refuse:
        return AppColors.alert;
    }
  }
}

enum AppointmentTab { aVenir, termines, annules }

extension AppointmentTabX on AppointmentTab {
  String get labelFr {
    switch (this) {
      case AppointmentTab.aVenir:
        return 'À venir';
      case AppointmentTab.termines:
        return 'Terminés';
      case AppointmentTab.annules:
        return 'Annulés';
    }
  }
}
