import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mediliv/core/constants/app_colors.dart';
import 'package:mediliv/core/network/user_facing_message.dart';
import 'package:mediliv/core/widgets/custom_text_field.dart';
import 'package:mediliv/core/widgets/primary_button.dart';
import 'package:mediliv/features/profile/domain/models/user_address.dart';
import 'package:mediliv/features/profile/presentation/providers/profile_provider.dart';

class AddressesPage extends ConsumerWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Mes adresses',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editAddress(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: addresses.isEmpty
          ? Center(
              child: Text(
                'Aucune adresse enregistrée.',
                style: GoogleFonts.poppins(),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
              itemCount: addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final a = addresses[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              a.label,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (a.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Principale',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      Text('${a.street}, ${a.district}, ${a.city}'),
                      if (a.landmark != null) Text('Indications : ${a.landmark}'),
                      if (a.phoneNumber != null)
                        Text('Contact : ${a.phoneNumber}'),
                      Wrap(
                        spacing: 4,
                        runSpacing: 0,
                        children: [
                          TextButton(
                            onPressed: () => _editAddress(context, ref, a),
                            child: const Text('Modifier'),
                          ),
                          if (!a.isDefault)
                            TextButton(
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(addressesProvider.notifier)
                                      .setDefault(a.id);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          userFacingMessage(
                                            e,
                                            fallback:
                                                'Impossible d’enregistrer l’adresse.',
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text('Définir comme principale'),
                            ),
                          TextButton(
                            onPressed: () async {
                              try {
                                await ref
                                    .read(addressesProvider.notifier)
                                    .remove(a.id);
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                          userFacingMessage(
                                            e,
                                            fallback:
                                                'Impossible d’enregistrer l’adresse.',
                                          ),
                                        ),
                                      ),
                                  );
                                }
                              }
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.alert,
                            ),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _editAddress(
    BuildContext context,
    WidgetRef ref, [
    UserAddress? existing,
  ]) async {
    final label = TextEditingController(text: existing?.label ?? 'Domicile');
    final city = TextEditingController(text: existing?.city ?? '');
    final district = TextEditingController(text: existing?.district ?? '');
    final street = TextEditingController(text: existing?.street ?? '');
    final landmark = TextEditingController(text: existing?.landmark ?? '');
    final phone = TextEditingController(text: existing?.phoneNumber ?? '');
    var isDefault = existing?.isDefault ?? false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModal) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      existing == null
                          ? 'Ajouter une adresse'
                          : 'Modifier l’adresse',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Nom de l’adresse',
                      controller: label,
                      hint: 'Domicile, Travail, Autre',
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(label: 'Ville', controller: city),
                    const SizedBox(height: 10),
                    CustomTextField(label: 'Quartier', controller: district),
                    const SizedBox(height: 10),
                    CustomTextField(label: 'Rue', controller: street),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Indications complémentaires',
                      controller: landmark,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Téléphone de contact',
                      controller: phone,
                      keyboardType: TextInputType.phone,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Adresse principale'),
                      value: isDefault,
                      activeThumbColor: AppColors.primary,
                      onChanged: (v) => setModal(() => isDefault = v),
                    ),
                    PrimaryButton(
                      label: 'Enregistrer',
                      onPressed: () async {
                        final address = UserAddress(
                          id: existing?.id ?? '',
                          userId: existing?.userId ?? '',
                          label: label.text.trim().isEmpty
                              ? 'Autre'
                              : label.text.trim(),
                          city: city.text.trim(),
                          district: district.text.trim(),
                          street: street.text.trim(),
                          landmark: landmark.text.trim().isEmpty
                              ? null
                              : landmark.text.trim(),
                          phoneNumber: phone.text.trim().isEmpty
                              ? null
                              : phone.text.trim(),
                          isDefault: isDefault,
                        );
                        try {
                          if (existing == null) {
                            await ref
                                .read(addressesProvider.notifier)
                                .add(address);
                          } else {
                            await ref
                                .read(addressesProvider.notifier)
                                .update(address);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                        content: Text(
                                          userFacingMessage(
                                            e,
                                            fallback:
                                                'Impossible d’enregistrer l’adresse.',
                                          ),
                                        ),
                                      ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
