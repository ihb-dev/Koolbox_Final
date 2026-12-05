import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';

/// AI generation remains disabled until it is implemented through a trusted
/// server-side integration. Never send provider credentials from this client.
class ApiServices {
  Future<String> generateFullProductData(
    String productName,
    List<CategoryModel> categoryList,
    List<SubCategoryModel> subCategoryList,
  ) async {
    throw StateError(
      'AI generation is disabled until a trusted server integration is configured.',
    );
  }
}
