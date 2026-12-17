import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/helpers/name_helpers.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../authentication/presentation/providers/driver_profile_providers.dart';
import '../providers/driver_profile_card_provider.dart';
import '../providers/driver_profile_detail_provider.dart';
import '../widgets/profile_subpage_header.dart';

part 'edit_profile_fields.dart';

/// Figma "Edit profile" — PATCH /auth/profile + PATCH /driver/profile.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _emergencyName;
  late final TextEditingController _emergencyPhone;

  File? _photo;
  bool _phoneUnlocked = false;
  bool _saving = false;
  bool _savedBanner = false;
  bool _hydrated = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _name = TextEditingController(text: user?.name ?? '');
    _phone = TextEditingController(
      text: UaeMobileInputFormatter.localDigits(user?.phone ?? ''),
    );
    _email = TextEditingController(text: user?.email ?? '');
    _emergencyName = TextEditingController();
    _emergencyPhone = TextEditingController();
    _refreshUser();
  }

  /// Pull the latest account (e.g. email linked from Google) from the server.
  Future<void> _refreshUser() async {
    final me = await ref.read(authRepositoryProvider).me();
    if (!mounted) return;
    me.fold((_) {}, (u) {
      ref.read(authControllerProvider.notifier).updateCachedUser(u);
      if (_email.text.trim().isEmpty && (u.email ?? '').isNotEmpty) {
        _email.text = u.email!;
      }
      if (_name.text.trim().isEmpty && u.name.isNotEmpty) {
        _name.text = u.name;
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  void _hydrate(DriverProfileDetail detail) {
    if (_hydrated) return;
    _hydrated = true;
    _emergencyName.text = detail.emergencyContactName ?? '';
    _emergencyPhone.text =
        UaeMobileInputFormatter.localDigits(detail.emergencyContactPhone ?? '');
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePickHelper.fromGallery();
    if (file == null || !mounted) return;
    setState(() => _photo = file);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _savedBanner = false;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final driverRepo = ref.read(driverProfileRepositoryProvider);
      final user = ref.read(currentUserProvider);

      final name = _name.text.trim();
      final email = _email.text.trim();
      final phoneRaw = _phone.text.trim();
      final phone = Formatters.uaePhone(phoneRaw);

      final authResult = await authRepo.updateProfile(
        name: name.isEmpty ? null : name,
        email: email.isEmpty ? null : email,
        phone: _phoneUnlocked && phone.isNotEmpty ? phone : null,
        profileImage: _photo,
      );

      await authResult.fold(
        (failure) async => throw failure,
        (updated) async {
          ref.read(authControllerProvider.notifier).updateCachedUser(updated);
        },
      );

      await driverRepo.updateProfile(
        name: name.isEmpty ? null : name,
        emergencyContactName: _emergencyName.text.trim(),
        emergencyContactPhone: _emergencyPhone.text.trim().isEmpty
            ? ''
            : Formatters.uaePhone(_emergencyPhone.text),
      );

      // Refresh me() so photo URL / phone stay in sync when multipart skipped fields.
      if (_photo != null || user?.name != name) {
        final me = await authRepo.me();
        me.fold((_) {}, (u) {
          ref.read(authControllerProvider.notifier).updateCachedUser(u);
        });
      }

      ref.invalidate(driverProfileDetailProvider);
      ref.invalidate(driverProfileCardProvider);

      if (!mounted) return;
      setState(() {
        _savedBanner = true;
        _phoneUnlocked = false;
        _photo = null;
      });
    } on Failure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } on ServerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(e.message))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(driverProfileDetailProvider);
    final user = ref.watch(currentUserProvider);
    final fullName = (user?.name ?? _name.text).trim();
    final initials = _initials(fullName);

    detailAsync.whenData(_hydrate);

    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (detail) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                  child: ProfileSubpageHeader(title: tr('Edit profile')),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _pickPhoto,
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor: AppColors.primarySoft,
                                backgroundImage: _photo != null
                                    ? FileImage(_photo!)
                                    : _networkImage(
                                        user?.profileImageUrl ??
                                            detail.personalPhotoUrl,
                                      ),
                                child: _photo == null &&
                                        _networkImage(
                                              user?.profileImageUrl ??
                                                  detail.personalPhotoUrl,
                                            ) ==
                                            null
                                    ? Text(
                                        initials,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 24,
                                          color: AppColors.primaryDeep,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: GestureDetector(
                                onTap: _pickPhoto,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr('Change photo'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: AppColors.primaryDeep,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'JPG or PNG · Up to 5 MB',
                                      style: TextStyle(
                                        color: AppColors.grey500,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _ProfileFields(
                          name: _name,
                          phone: _phone,
                          email: _email,
                          emergencyName: _emergencyName,
                          emergencyPhone: _emergencyPhone,
                          phoneUnlocked: _phoneUnlocked,
                          onUnlockPhone: () =>
                              setState(() => _phoneUnlocked = true),
                          savedBanner: _savedBanner,
                          saving: _saving,
                          onSave: _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  ImageProvider? _networkImage(String? url) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    return NetworkImage(url);
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return NameHelpers.firstName(name).isEmpty
          ? 'R'
          : NameHelpers.firstName(name)[0].toUpperCase();
    }
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
