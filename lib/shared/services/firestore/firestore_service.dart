import 'package:cloud_firestore/cloud_firestore.dart';

/// Converte os dados crus de um documento do Firestore em um modelo `T`.
///
/// Recebe o `id` do documento separado do [data] porque no Firestore o id
/// não faz parte do corpo do documento.
typedef FromFirestore<T> = T Function(String id, Map<String, dynamic> data);

/// Abstração do acesso ao Firestore (Dependency Inversion Principle).
///
/// Quem consome (ex.: `HomeService`) depende desta interface, nunca da
/// implementação concreta — o que facilita testes e troca de backend.
abstract interface class IFirestoreService {
  /// Cria um documento em [collection]. Se [id] for informado, usa-o como id
  /// do documento; caso contrário o Firestore gera um. Retorna o id final.
  Future<String> create({
    required String collection,
    required Map<String, dynamic> data,
    String? id,
  });

  /// Lê todos os documentos de [collection] e os mapeia para `T`.
  Future<List<T>> read<T>({
    required String collection,
    required FromFirestore<T> fromMap,
  });

  /// Lê um único documento de [collection] pelo [id].
  /// Retorna `null` caso o documento não exista.
  Future<T?> readById<T>({
    required String collection,
    required String id,
    required FromFirestore<T> fromMap,
  });
}

/// Serviço "coringa" de acesso ao Cloud Firestore.
///
/// Responsabilidade única (SRP): executar operações de CRUD genéricas no
/// Firestore. Não conhece regras de negócio nem modelos específicos —
/// a (de)serialização é injetada via [FromFirestore] / `Map<String, dynamic>`,
/// o que mantém a classe fechada para modificação e aberta para extensão (OCP).
class FirestoreService implements IFirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<String> create({
    required String collection,
    required Map<String, dynamic> data,
    String? id,
  }) async {
    final ref = _firestore.collection(collection);

    if (id != null) {
      await ref.doc(id).set(data);
      return id;
    }

    final doc = await ref.add(data);
    return doc.id;
  }

  @override
  Future<List<T>> read<T>({
    required String collection,
    required FromFirestore<T> fromMap,
  }) async {
    final snapshot = await _firestore.collection(collection).get();

    return snapshot.docs
        .map((doc) => fromMap(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<T?> readById<T>({
    required String collection,
    required String id,
    required FromFirestore<T> fromMap,
  }) async {
    final doc = await _firestore.collection(collection).doc(id).get();

    if (!doc.exists) return null;

    return fromMap(doc.id, doc.data()!);
  }
}
