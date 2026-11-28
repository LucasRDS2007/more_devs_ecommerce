import 'package:more_devs_ecommerce/features/home/models/category_models.dart';
import 'package:more_devs_ecommerce/features/home/models/product_models.dart';
import 'package:more_devs_ecommerce/shared/network/http_client.dart';
import 'package:more_devs_ecommerce/shared/network/http_client_exception.dart';
import 'package:more_devs_ecommerce/shared/services/firestore/firestore_service.dart';

class HomeService {
  HomeService({IFirestoreService? firestoreService})
      : firestoreService = firestoreService ?? FirestoreService();

  HttpClient httpClient = HttpClient();

  /// Depende da abstração (DIP); a implementação concreta pode ser trocada
  /// em testes via construtor.
  final IFirestoreService firestoreService;

  static const _categoriesCollection = 'categories';

  Future<List<Category>> getCategory() async {
    try {
      return await firestoreService.read<Category>(
        collection: _categoriesCollection,
        fromMap: Category.fromMap,
      );
    } catch (error, stackTrace) {
      // ignore: avoid_print
      print('getCategory falhou: $error');
      print(stackTrace);
      throw Exception('Não foi possivel carregar as categorias');
    }
  }

  Future<List<Product>> getProduct() async {
    try {
      final response = await httpClient.get('/products');

      return (response['data'] as List)
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } on HttpClientException catch (error) {
      final body = error.responseData;
      if (body is Map) {
        final message = body['message']?.toString();

        if (message != null && message.isNotEmpty) {
          throw Exception(message);
        }
      }

      if (error.statusCode != null) {
        throw Exception('Não foi possivel carregar os produtos');
      }
      throw Exception(
        'Nao foi possivel conectar ao servidor. Tente novamente.',
      );
    }
  }

  Future<List<Product>> getProductsByCategory({
    required String categoryId,
    String? sort,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'categoryId': categoryId,
        if (sort != null && sort.trim().isNotEmpty) 'sort': sort.trim(),
      };

      final response = await httpClient.get(
        '/products',
        queryParameters: queryParameters,
      );

      return (response['data'] as List)
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } on HttpClientException catch (error) {
      final body = error.responseData;
      if (body is Map) {
        final message = body['message']?.toString();

        if (message != null && message.isNotEmpty) {
          throw Exception(message);
        }
      }

      if (error.statusCode != null) {
        throw Exception('Não foi possivel carregar os produtos');
      }
      throw Exception(
        'Nao foi possivel conectar ao servidor. Tente novamente.',
      );
    }
  }
}
