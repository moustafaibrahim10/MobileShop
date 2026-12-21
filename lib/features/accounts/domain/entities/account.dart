import 'package:equatable/equatable.dart';

class Account extends Equatable {
  final String id;
  final String shopId;
  final String name;
  final String type; // e.g. CashDrawer, VodafoneWallet, FawryMachine
  final String provider;
  final double currentBalance;
  final double openingBalance;
  final bool isActive;
  final String createdAtUtc;

  const Account({
    required this.id,
    required this.shopId,
    required this.name,
    required this.type,
    required this.provider,
    required this.currentBalance,
    required this.openingBalance,
    required this.isActive,
    required this.createdAtUtc,
  });

  bool get isCashDrawer => type.toLowerCase() == 'cashdrawer' || provider.toLowerCase() == 'cashdrawer' || provider.toLowerCase() == 'drawer';
  bool get isFawryMachine => type.toLowerCase() == 'machine' || provider.toLowerCase() == 'fawry' || name.toLowerCase().contains('فوري') || name.toLowerCase().contains('fawry');
  bool get isPosMachine => isFawryMachine || type.toLowerCase() == 'machine' || provider.toLowerCase() == 'aman' || name.toLowerCase().contains('أمان');
  bool get isEWallet => type.toLowerCase() == 'cashwallet' || provider.toLowerCase() == 'vodafone' || name.toLowerCase().contains('فودافون') || name.toLowerCase().contains('محفظة') || name.toLowerCase().contains('vodafone') || name.toLowerCase().contains('اورنج') || name.toLowerCase().contains('اتصالات');

  @override
  List<Object?> get props => [
        id,
        shopId,
        name,
        type,
        provider,
        currentBalance,
        openingBalance,
        isActive,
        createdAtUtc,
      ];
}
