import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'db_service.dart';

class VoucherProfile {
  final int price;
  final String quota;
  final String profileName;
  const VoucherProfile(this.price, this.quota, this.profileName);
}

const List<VoucherProfile> voucherProfiles = [
  VoucherProfile(20, '2 GB', '20'),
  VoucherProfile(50, '8 GB', '50'),
  VoucherProfile(100, '20 GB', '100'),
  VoucherProfile(200, '45 GB', '200'),
];

String generateVoucherCode() {
  final r = Random();
  return List.generate(7, (_) => r.nextInt(10).toString()).join();
}

class NetworkService {
  Future<bool> createVoucherOnRouter({required String code, required String profileName}) async {
    try {
      final socket = await Socket.connect(DbService.mikrotikIp, 8728, timeout: const Duration(seconds: 5));
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getActiveUsers() async => [];
}
