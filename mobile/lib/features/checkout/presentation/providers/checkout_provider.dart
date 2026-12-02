import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediliv/core/constants/checkout_config.dart';
import 'package:mediliv/core/features/loyalty_feature.dart';
import 'package:mediliv/features/cart/presentation/providers/cart_provider.dart';
import 'package:mediliv/features/home/presentation/providers/home_provider.dart';
import 'package:mediliv/features/loyalty/presentation/providers/loyalty_provider.dart';
import 'package:mediliv/features/order/domain/models/delivery_address.dart';
import 'package:mediliv/features/order/domain/models/pickup_point.dart';
import 'package:mediliv/features/order/domain/models/reception_mode.dart';

class CheckoutState {
  const CheckoutState({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.email = '',
    this.receptionMode = ReceptionMode.homeDelivery,
    this.city = 'Ouagadougou',
    this.district = '',
    this.street = '',
    this.landmark = '',
    this.contactPhone = '',
    this.latitude,
    this.longitude,
    this.pickupPointId,
    this.deliveryInstructions = '',
    this.confirmedAccuracy = false,
    this.provisionalReference,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final ReceptionMode receptionMode;
  final String city;
  final String district;
  final String street;
  final String landmark;
  final String contactPhone;
  final double? latitude;
  final double? longitude;
  final String? pickupPointId;
  final String deliveryInstructions;
  final bool confirmedAccuracy;
  final String? provisionalReference;

  DeliveryAddress get deliveryAddress => DeliveryAddress(
        city: city.trim(),
        district: district.trim(),
        street: street.trim(),
        landmark: landmark.trim(),
        phoneNumber: (contactPhone.isNotEmpty ? contactPhone : phone).trim(),
        latitude: latitude,
        longitude: longitude,
      );

  CheckoutState copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    ReceptionMode? receptionMode,
    String? city,
    String? district,
    String? street,
    String? landmark,
    String? contactPhone,
    double? latitude,
    double? longitude,
    String? pickupPointId,
    String? deliveryInstructions,
    bool? confirmedAccuracy,
    String? provisionalReference,
    bool clearPickup = false,
  }) {
    return CheckoutState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      receptionMode: receptionMode ?? this.receptionMode,
      city: city ?? this.city,
      district: district ?? this.district,
      street: street ?? this.street,
      landmark: landmark ?? this.landmark,
      contactPhone: contactPhone ?? this.contactPhone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      pickupPointId:
          clearPickup ? null : (pickupPointId ?? this.pickupPointId),
      deliveryInstructions:
          deliveryInstructions ?? this.deliveryInstructions,
      confirmedAccuracy: confirmedAccuracy ?? this.confirmedAccuracy,
      provisionalReference:
          provisionalReference ?? this.provisionalReference,
    );
  }
}

class CheckoutTotals {
  const CheckoutTotals({
    required this.subtotal,
    required this.deliveryFee,
    required this.discount,
    required this.loyaltyDiscount,
    required this.total,
    required this.itemCount,
  });

  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double loyaltyDiscount;
  final double total;
  final int itemCount;
}

final checkoutProvider =
    StateNotifierProvider<CheckoutNotifier, CheckoutState>((ref) {
  final notifier = CheckoutNotifier(ref.read(userSessionProvider));
  ref.listen<UserSession>(userSessionProvider, (_, next) {
    notifier.applySession(next);
  });
  return notifier;
});

class CheckoutNotifier extends StateNotifier<CheckoutState> {
  CheckoutNotifier(UserSession user)
      : super(
          CheckoutState(
            firstName: user.firstName,
            lastName: user.lastName,
            phone: user.phone,
            email: user.email,
            contactPhone: user.phone,
            provisionalReference: _buildReference(),
          ),
        );

  static String _buildReference() {
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    // `numero_commande` est unique côté backend : suffixe aléatoire.
    final suffix = Random().nextInt(1679616).toRadixString(36).toUpperCase().padLeft(4, '0');
    return 'CMD-$stamp-$suffix';
  }

  void ensureReference() {
    state = state.copyWith(
      provisionalReference: state.provisionalReference ?? _buildReference(),
    );
  }

  void refreshReference() {
    state = state.copyWith(provisionalReference: _buildReference());
  }

  void applySession(UserSession user) {
    state = state.copyWith(
      firstName: state.firstName.trim().isEmpty ? user.firstName : null,
      lastName: state.lastName.trim().isEmpty ? user.lastName : null,
      phone: state.phone.trim().isEmpty ? user.phone : null,
      email: state.email.trim().isEmpty ? user.email : null,
      contactPhone: state.contactPhone.trim().isEmpty ? user.phone : null,
    );
  }

  void updatePersonal({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
  }) {
    state = state.copyWith(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
    );
  }

  void setReceptionMode(ReceptionMode mode) {
    state = state.copyWith(receptionMode: mode);
  }

  void updateDelivery({
    String? city,
    String? district,
    String? street,
    String? landmark,
    String? contactPhone,
  }) {
    state = state.copyWith(
      city: city,
      district: district,
      street: street,
      landmark: landmark,
      contactPhone: contactPhone,
    );
  }

  void setGeographicAddress({
    required String label,
    required double latitude,
    required double longitude,
    String? city,
  }) {
    state = state.copyWith(
      street: label,
      city: (city == null || city.trim().isEmpty) ? state.city : city.trim(),
      landmark: '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
      latitude: latitude,
      longitude: longitude,
    );
  }

  void selectPickupPoint(String? id) {
    state = state.copyWith(pickupPointId: id, clearPickup: id == null);
  }

  void setInstructions(String value) {
    state = state.copyWith(deliveryInstructions: value);
  }

  void setConfirmedAccuracy(bool value) {
    state = state.copyWith(confirmedAccuracy: value);
  }

  /// [pickupPoints] : points de retrait chargés depuis l'API (`pickupPointsProvider`).
  String? validate({List<PickupPoint> pickupPoints = const []}) {
    if (state.firstName.trim().isEmpty) {
      return 'Veuillez saisir votre prénom.';
    }
    if (state.lastName.trim().isEmpty) {
      return 'Veuillez saisir votre nom.';
    }
    final phoneDigits = state.phone.replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length < 8 || phoneDigits.length > 15) {
      return 'Le numéro de téléphone est invalide.';
    }
    if (!state.confirmedAccuracy) {
      return 'Veuillez confirmer l\'exactitude des informations.';
    }

    if (state.receptionMode == ReceptionMode.homeDelivery) {
      if (state.latitude == null || state.street.trim().isEmpty) {
        return 'Autorisez la localisation pour récupérer votre adresse.';
      }
    } else {
      if (state.pickupPointId == null) {
        return 'Veuillez sélectionner un point de retrait.';
      }
      final points = pickupPoints.where((p) => p.id == state.pickupPointId);
      if (points.isEmpty || !points.first.isAvailable) {
        return 'Ce point de retrait n\'est pas disponible.';
      }
    }
    return null;
  }
}

final checkoutTotalsProvider = Provider<CheckoutTotals>((ref) {
  final cart = ref.watch(cartProvider);
  final checkout = ref.watch(checkoutProvider);
  final redemption = ref.watch(selectedCheckoutRedemptionProvider);
  final deliveryFee = checkout.receptionMode == ReceptionMode.homeDelivery
      ? CheckoutConfig.homeDeliveryFee
      : CheckoutConfig.pickupFee;
  const discount = CheckoutConfig.demoDiscount;
  final subtotal = cart.totalAmount;
  final eligible =
      (subtotal - discount).clamp(0, double.infinity).toDouble();
  var loyaltyDiscount = 0.0;
  if (loyaltyRewardsEnabled && redemption != null) {
    loyaltyDiscount = ref.read(loyaltyProvider.notifier).discountFor(
          redemption: redemption,
          eligibleAmount: eligible,
          deliveryFee: deliveryFee,
        );
  }
  return CheckoutTotals(
    subtotal: subtotal,
    deliveryFee: deliveryFee,
    discount: discount,
    loyaltyDiscount: loyaltyDiscount,
    total: (subtotal + deliveryFee - discount - loyaltyDiscount)
        .clamp(0, double.infinity)
        .toDouble(),
    itemCount: cart.totalQuantity,
  );
});
