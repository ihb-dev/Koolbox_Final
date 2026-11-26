import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:admin_panel/app/constant/constants.dart';
import 'package:admin_panel/app/models/addons_model.dart';
import 'package:admin_panel/app/models/category_model.dart';
import 'package:admin_panel/app/models/product_model.dart';
import 'package:admin_panel/app/models/sub_category_model.dart';
import 'package:admin_panel/app/models/variation_model.dart';
import 'package:archive/archive.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:web/web.dart' as web;
import 'package:xml/xml.dart';

class ExcelImportUtils {
  static const List<String> headers = [
    'productName',
    'description',
    'price',
    'foodType',
    'categoryName',
    'subCategoryName',
    'maxQuantity',
    'preparationTime',
    'itemTag',
    'discount',
    'discountType',
    'inStock',
    'productImage',
    'addons',
    'variations',
  ];

  static const Set<String> requiredHeaders = {
    'productName',
    'description',
    'price',
    'foodType',
    'categoryName',
    'subCategoryName',
    'maxQuantity',
    'preparationTime',
    'itemTag',
    'productImage',
  };

  static const List<String> foodTypes = ['Veg', 'Non veg', 'Both'];
  static const List<String> discountTypes = ['Fixed', 'Percentage'];

  /// Format rules shown in the downloaded Excel AND in the Notes dialog on
  /// the Admin Products screen. Keep both consumers in sync by reading from
  /// here — don't duplicate the strings.
  static List<String> get templateNotes => [
        'Required: ${requiredHeaders.join(", ")}',
        'foodType must be one of: ${foodTypes.join(" / ")}',
        'discountType (only if discount > 0): ${discountTypes.join(" / ")}',
        'inStock accepts: Yes / No / true / false (defaults to Yes)',
        'categoryName and subCategoryName must match existing records (sub must belong to category).',
        'itemTag must match an existing tag.',
        'addons format: name:price:inStock|name:price:inStock',
        'variations format: varName:option=price,option=price|varName:option=price',
        'productImage must be a publicly reachable URL.',
      ];

  static void downloadDemoExcel() {
    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = 'Admin_Products';

    final headerStyle = workbook.styles.add('headerStyle');
    headerStyle.bold = true;
    headerStyle.hAlign = xlsio.HAlignType.center;
    headerStyle.vAlign = xlsio.VAlignType.center;
    headerStyle.backColor = '#F1F5F9';

    for (var i = 0; i < headers.length; i++) {
      final cell = sheet.getRangeByIndex(1, i + 1);
      cell.setText(headers[i]);
      cell.cellStyle = headerStyle;
    }

    final sample = <String, String>{
      'productName': 'Margherita Pizza',
      'description': 'Classic pizza with tomato, mozzarella and basil.',
      'price': '299',
      'foodType': 'Veg',
      'categoryName': 'Pizza',
      'subCategoryName': 'Classic',
      'maxQuantity': '10',
      'preparationTime': '20',
      'itemTag': 'Popular',
      'discount': '10',
      'discountType': 'Percentage',
      'inStock': 'Yes',
      'productImage': 'https://example.com/images/margherita.jpg',
      'addons': 'Extra Cheese:30:Yes|Olives:20:Yes',
      'variations': 'Size:Small=199,Medium=299,Large=399|Crust:Thin=0,Thick=30',
    };
    for (var i = 0; i < headers.length; i++) {
      sheet.getRangeByIndex(2, i + 1).setText(sample[headers[i]] ?? '');
    }

    final notesRow = 4;
    sheet.getRangeByIndex(notesRow, 1).setText('Notes:');
    sheet.getRangeByIndex(notesRow, 1).cellStyle = headerStyle;
    final notes = templateNotes;
    for (var i = 0; i < notes.length; i++) {
      sheet.getRangeByIndex(notesRow + 1 + i, 1).setText(notes[i]);
    }

    for (var i = 1; i <= headers.length; i++) {
      sheet.autoFitColumn(i);
    }

    final bytes = workbook.saveAsStream();
    workbook.dispose();

    _triggerDownload(Uint8List.fromList(bytes), 'admin_products_template.xlsx');
  }

  static void _triggerDownload(Uint8List bytes, String fileName) {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = fileName;
    anchor.click();
    web.URL.revokeObjectURL(url);
  }

  static ExcelParseResult parseProductExcel({
    required Uint8List bytes,
    required List<CategoryModel> categories,
    required List<SubCategoryModel> subCategories,
    required List<String> tags,
  }) {
    final errors = <String>[];
    final products = <ProductModel>[];

    List<List<String>> rows;
    try {
      rows = _readXlsxRows(bytes);
    } catch (e) {
      return ExcelParseResult(products: [], errors: ['Unable to read the Excel file. Make sure it is a valid .xlsx file.']);
    }

    if (rows.length < 2) {
      return ExcelParseResult(products: [], errors: ['The sheet has no data rows. Add at least one product row below the header.']);
    }

    final actualHeaders = rows.first.map((c) => c.trim()).toList();
    final headerIndex = <String, int>{};
    for (var i = 0; i < actualHeaders.length; i++) {
      if (actualHeaders[i].isNotEmpty) headerIndex[actualHeaders[i]] = i;
    }

    final missing = headers.where((h) => !headerIndex.containsKey(h)).toList();
    if (missing.isNotEmpty) {
      errors.add('Missing required column(s) in header row: ${missing.join(", ")}. Please fix the template and re-upload.');
      return ExcelParseResult(products: [], errors: errors);
    }

    for (var r = 1; r < rows.length; r++) {
      final row = rows[r];
      final rowNum = r + 1;

      String cell(String name) {
        final idx = headerIndex[name];
        if (idx == null || idx >= row.length) return '';
        return row[idx].trim();
      }

      final isEmptyRow = headers.every((h) => cell(h).isEmpty);
      if (isEmptyRow) continue;

      final rowErrors = <String>[];

      final productName = cell('productName');
      final description = cell('description');
      final priceStr = cell('price');
      final foodType = cell('foodType');
      final categoryName = cell('categoryName');
      final subCategoryName = cell('subCategoryName');
      final maxQuantity = cell('maxQuantity');
      final prepTime = cell('preparationTime');
      final itemTag = cell('itemTag');
      final discountStr = cell('discount');
      final discountType = cell('discountType');
      final inStockStr = cell('inStock');
      final productImage = cell('productImage');
      final addonsStr = cell('addons');
      final variationsStr = cell('variations');

      for (final h in requiredHeaders) {
        if (cell(h).isEmpty) rowErrors.add('"$h" is required');
      }

      final price = double.tryParse(priceStr);
      if (priceStr.isNotEmpty && (price == null || price <= 0)) {
        rowErrors.add('"price" must be a number greater than 0');
      }

      final maxQty = _toInt(maxQuantity);
      if (maxQuantity.isNotEmpty && (maxQty == null || maxQty <= 0)) {
        rowErrors.add('"maxQuantity" must be a positive integer');
      }
      final prep = _toInt(prepTime);
      if (prepTime.isNotEmpty && (prep == null || prep <= 0)) {
        rowErrors.add('"preparationTime" must be a positive integer (minutes)');
      }

      if (foodType.isNotEmpty && !foodTypes.contains(foodType)) {
        rowErrors.add('"foodType" must be one of: ${foodTypes.join(", ")}');
      }

      double discount = 0;
      if (discountStr.isNotEmpty) {
        final d = double.tryParse(discountStr);
        if (d == null || d < 0) {
          rowErrors.add('"discount" must be a non-negative number');
        } else {
          discount = d;
          if (discount > 0) {
            if (discountType.isEmpty) {
              rowErrors.add('"discountType" is required when discount > 0');
            } else if (!discountTypes.contains(discountType)) {
              rowErrors.add('"discountType" must be one of: ${discountTypes.join(", ")}');
            } else if (price != null) {
              if (discountType == 'Fixed' && discount >= price) {
                rowErrors.add('"discount" (Fixed) must be less than price');
              } else if (discountType == 'Percentage' && discount >= 100) {
                rowErrors.add('"discount" (Percentage) must be less than 100');
              }
            }
          }
        }
      }

      final inStock = _parseBool(inStockStr, defaultValue: true);
      if (inStockStr.isNotEmpty && inStock == null) {
        rowErrors.add('"inStock" must be Yes / No / true / false');
      }

      if (productImage.isNotEmpty && !_isValidUrl(productImage)) {
        rowErrors.add('"productImage" must be a valid http/https URL');
      }

      CategoryModel? category;
      if (categoryName.isNotEmpty) {
        final matches = categories.where((c) => (c.categoryName ?? '').toLowerCase() == categoryName.toLowerCase()).toList();
        if (matches.isEmpty) {
          rowErrors.add('"categoryName" "$categoryName" does not exist');
        } else {
          category = matches.first;
        }
      }

      SubCategoryModel? subCategory;
      if (subCategoryName.isNotEmpty) {
        final matches = subCategories.where((s) => (s.subCategoryName ?? '').toLowerCase() == subCategoryName.toLowerCase()).toList();
        if (matches.isEmpty) {
          rowErrors.add('"subCategoryName" "$subCategoryName" does not exist');
        } else if (category != null) {
          final underCat = matches.where((s) => s.categoryId == category!.id).toList();
          if (underCat.isEmpty) {
            rowErrors.add('"subCategoryName" "$subCategoryName" does not belong to category "$categoryName"');
          } else {
            subCategory = underCat.first;
          }
        } else {
          subCategory = matches.first;
        }
      }

      if (itemTag.isNotEmpty && !tags.map((t) => t.toLowerCase()).contains(itemTag.toLowerCase())) {
        rowErrors.add('"itemTag" "$itemTag" does not exist');
      }

      List<AddonsModel> addonsList = [];
      if (addonsStr.isNotEmpty) {
        try {
          addonsList = _parseAddons(addonsStr);
        } catch (e) {
          rowErrors.add('"addons" format is invalid: ${e.toString()}');
        }
      }

      List<VariationModel> variationList = [];
      if (variationsStr.isNotEmpty) {
        try {
          variationList = _parseVariations(variationsStr);
        } catch (e) {
          rowErrors.add('"variations" format is invalid: ${e.toString()}');
        }
      }

      if (rowErrors.isNotEmpty) {
        errors.add('Row $rowNum: ${rowErrors.join("; ")}');
        continue;
      }

      final product = ProductModel(
        id: Constant.getUuid(),
        productName: productName,
        description: description,
        price: _normalizeNumber(priceStr),
        foodType: foodType,
        categoryId: category!.id,
        categoryModel: category,
        subCategoryId: subCategory!.id,
        subCategoryModel: subCategory,
        maxQuantity: maxQty?.toString() ?? maxQuantity,
        preparationTime: prep?.toString() ?? prepTime,
        itemTag: itemTag,
        discount: discountStr.isEmpty ? '0' : _normalizeNumber(discountStr),
        discountType: discount > 0 ? discountType : '',
        inStock: inStock ?? true,
        productImage: productImage,
        addonsList: addonsList,
        variationList: variationList,
        likedUser: [],
        reviewSum: '0.0',
        reviewCount: '0.0',
        searchKeywords: Constant.generateKeywords(productName),
        createAt: Timestamp.now(),
      );
      products.add(product);
    }

    return ExcelParseResult(products: products, errors: errors);
  }

  /// Minimal xlsx reader: unzips the workbook, walks the first worksheet's
  /// sheetData, resolving shared-string references. Returns rows of raw
  /// string cell values, preserving column index (empty cells become "").
  static List<List<String>> _readXlsxRows(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);

    String? readFile(String path) {
      for (final f in archive.files) {
        if (f.name == path && f.isFile) {
          return utf8.decode(f.content as List<int>);
        }
      }
      return null;
    }

    final sharedStrings = <String>[];
    final sharedStringsXml = readFile('xl/sharedStrings.xml');
    if (sharedStringsXml != null) {
      final doc = XmlDocument.parse(sharedStringsXml);
      for (final si in doc.findAllElements('si')) {
        final buf = StringBuffer();
        for (final t in si.findAllElements('t')) {
          buf.write(t.innerText);
        }
        sharedStrings.add(buf.toString());
      }
    }

    final sheetXml = readFile('xl/worksheets/sheet1.xml');
    if (sheetXml == null) throw 'Sheet not found';

    final doc = XmlDocument.parse(sheetXml);
    final rows = <List<String>>[];

    for (final row in doc.findAllElements('row')) {
      final cells = <String>[];
      var nextCol = 0;
      for (final c in row.findElements('c')) {
        final ref = c.getAttribute('r') ?? '';
        final colIdx = _colIndexFromRef(ref);
        while (cells.length < colIdx) {
          cells.add('');
        }
        final t = c.getAttribute('t');
        String value = '';
        if (t == 's') {
          final v = c.findElements('v').firstOrNull?.innerText ?? '';
          final idx = int.tryParse(v);
          if (idx != null && idx >= 0 && idx < sharedStrings.length) {
            value = sharedStrings[idx];
          }
        } else if (t == 'inlineStr') {
          final is_ = c.findElements('is').firstOrNull;
          if (is_ != null) {
            final buf = StringBuffer();
            for (final tn in is_.findAllElements('t')) {
              buf.write(tn.innerText);
            }
            value = buf.toString();
          }
        } else if (t == 'b') {
          final v = c.findElements('v').firstOrNull?.innerText ?? '';
          value = v == '1' ? 'true' : 'false';
        } else {
          value = c.findElements('v').firstOrNull?.innerText ?? '';
        }
        cells.add(value);
        nextCol = colIdx + 1;
      }
      // Trailing empty columns don't matter — parser tolerates short rows.
      rows.add(cells);
      // ignore unused nextCol — exists so analyzer sees the assignment pattern
      assert(nextCol >= 0);
    }

    return rows;
  }

  /// "A1" -> 0, "B1" -> 1, "AA1" -> 26.
  static int _colIndexFromRef(String ref) {
    var i = 0;
    var col = 0;
    while (i < ref.length) {
      final ch = ref.codeUnitAt(i);
      if (ch >= 0x41 && ch <= 0x5A) {
        col = col * 26 + (ch - 0x40);
        i++;
      } else {
        break;
      }
    }
    return col > 0 ? col - 1 : 0;
  }

  /// Strips trailing ".0" so "299.0" → "299" (Excel cells often read as doubles).
  static String _normalizeNumber(String v) {
    final d = double.tryParse(v);
    if (d == null) return v;
    if (d == d.truncateToDouble()) return d.toInt().toString();
    return v;
  }

  /// Accepts "10", "10.0" (Excel frequently emits doubles for integer cells).
  static int? _toInt(String v) {
    if (v.isEmpty) return null;
    final asInt = int.tryParse(v);
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(v);
    if (asDouble != null && asDouble == asDouble.truncateToDouble()) {
      return asDouble.toInt();
    }
    return null;
  }

  static bool? _parseBool(String v, {required bool defaultValue}) {
    if (v.isEmpty) return defaultValue;
    final lower = v.toLowerCase();
    if (['yes', 'y', 'true', '1'].contains(lower)) return true;
    if (['no', 'n', 'false', '0'].contains(lower)) return false;
    return null;
  }

  static bool _isValidUrl(String v) {
    final uri = Uri.tryParse(v);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
  }

  static List<AddonsModel> _parseAddons(String raw) {
    final result = <AddonsModel>[];
    final entries = raw.split('|');
    for (final entry in entries) {
      final trimmed = entry.trim();
      if (trimmed.isEmpty) continue;
      final parts = trimmed.split(':');
      if (parts.length < 2) {
        throw 'each addon must be "name:price" or "name:price:inStock" (got "$trimmed")';
      }
      final name = parts[0].trim();
      final price = parts[1].trim();
      if (name.isEmpty || price.isEmpty) {
        throw 'addon name and price cannot be empty (got "$trimmed")';
      }
      if (double.tryParse(price) == null) {
        throw 'addon price must be a number (got "$price")';
      }
      bool inStock = true;
      if (parts.length >= 3) {
        final p = _parseBool(parts[2].trim(), defaultValue: true);
        if (p == null) throw 'addon inStock must be Yes/No/true/false (got "${parts[2]}")';
        inStock = p;
      }
      result.add(AddonsModel(name: name, price: _normalizeNumber(price), inStock: inStock));
    }
    return result;
  }

  static List<VariationModel> _parseVariations(String raw) {
    final result = <VariationModel>[];
    final entries = raw.split('|');
    for (final entry in entries) {
      final trimmed = entry.trim();
      if (trimmed.isEmpty) continue;
      final colonIdx = trimmed.indexOf(':');
      if (colonIdx <= 0) {
        throw 'each variation must be "varName:opt=price,opt=price" (got "$trimmed")';
      }
      final varName = trimmed.substring(0, colonIdx).trim();
      final optionsStr = trimmed.substring(colonIdx + 1).trim();
      if (varName.isEmpty || optionsStr.isEmpty) {
        throw 'variation name and options cannot be empty (got "$trimmed")';
      }
      final options = <OptionModel>[];
      for (final opt in optionsStr.split(',')) {
        final o = opt.trim();
        if (o.isEmpty) continue;
        final eq = o.indexOf('=');
        if (eq <= 0) {
          throw 'variation option must be "name=price" (got "$o")';
        }
        final oName = o.substring(0, eq).trim();
        final oPrice = o.substring(eq + 1).trim();
        if (oName.isEmpty || oPrice.isEmpty) {
          throw 'option name and price cannot be empty (got "$o")';
        }
        if (double.tryParse(oPrice) == null) {
          throw 'option price must be a number (got "$oPrice")';
        }
        options.add(OptionModel(name: oName, price: _normalizeNumber(oPrice)));
      }
      if (options.isEmpty) {
        throw 'variation "$varName" must have at least one option';
      }
      result.add(VariationModel(name: varName, inStock: true, optionList: options));
    }
    return result;
  }
}

class ExcelParseResult {
  final List<ProductModel> products;
  final List<String> errors;

  ExcelParseResult({required this.products, required this.errors});
}
