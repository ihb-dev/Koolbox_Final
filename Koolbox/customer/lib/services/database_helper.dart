import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:customer/app/models/cart_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class CartDatabaseHelper {
  static Database? cartDatabase;

  Future<Database> get database async {
    if (cartDatabase != null) return cartDatabase!;

    cartDatabase = await createDatabase();
    return cartDatabase!;
  }

  Future<Database> createDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = '${directory.path}/my_cart.db';
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE my_cart(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            productId TEXT,
            customerId TEXT,
            productName TEXT,
            vendorId TEXT,
            quantity INTEGER,
            itemPrice REAL,
            totalAmount REAL,
            addOns TEXT,
            variation TEXT,
            preparationTime TEXT,
            taxes TEXT
          )''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Add the new column 'preparationTime'
          await db.execute(
            "ALTER TABLE my_cart ADD COLUMN preparationTime TEXT",
          );
        }
        if (oldVersion < 3) {
          // Add the 'taxes' column (JSON-encoded list of TaxModel) for the
          // product-wise tax feature.
          await db.execute(
            "ALTER TABLE my_cart ADD COLUMN taxes TEXT",
          );
        }
      },
    );
  }

  Future<void> insertCartItem(CartModel cartModel) async {
    final db = await database;

    String addOnsJson =
        cartModel.addOns != null ? jsonEncode(cartModel.addOns) : '[]';
    String variationJson =
        cartModel.variation != null ? jsonEncode(cartModel.variation) : 'null';
    // Serialize taxes as a JSON array so the list survives a SQLite round-trip.
    String? taxesJson = cartModel.taxes != null
        ? jsonEncode(cartModel.taxes!.map((t) => t.toJson()).toList())
        : null;
    await db.insert(
        'my_cart',
        {
          'productId': cartModel.productId,
          'customerId': cartModel.customerId,
          'productName': cartModel.productName,
          'vendorId': cartModel.vendorId,
          'quantity': cartModel.quantity,
          'totalAmount': cartModel.totalAmount,
          'itemPrice': cartModel.itemPrice,
          'addOns': addOnsJson,
          'variation': variationJson,
          'preparationTime': cartModel.preparationTime,
          'taxes': taxesJson,
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<CartModel>> getAllCartItems(String customerId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db
        .query('my_cart', where: 'customerId = ?', whereArgs: [customerId]);
    return List.generate(maps.length, (i) {
      return CartModel.fromJson(maps[i]);
    });
  }

  Future<void> updateCartItem({
    required CartModel oldCart,
    required CartModel newCart,
  }) async {
    final db = await database;

    String oldAddonsJson =
        oldCart.addOns != null ? jsonEncode(oldCart.addOns) : '[]';
    String oldVariationJson =
        oldCart.variation != null ? jsonEncode(oldCart.variation) : 'null';

    String newAddonsJson =
        newCart.addOns != null ? jsonEncode(newCart.addOns) : '[]';
    String newVariationJson =
        newCart.variation != null ? jsonEncode(newCart.variation) : 'null';

    String? newTaxesJson = newCart.taxes != null
        ? jsonEncode(newCart.taxes!.map((t) => t.toJson()).toList())
        : null;
    await db.update(
      'my_cart',
      {
        'quantity': newCart.quantity,
        'totalAmount': newCart.totalAmount,
        'itemPrice': newCart.itemPrice,
        'addOns': newAddonsJson,
        'variation': newVariationJson,
        'preparationTime': newCart.preparationTime,
        'taxes': newTaxesJson,
      },
      where: 'productId = ? AND variation = ? AND addOns = ?',
      whereArgs: [
        oldCart.productId,
        oldVariationJson,
        oldAddonsJson,
      ],
    );
  }

  Future<int> deleteCartItem(int id) async {
    final db = await database;
    return await db.delete('my_cart', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteCartItemByProductId(
      String productId, String variationJson, String addOnsJson) async {
    final db = await database;
    await db.delete(
      'my_cart',
      where: 'productId = ? AND variation = ? AND addOns = ?',
      whereArgs: [productId, variationJson, addOnsJson],
    );
  }

  Future<bool> isItemInCart(
      String productId, String? variationJson, String addOnsJson) async {
    final db = await database;

    var result = await db.query(
      'my_cart',
      where: 'productId = ? AND variation = ? AND addOns = ?',
      whereArgs: [productId, variationJson, addOnsJson],
    );

    return result.isNotEmpty;
  }

  Future<bool> isSameRestaurant(String vendorId) async {
    final db = await database;
    List<Map<String, dynamic>> cartItems =
        await db.rawQuery('SELECT vendorId FROM my_cart');

    if (cartItems.isEmpty) {
      return true;
    }

    for (var item in cartItems) {
      if (item['vendorId'] != vendorId) {
        return false;
      }
    }
    return true;
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('my_cart');
  }
}
