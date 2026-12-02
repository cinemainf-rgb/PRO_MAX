import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/network_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});
  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final _ip = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _printer = PrinterService();
  String? _previewCode;
  VoucherProfile? _previewProfile;

  @override
  void initState() {
    super.initState();
    _ip.text = DbService.mikrotikIp;
    _user.text = DbService.mikrotikUser;
    _pass.text = DbService.mikrotikPass;
  }

  Future<void> _save() async {
    await DbService.saveMikrotik(_ip.text.trim(), _user.text.trim(), _pass.text);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ اعدادات الميكروتيك')));
  }

  void _makePreview(VoucherProfile p) {
    setState(() {
      _previewProfile = p;
      _previewCode = generateVoucherCode();
    });
  }

  Future<void> _printVoucher() async {
    if (_previewCode == null || _previewProfile == null) return;
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd HH:mm').format(now);
    final p = _previewProfile!;
    final code = _previewCode!;
    try {
      await NetworkService().createVoucherOnRouter(code: code, profileName: p.profileName);
    } catch (_) {}
    try { await _printer.printVoucher(code: code, price: p.price, quota: p.quota, date: date); } catch (_) {}
    final sale = Sale(id: now.millisecondsSinceEpoch.toString(), items: [SaleItem(productId: 'VOUCHER_${p.price}', name: 'كارت ${p.price} - $code', price: p.price.toDouble(), qty: 1)], total: p.price.toDouble(), date: DateFormat('yyyy-MM-dd').format(now), time: DateFormat('HH:mm').format(now), payMethod: 'CASH');
    await DbService.addSale(sale);
    await DbService.addCash(p.price.toDouble());
    setState(() { _previewCode = null; _previewProfile = null; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم طباعة الكارت وتسجيل البيع')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الشبكة - ميكروتيك')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('اعدادات الراوتر', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        TextField(controller: _ip, decoration: const InputDecoration(labelText: 'IP')),
        const SizedBox(height: 8),
        TextField(controller: _user, decoration: const InputDecoration(labelText: 'اليوزر')),
        const SizedBox(height: 8),
        TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'الباسورد')),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _save, child: const Text('حفظ'))),
        const SizedBox(height: 20),
        const Text('كروت الشحن', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...voucherProfiles.map((p) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            title: Text('كارت ${p.price} ج - ${p.quota}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            trailing: ElevatedButton(onPressed: () => _makePreview(p), child: const Text('انشاء')),
          ),
        )),
        if (_previewCode != null && _previewProfile != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold)),
            child: Column(children: [
              Text('كارت ${_previewProfile!.price} ج - ${_previewProfile!.quota}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(_previewCode!, style: const TextStyle(color: AppColors.goldLight, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 4)),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _printVoucher, icon: const Icon(Icons.print), label: const Text('طباعة'))),
            ]),
          ),
        ],
      ]),
    );
  }
}
