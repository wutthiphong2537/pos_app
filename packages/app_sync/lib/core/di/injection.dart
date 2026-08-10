import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage()
void initMicroPackage() {}

/// Exposes the Firebase SDK singletons to the DI graph.
///
/// Registered as lazy singletons — they are only created when first resolved,
/// so the graph stays safe even when Firebase is not configured yet
/// (see `FirebaseInitializer`). Nothing in the foundation resolves them until
/// image sync / Firestore sync is implemented.
@module
abstract class FirebaseModule {
  @lazySingleton
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  @lazySingleton
  FirebaseStorage get storage => FirebaseStorage.instance;

  @lazySingleton
  FirebaseAuth get auth => FirebaseAuth.instance;

  @lazySingleton
  Connectivity get connectivity => Connectivity();
}
