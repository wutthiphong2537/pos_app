import 'package:app_config/app_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

@LazySingleton()
class MemberRemoteDataSource {
  MemberRemoteDataSource(this._firestore, this._appConfig);

  final FirebaseFirestore _firestore;
  final AppConfig _appConfig;

  String get _storeDoc => 'stores/${_appConfig.storeId}';

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> salesForCustomer(
    String customerId,
  ) async {
    final snapshot = await _firestore
        .collection('$_storeDoc/sales')
        .where('customerId', isEqualTo: customerId)
        .get();
    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> ledgerForCustomer(
    String customerId,
  ) async {
    final snapshot = await _firestore
        .collection('$_storeDoc/customer_point_ledger')
        .where('customerId', isEqualTo: customerId)
        .get();
    return snapshot.docs;
  }
}
