import 'dart:convert';
import 'dart:io';

import 'package:app_database/app_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:common/common.dart';
import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

import '../core/firebase/pos_firebase.dart';
import '../domain/laundry_cloud_service.dart';

@LazySingleton(as: LaundryCloudService)
class LaundryCloudServiceImpl implements LaundryCloudService {
  LaundryCloudServiceImpl(
    this._laundryDao,
    this._customerDao,
    this._firestore,
    this._auth,
  );

  final LaundryDao _laundryDao;
  final CustomerDao _customerDao;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Future<void> reserveRewards({
    required String saleId,
    required String customerId,
    required List<LaundryRewardRequest> rewards,
  }) {
    return _call('reserveLaundryRewards', {
      'saleId': saleId,
      'customerId': customerId,
      'rewards': [
        for (final reward in rewards)
          {'productId': reward.productId, 'quantity': reward.quantity},
      ],
    });
  }

  @override
  Future<void> releaseRewards(String saleId) {
    return _call('releaseLaundryRewards', {'saleId': saleId});
  }

  @override
  Future<void> reconcileSale(String saleId) {
    return _call('reconcileLaundrySale', {'saleId': saleId});
  }

  @override
  Future<void> pullAll() async {
    await pullServices();
    final customers = await _customerDao.listAll();
    for (final customer in customers) {
      await pullCards(customer.id);
    }
  }

  @override
  Future<void> pullServices() async {
    final snapshot = await _firestore.collection('laundry/default/services').get();
    await _laundryDao.replaceServices([
      for (final doc in snapshot.docs)
        LaundryServicesCompanion.insert(
          productId: doc.id,
          name: (doc.data()['name'] as String?)?.trim().isNotEmpty == true
              ? (doc.data()['name'] as String).trim()
              : doc.id,
          enabled: Value(doc.data()['enabled'] == true),
          goal: Value((doc.data()['goal'] as num?)?.toInt() ?? 10),
          rewardProductId: Value(
            (doc.data()['rewardProductId'] as String?)?.trim().isNotEmpty ==
                    true
                ? (doc.data()['rewardProductId'] as String).trim()
                : doc.id,
          ),
          rewardProductName: Value(
            (doc.data()['rewardProductName'] as String?)?.trim().isNotEmpty ==
                    true
                ? (doc.data()['rewardProductName'] as String).trim()
                : ((doc.data()['name'] as String?)?.trim().isNotEmpty == true
                      ? (doc.data()['name'] as String).trim()
                      : doc.id),
          ),
          rewardQuantity: Value(
            (doc.data()['rewardQuantity'] as num?)?.toInt() ?? 1,
          ),
          color: Value(
            doc.data()['color'] is String
                ? doc.data()['color'] as String
                : 'purple',
          ),
          updatedAt: Value(_readDate(doc.data()['updatedAt'])),
        ),
    ]);
  }

  @override
  Future<void> pullCards(String customerId) async {
    final snapshot = await _firestore
        .collection('laundry/default/members/$customerId/cards')
        .get();
    await _laundryDao.replaceCardsForCustomer(
      customerId: customerId,
      rows: [
        for (final doc in snapshot.docs)
          LaundryCardsCompanion.insert(
            customerId: customerId,
            productId: doc.id,
            name: (doc.data()['name'] as String?)?.trim().isNotEmpty == true
                ? (doc.data()['name'] as String).trim()
                : doc.id,
            balance: Value((doc.data()['balance'] as num?)?.toInt() ?? 0),
            updatedAt: Value(_readDate(doc.data()['updatedAt'])),
          ),
      ],
    );
  }

  Future<void> _call(String name, Map<String, Object?> data) async {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw const UnknownException(message: 'ต้องเข้าสู่ระบบก่อนใช้สิทธิ์ซักฟรี');
    }
    final token = await user.getIdToken();
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse(
          'https://asia-southeast1-${PosFirebase.projectId}.cloudfunctions.net/$name',
        ),
      );
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'data': data}));
      final response = await request.close();
      final body = await utf8.decodeStream(response);
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] is Map) {
        final error = decoded['error'] as Map;
        throw UnknownException(
          message: (error['message'] as String?) ?? 'ใช้สิทธิ์ซักฟรีไม่สำเร็จ',
        );
      }
      if (response.statusCode >= 400) {
        throw const UnknownException(message: 'ใช้สิทธิ์ซักฟรีไม่สำเร็จ');
      }
    } on SocketException {
      throw const UnknownException(
        message: 'ใช้สิทธิ์ซักฟรีได้เมื่อออนไลน์เท่านั้น',
      );
    } finally {
      client.close(force: true);
    }
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
