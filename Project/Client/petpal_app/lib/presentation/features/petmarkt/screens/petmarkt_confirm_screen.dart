import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:petpal_app/core/theme/app_colors.dart';
import 'package:petpal_app/core/theme/app_text_styles.dart';
import 'package:petpal_app/presentation/features/petmarkt/providers/petmarkt_provider.dart';
import 'package:petpal_app/presentation/widgets/common/app_appbar.dart';
import 'package:petpal_app/routes/app_routes.dart';
import 'package:provider/provider.dart';


class PetMarktConfirmScreen extends StatefulWidget {
  const PetMarktConfirmScreen({super.key});
  @override
  State<PetMarktConfirmScreen> createState() => _PetMarktConfirmScreenState();
}

class _PetMarktConfirmScreenState extends State<PetMarktConfirmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _countryCtrl = TextEditingController(text: 'España');
  final _postalCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  final _cardCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvcCtrl = TextEditingController();
  final _paypalCtrl = TextEditingController();

  bool _savePayment = false;
  bool _confirmed = false;
  bool _loading = false;
  String _paymentType = 'CREDIT_CARD';
  int? _savedMethodIndex;

  static const String obligatoryField = 'Campo obligatorio';

  @override
  void dispose() {
    for (final c in [
      _addressCtrl,
      _countryCtrl,
      _postalCtrl,
      _holderCtrl,
      _cardCtrl,
      _expiryCtrl,
      _cvcCtrl,
      _paypalCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(PetMarktProvider provider) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    Map<String, dynamic> paymentInfo;
    if (_paymentType == 'SAVED' && _savedMethodIndex != null) {
      final saved = provider.paymentMethods[_savedMethodIndex!];
      if (saved.type.toUpperCase() == 'PAYPAL') {
        final emailMatch = RegExp(
          r'"email"\s*:\s*"([^"]+)"',
        ).firstMatch(saved.details);
        paymentInfo = {
          'type': 'PAYPAL',
          'paypalEmail': emailMatch?.group(1) ?? '',
          'saveMethod': false,
        };
      } else {
        final last4Match = RegExp(
          r'"last4"\s*:\s*"(\d{4})"',
        ).firstMatch(saved.details);
        final expiryMatch = RegExp(
          r'"expiry"\s*:\s*"([^"]+)"',
        ).firstMatch(saved.details);
        final holderMatch = RegExp(
          r'"cardholderName"\s*:\s*"([^"]+)"',
        ).firstMatch(saved.details);
        paymentInfo = {
          'type': 'CREDIT_CARD',
          'cardNumber':
              '0000000000000000'.substring(0, 12) +
              (last4Match?.group(1) ?? '0000'),
          'expiry': expiryMatch?.group(1) ?? '01/99',
          'cvv': '000',
          'cardholderName': holderMatch?.group(1) ?? 'Saved Card',
          'saveMethod': false,
        };
      }
    } else if (_paymentType == 'PAYPAL') {
      paymentInfo = {
        'type': 'PAYPAL',
        'paypalEmail': _paypalCtrl.text.trim(),
        'saveMethod': _savePayment,
      };
    } else {
      paymentInfo = {
        'type': 'CREDIT_CARD',
        'cardholderName': _holderCtrl.text.trim(),
        'cardNumber': _cardCtrl.text.replaceAll(' ', ''),
        'expiry': _expiryCtrl.text.trim(),
        'cvv': _cvcCtrl.text.trim(),
        'saveMethod': _savePayment,
      };
    }

    final ok = await provider.placeOrder(
      address: _addressCtrl.text.trim(),
      country: _countryCtrl.text.trim(),
      postalCode: _postalCtrl.text.trim(),
      paymentInfo: paymentInfo,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (ok) _confirmed = true;
    });
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Error al procesar el pedido'),
          backgroundColor: AppColors.error300,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PetMarktProvider>();
    if (_confirmed) return _buildSuccess(context);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const PetPalAppBar(title: 'Confirmar pedido', showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('Resumen del pedido'),
              const SizedBox(height: 12),
              ...provider.cart.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        color: AppColors.gray100,
                        child: const Icon(
                          Icons.storefront_outlined,
                          color: AppColors.dark,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: AppTextStyles.smallSemibold.copyWith(
                                color: AppColors.dark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'x${item.quantity} · ${item.calculatedSubtotal.toStringAsFixed(2)} €',
                              style: AppTextStyles.smallRegular.copyWith(
                                color: AppColors.gray500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20, color: AppColors.gray200),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: AppTextStyles.sectionInnerTitle.copyWith(
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    '${provider.cartTotal.toStringAsFixed(2)} €',
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: AppColors.primaryMain,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _sectionTitle('Dirección de envío'),
              const SizedBox(height: 12),
              _field(
                ctrl: _addressCtrl,
                label: 'Dirección',
                hint: 'Calle, número, piso...',
                validator: _required,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      ctrl: _countryCtrl,
                      label: 'País',
                      hint: 'España',
                      validator: _required,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 120,
                    child: _field(
                      ctrl: _postalCtrl,
                      label: 'C.P.',
                      hint: '28001',
                      keyboardType: TextInputType.number,
                      validator: _required,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _sectionTitle('Método de pago'),
              const SizedBox(height: 12),
              if (provider.paymentMethods.isNotEmpty) ...[
                _label('Métodos guardados'),
                const SizedBox(height: 8),
                ...provider.paymentMethods.asMap().entries.map((e) {
                  final idx = e.key;
                  final method = e.value;
                  final isSelected =
                      _paymentType == 'SAVED' && _savedMethodIndex == idx;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _paymentType = 'SAVED';
                      _savedMethodIndex = idx;
                    }),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary50
                            : AppColors.gray100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryMain
                              : AppColors.gray300,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            method.type.toUpperCase() == 'PAYPAL'
                                ? Icons.account_balance_wallet_outlined
                                : Icons.credit_card,
                            color: isSelected
                                ? AppColors.primaryMain
                                : AppColors.gray500,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              method.displayLabel,
                              style: AppTextStyles.smallSemibold.copyWith(
                                color: isSelected
                                    ? AppColors.primaryMain
                                    : AppColors.dark,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primaryMain,
                              size: 18,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Text(
                  '— O pagar con nuevo método —',
                  style: AppTextStyles.extraSmallSemibold.copyWith(
                    color: AppColors.gray400,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: _payTypeBtn(
                      'CREDIT_CARD',
                      Icons.credit_card,
                      'Tarjeta',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _payTypeBtn(
                      'PAYPAL',
                      Icons.account_balance_wallet_outlined,
                      'PayPal',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_paymentType == 'PAYPAL') ...[
                _field(
                  ctrl: _paypalCtrl,
                  label: 'Email de PayPal',
                  hint: 'tu@paypal.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.isEmpty) return obligatoryField;
                    if (!v.contains('@')) return 'Email no válido';
                    return null;
                  },
                ),
              ] else if (_paymentType == 'CREDIT_CARD') ...[
                _field(
                  ctrl: _holderCtrl,
                  label: 'Titular',
                  hint: 'Nombre como en la tarjeta',
                  validator: _required,
                ),
                const SizedBox(height: 12),
                _label('Número de tarjeta'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _cardCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _CardFmt(),
                  ],
                  maxLength: 19,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.dark,
                    letterSpacing: 2,
                  ),
                  validator: (v) {
                    final d = v?.replaceAll(' ', '') ?? '';
                    if (d.isEmpty) return obligatoryField;
                    if (d.length != 16) return 'Debe tener 16 dígitos';
                    return null;
                  },
                  decoration: _inputDeco(
                    '0000 0000 0000 0000',
                    suffixIcon: const Icon(
                      Icons.credit_card,
                      color: AppColors.gray400,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Fecha caducidad'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _expiryCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              _ExpiryFmt(),
                            ],
                            maxLength: 5,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.dark,
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Obligatorio';
                              if (v.length != 5) return 'MM/YY';
                              return null;
                            },
                            decoration: _inputDeco('05/27'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('CVC'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _cvcCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            maxLength: 3,
                            obscureText: true,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.dark,
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Obligatorio';
                              if (v.length != 3) return '3 dígitos';
                              return null;
                            },
                            decoration: _inputDeco('•••'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              if (_paymentType != 'SAVED') ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _savePayment,
                      activeColor: AppColors.primaryMain,
                      onChanged: (v) =>
                          setState(() => _savePayment = v ?? false),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _savePayment = !_savePayment),
                        child: Text(
                          'Guardar para futuras compras',
                          style: AppTextStyles.smallRegular.copyWith(
                            color: AppColors.gray700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_savePayment)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      'Podrás verlo en Configuración › Métodos de pago.',
                      style: AppTextStyles.extraSmallSemibold.copyWith(
                        color: AppColors.primaryMain,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 32),
              SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : () => _submit(provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryMain,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Realizar pedido',
                            style: AppTextStyles.oneLinerSemibold.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _payTypeBtn(String type, IconData icon, String label) {
    final isSelected = _paymentType == type;
    return GestureDetector(
      onTap: () => setState(() {
        _paymentType = type;
        _savedMethodIndex = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary50 : AppColors.white,
          border: Border.all(
            color: isSelected ? AppColors.primaryMain : AppColors.gray300,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primaryMain : AppColors.gray500,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.smallSemibold.copyWith(
                color: isSelected ? AppColors.primaryMain : AppColors.gray600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) => Scaffold(
    backgroundColor: AppColors.white,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primary50,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryMain, width: 2),
              ),
              child: const Icon(
                Icons.check,
                size: 48,
                color: AppColors.primaryMain,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '¡Pedido realizado!',
              style: AppTextStyles.sectionTitle.copyWith(color: AppColors.dark),
            ),
            const SizedBox(height: 8),
            Text(
              'Tu pedido está en camino. Recibirás confirmación en tu correo.',
              style: AppTextStyles.body.copyWith(color: AppColors.gray500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.home,
                  (_) => false,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryMain,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Volver al inicio',
                  style: AppTextStyles.oneLinerSemibold.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _sectionTitle(String t) => Text(
    t,
    style: AppTextStyles.sectionInnerTitle.copyWith(color: AppColors.dark),
  );
  Widget _label(String t) => Text(
    t,
    style: AppTextStyles.extraSmallSemibold.copyWith(
      color: AppColors.dark,
      fontSize: 12,
    ),
  );

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _label(label),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTextStyles.body.copyWith(color: AppColors.dark),
        decoration: _inputDeco(hint),
      ),
    ],
  );

  InputDecoration _inputDeco(
    String hint, {
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: AppTextStyles.body.copyWith(color: AppColors.gray400),
    counterText: '',
    filled: true,
    fillColor: AppColors.gray100,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primaryMain, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error300, width: 1.2),
    ),
  );

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? obligatoryField : null;
}

class _CardFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll(' ', '');
    final buf = StringBuffer();
    for (int i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(d[i]);
    }
    final s = buf.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _ExpiryFmt extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue o, TextEditingValue n) {
    final d = n.text.replaceAll('/', '');
    if (d.isEmpty) return n.copyWith(text: '');
    if (d.length <= 2) return n.copyWith(text: d);
    final s = '${d.substring(0, 2)}/${d.substring(2)}';
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}
