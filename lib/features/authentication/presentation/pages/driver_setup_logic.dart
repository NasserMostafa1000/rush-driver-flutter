part of 'driver_setup_page.dart';

/// Form state, uploads and step navigation for driver setup.
abstract class _DriverSetupLogic extends ConsumerState<DriverSetupPage> {
  final _page = PageController();
  int _step = 0;
  bool _busy = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _city = 'Dubai';
  File? _profilePhoto;
  File? _personalPhoto;
  File? _licenseFront;
  VehicleKind? _vehicle;
  final _plate = TextEditingController();
  File? _vehiclePhoto;
  final _nationalId = TextEditingController();
  File? _idFront;
  File? _idBack;
  File? _faceScan;
  bool _idFrontUploaded = false;
  bool _idBackUploaded = false;
  bool _uploadingIdDoc = false;

  /// Cloudflare R2 object keys returned by the API (store these in DB).
  DriverUploadPaths _paths = const DriverUploadPaths();

  static const _cities = [
    'Dubai',
    'Abu Dhabi',
    'Sharjah',
    'Ajman',
    'Ras Al Khaimah',
    'Fujairah',
    'Umm Al Quwain',
  ];

  late final DriverSetupUploader _uploader;

  @override
  void initState() {
    super.initState();
    _uploader = DriverSetupUploader(ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user == null || !mounted) return;
      // Accounts without a name are stored as 'Rush Captain'; never
      // show that placeholder (or an empty email) as pre-filled data.
      final name = user.name.trim();
      final email = user.email?.trim() ?? '';
      setState(() {
        if (name.isNotEmpty && name != 'Rush Captain') _name.text = name;
        if (email.isNotEmpty) _email.text = email;
      });
    });
  }

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _email.dispose();
    _plate.dispose();
    _nationalId.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _step = step);
    _page.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_busy) return;
    if (_step == 0) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.login);
      }
      return;
    }
    _go(_step - 1);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pick(void Function(File file) apply) async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => apply(file));
  }

  Future<void> _pickCamera(void Function(File file) apply) async {
    final file = await ImagePickHelper.fromCamera();
    if (file == null || !mounted) return;
    setState(() => apply(file));
  }

  /// Upload national ID front/back as soon as the user picks them (draft on server).
  Future<void> _pickAndUploadId({required bool front}) async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() {
      if (front) {
        _idFront = file;
        _idFrontUploaded = false;
      } else {
        _idBack = file;
        _idBackUploaded = false;
      }
      _uploadingIdDoc = true;
    });
    try {
      _paths = await _uploader.uploadIdDocument(
        front: front ? file : null,
        back: front ? null : file,
        current: _paths,
      );
      if (!mounted) return;
      setState(() {
        if (front) {
          _idFrontUploaded = true;
        } else {
          _idBackUploaded = true;
        }
      });
    } catch (e) {
      if (mounted) {
        _toast(DriverSetupUploader.errorMessage(e));
        setState(() {
          if (front) {
            _idFront = null;
            _idFrontUploaded = false;
          } else {
            _idBack = null;
            _idBackUploaded = false;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _uploadingIdDoc = false);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) _toast(DriverSetupUploader.errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _nextFromStep1() async {
    if (_name.text.trim().isEmpty) {
      _toast(context.l10n.fieldRequired);
      return;
    }
    final email = _email.text.trim();
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _toast(tr('Enter a valid email'));
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep1(
        name: _name.text.trim(),
        email: email.isEmpty ? null : email,
        city: _city,
        profilePhoto: _profilePhoto,
        current: _paths,
      );
      if (mounted) _go(1);
    });
  }

  Future<void> _nextFromStep2() async {
    if (_vehicle == null) {
      _toast(context.l10n.setupPickVehicle);
      return;
    }
    if (_plate.text.trim().isEmpty) {
      _toast(context.l10n.setupEnterPlate);
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep2(
        vehicle: _vehicle!,
        plate: _plate.text.trim(),
        personalPhoto: _personalPhoto,
        licenseFront: _licenseFront,
        vehiclePhoto: _vehiclePhoto,
        current: _paths,
      );
      if (mounted) _go(2);
    });
  }

  Future<void> _finish() async {
    if (_nationalId.text.trim().isEmpty) {
      _toast(context.l10n.setupEnterNationalId);
      return;
    }
    if (!isValidEmiratesId(_nationalId.text)) {
      _toast(tr('Enter a valid Emirates ID: 15 digits starting with 784.'));
      return;
    }
    if (_uploadingIdDoc) {
      _toast(context.l10n.setupUploadingDocsWait);
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep3(
        nationalId: _nationalId.text.trim(),
        // Already uploaded on pick — only resend if upload failed earlier.
        idFront: _idFrontUploaded ? null : _idFront,
        idBack: _idBackUploaded ? null : _idBack,
        faceScan: _faceScan,
        personalPhoto: null,
        current: _paths,
      );
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setBool(StorageKeys.driverSetupCompleted, true);
      if (_vehicle != null) {
        await prefs.setString(
          StorageKeys.driverVehicleKind,
          _vehicle!.apiCode,
        );
      }
      if (!mounted) return;
      final l10n = context.l10n;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.setupPendingApprovalTitle),
          content: Text(l10n.setupPendingApprovalBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.setupPendingApprovalGotIt),
            ),
          ],
        ),
      );
      if (!mounted) return;
      context.go(RoutePaths.home);
    });
  }
}
