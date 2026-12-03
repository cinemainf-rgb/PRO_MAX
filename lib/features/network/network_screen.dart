import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/db_service.dart';
import '../../core/services/network_service.dart';
import '../../core/services/printer_service.dart';
import '../../data/models/sale.dart';
import '../../data/models/sale_item.dart';
import '../../data/models/voucher.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});
  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> {
  final _ip = TextEditingController();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _save = false;
  bool _loggedIn = false;
  final _printer = PrinterService();
  String? _previewCode;
  VoucherProfile? _previewProfile;

  @override
  void initState() {
    super.initState();
    _ip.text = DbService.mikrotikIp;
    _user.text = DbService.mikrotikUser;
    _pass.text = DbService.mikrotikPass;
    _save = DbService.mikrotikSave;
  }

  Future<void> _login() async {
    if (_ip.text.isEmpty || _user.text.isEmpty || _pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب IP واليوزر والباسورد')));
      return;
    }
    final ok = await NetworkService().testConnection(_ip.text.trim(), _user.text.trim(), _pass.text);
    if (!ok) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('البيانات غلط - مش قادر يدخل')));
      return;
    }
    await DbService.saveMikrotik(_ip.text.trim(), _user.text.trim(), _pass.text, _save);
    setState(() => _loggedIn = true);
    await NetworkService().autoStopExpired(ip: _ip.text.trim(), user: _user.text.trim(), pass: _pass.text);
    setState(() {});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم الدخول بنجاح')));
  }

  void _makePreview(VoucherProfile p) {
    if (!_loggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ادخل الأول')));
      return;
    }
    setState(() { _previewProfile = p; _previewCode = generateVoucherCode(); });
  }

  Future<void> _printVoucher() async {
    if (_previewCode == null || _previewProfile == null) return;
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd HH:mm').format(now);
    final p = _previewProfile!;
    final code = _previewCode!;
    final created = await NetworkService().createVoucherOnRouter(ip: _ip.text.trim(), user: _user.text.trim(), pass: _pass.text, code: code, profile: p);
    if (!created) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الراوتر رفض الكارت')));
      return;
    }
    try { await _printer.printVoucher(code: code, price: p.price, quota: p.quota, date: date); } catch (_) {}
    await DbService.addVoucher(Voucher(code: code, price: p.price, quota: p.quota, profileName: p.profileName, createdDate: now.toIso8601String(), durationDays: p.durationDays));
    final sale = Sale(id: now.millisecondsSinceEpoch.toString(), items: [SaleItem(productId: 'VOUCHER_${p.price}', name: 'كارت ${p.price} - $code', price: p.price.toDouble(), qty: 1)], total: p.price.toDouble(), date: DateFormat('yyyy-MM-dd').format(now), time: DateFormat('HH:mm').format(now), payMethod: 'CASH');
    await DbService.addSale(sale);
    await DbService.addCash(p.price.toDouble());
    setState(() { _previewCode = null; _previewProfile = null; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم انشاء الكارت في الراوتر والطباعة')));
  }

  Future<void> _deleteVoucher(Voucher v) async {
    final ok = await NetworkService().deleteVoucherFromRouter(ip: _ip.text.trim(), user: _user.text.trim(), pass: _pass.text, code: v.code);
    if (!ok) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('مش قادر يحذف من الراوتر')));
      return;
    }
    await DbService.deleteVoucher(v.code);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final vouchers = DbService.getVouchers();
    if (!_loggedIn) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(title: const Text('الشبكة - دخول')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('دخول الراوتر', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          TextField(controller: _ip, decoration: const InputDecoration(labelText: 'العنوان - IP')),
          const SizedBox(height: 8),
          TextField(controller: _user, decoration: const InputDecoration(labelText: 'اليوزر')),
          const SizedBox(height: 8),
          TextField(controller: _pass, obscureText: true, decoration: const InputDecoration(labelText: 'الباسورد')),
          const SizedBox(height: 8),
          Row(children: [Checkbox(value: _save, onChanged: (v) => setState(() => _save = v ?? false)), const Text('حفظ البيانات', style: TextStyle(color: Colors.white))]),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _login, child: const Text('دخول'))),
        ]),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الشبكة - كروت'), actions: [IconButton(icon: const Icon(Icons.logout), onPressed: () => setState(() => _loggedIn = false))]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('انشاء كارت', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ...voucherProfiles.map((p) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)), child: ListTile(title: Text('كارت ${p.price} ج - ${p.quota} - ${p.durationDays} يوم', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), trailing: ElevatedButton(onPressed: () => _makePreview(p), child: const Text('انشاء'))))),
        if (_previewCode != null && _previewProfile != null) ...[
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold)), child: Column(children: [Text('كارت ${_previewProfile!.price} ج - ${_previewProfile!.quota}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), const SizedBox(height: 12), Text(_previewCode!, style: const TextStyle(color: AppColors.goldLight, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 4)), const SizedBox(height: 12), SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _printVoucher, icon: const Icon(Icons.print), label: const Text('طباعة')))])),
        ],
        const SizedBox(height: 20),
        const Text('الكروت', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        if (vouchers.isEmpty) const Text('لا يوجد كروت', style: TextStyle(color: Colors.white54)),
        ...vouchers.map((v) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12)), child: ListTile(title: Text('${v.code} - ${v.price} ج', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text('${v.status == 'ACTIVE' ? 'شغال' : 'واقف'} - ${v.quota} - ${v.createdDate.substring(0, 10)}', style: const TextStyle(color: Colors.white54)), trailing: IconButton(icon: const Icon(Icons.delete, color: AppColors.error), onPressed: () => _deleteVoucher(v))))),
      ]),
    );
  }
}
