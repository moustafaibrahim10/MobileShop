import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flow/l10n/app_localizations.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/components/app_button.dart';
import '../../../../shared/components/app_text_field.dart';
import '../cubit/accounts_cubit.dart';
import '../widgets/account_type_selector.dart';

class AddEditAccountScreen extends StatefulWidget {
  const AddEditAccountScreen({super.key});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  String _selectedType = 'CashDrawer';

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final balance = double.tryParse(_balanceController.text.trim()) ?? 0.0;

      context.read<AccountsCubit>().createAccount(
            name: name,
            type: _selectedType,
            openingBalance: balance,
          );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addShopAccount),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: l10n.machineName,
                hint: l10n.accountNameHint,
                controller: _nameController,
                validator: (val) => AppValidators.validateRequired(val, l10n.machineName),
              ),
              const SizedBox(height: 20),
              Text(l10n.accountType, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              AccountTypeSelector(
                selectedType: _selectedType,
                onSelected: (type) => setState(() => _selectedType = type),
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: l10n.openingBalance,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                controller: _balanceController,
                validator: (val) => AppValidators.validateNumber(val, l10n.openingBalance),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: l10n.saveMachine,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
