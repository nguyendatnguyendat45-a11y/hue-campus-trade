import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/controllers/auth_controller.dart';
import '../../product/models/product.dart';

class CartEntry {
  final String productId;
  final int quantity;
  final bool selected;

  const CartEntry({
    required this.productId,
    this.quantity = 1,
    this.selected = true,
  });

  CartEntry copyWith({
    int? quantity,
    bool? selected,
  }) {
    return CartEntry(
      productId: productId,
      quantity: quantity ?? this.quantity,
      selected: selected ?? this.selected,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'quantity': quantity,
        'selected': selected,
      };

  factory CartEntry.fromJson(Map<String, dynamic> json) {
    final qty = (json['quantity'] as num?)?.toInt() ?? 1;
    return CartEntry(
      productId: json['productId']?.toString() ?? '',
      quantity: qty < 1 ? 1 : qty,
      selected: json['selected'] as bool? ?? true,
    );
  }
}

class CartProductItem {
  final CartEntry entry;
  final ProductModel product;

  const CartProductItem({
    required this.entry,
    required this.product,
  });

  double get subtotal => product.isFree ? 0 : product.price * entry.quantity;
}

class CartItemsNotifier extends Notifier<List<CartEntry>> {
  String _storageKey(String? userId) =>
      'camerahub_cart_${userId ?? 'guest'}';

  @override
  List<CartEntry> build() {
    final userId = ref.watch(currentUserIdProvider);
    Future.microtask(() => _load(userId));
    return const [];
  }

  Future<void> _load(String? userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey(userId));
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      if (ref.read(currentUserIdProvider) != userId) return;

      final items = decoded
          .whereType<Map<String, dynamic>>()
          .map(CartEntry.fromJson)
          .where((e) => e.productId.isNotEmpty)
          .toList();
      state = items;
    } catch (_) {}
  }

  Future<void> _persist(List<CartEntry> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = ref.read(currentUserIdProvider);
      final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey(userId), encoded);
    } catch (_) {}
  }

  Future<void> addItem(String productId, {int quantity = 1}) async {
    final current = List<CartEntry>.from(state);
    final index = current.indexWhere((e) => e.productId == productId);
    if (index >= 0) {
      final existing = current[index];
      current[index] = existing.copyWith(
        quantity: (existing.quantity + quantity).clamp(1, 99),
        selected: true,
      );
    } else {
      current.insert(
        0,
        CartEntry(
          productId: productId,
          quantity: quantity.clamp(1, 99),
          selected: true,
        ),
      );
    }
    state = current;
    await _persist(current);
  }

  Future<void> setQuantity(String productId, int quantity) async {
    final clamped = quantity.clamp(1, 99);
    final current = state
        .map((e) => e.productId == productId ? e.copyWith(quantity: clamped) : e)
        .toList();
    state = current;
    await _persist(current);
  }

  Future<void> toggleSelected(String productId) async {
    final current = state
        .map(
          (e) =>
              e.productId == productId ? e.copyWith(selected: !e.selected) : e,
        )
        .toList();
    state = current;
    await _persist(current);
  }

  Future<void> setAllSelected(bool selected) async {
    final current = state.map((e) => e.copyWith(selected: selected)).toList();
    state = current;
    await _persist(current);
  }

  Future<void> removeItem(String productId) async {
    final current = state.where((e) => e.productId != productId).toList();
    state = current;
    await _persist(current);
  }

  Future<void> removeItems(Iterable<String> productIds) async {
    final ids = productIds.toSet();
    final current = state.where((e) => !ids.contains(e.productId)).toList();
    state = current;
    await _persist(current);
  }
}

final cartItemsProvider =
    NotifierProvider<CartItemsNotifier, List<CartEntry>>(CartItemsNotifier.new);

final cartCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartItemsProvider);
  return items.fold<int>(0, (sum, item) => sum + item.quantity);
});

final cartProductsProvider =
    FutureProvider<List<CartProductItem>>((ref) async {
  final entries = ref.watch(cartItemsProvider);
  if (entries.isEmpty) return [];

  final ids = entries.map((e) => e.productId).toList();
  final client = ref.watch(supabaseClientProvider);
  final response = await client
      .from('products')
      .select('*, profiles:product_seller(*)')
      .inFilter('id', ids);

  final productMap = <String, ProductModel>{};
  for (final raw in (response as List)) {
    final product = ProductModel.fromJson(raw as Map<String, dynamic>);
    productMap[product.id] = product;
  }

  return entries
      .where((entry) => productMap.containsKey(entry.productId))
      .map(
        (entry) => CartProductItem(
          entry: entry,
          product: productMap[entry.productId]!,
        ),
      )
      .toList();
});
