import 'package:flutter/material.dart';
import 'package:shopping_app/models/cart_store.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _promo = "";
  bool _promoApplied = false;
  double _discount = 0.0;
  double _shipping = 0.0;
  final double _freeShippingThreshold = 100.0; // free shipping above this

  @override
  Widget build(BuildContext context) {
    final cart = CartStore.items;

    final List<Color> colorChoices = [
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.brown,
    ];
    final List<String> colorNames = ['Black', 'Red', 'Blue', 'Green', 'Brown'];

    double subtotal = 0;
    for (var item in cart) {
      final dynamic p = item["price"];
      final double price = (p is num)
          ? p.toDouble()
          : double.tryParse(p?.toString().replaceAll("€", "").trim() ?? "") ??
                0.0;
      subtotal += price * (item["qty"] ?? 1);
    }
    // simple shipping rule & totals
    _shipping = subtotal >= _freeShippingThreshold || cart.isEmpty ? 0.0 : 6.99;
    final double totalPrice = (subtotal - _discount + _shipping).clamp(
      0,
      double.infinity,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "My Bag",
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white,
      ),
      body: cart.isEmpty
          ? const Center(child: Text("Your bag is empty"))
          : Column(
              children: [
                // Section title
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Your Items",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        "${cart.length} items",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                // Free shipping banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: Builder(
                      builder: (_) {
                        final remaining = (_freeShippingThreshold - subtotal)
                            .clamp(0, double.infinity);
                        return Text(
                          remaining == 0
                              ? "🎉 You’re eligible for FREE shipping"
                              : "Add €${remaining.toStringAsFixed(2)} more for FREE shipping",
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Dismissible(
                        key: ValueKey(
                          (item["id"] ?? "${item["name"]}_$index").toString(),
                        ),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          color: Colors.red.shade400,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          final removed = Map<String, dynamic>.from(item);
                          setState(() {
                            cart.removeAt(index);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Item removed'),
                              action: SnackBarAction(
                                label: 'UNDO',
                                onPressed: () {
                                  setState(() {
                                    cart.insert(index, removed);
                                  });
                                },
                              ),
                            ),
                          );
                        },
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CartItemDetails(item: item),
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      (item["image"] ?? "").toString(),
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                      alignment: Alignment.topCenter,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image_not_supported),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (item["name"] ?? "").toString(),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "€${(item["price"] ?? 0).toString()}",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Builder(
                                              builder: (_) {
                                                final dynamic p = item["price"];
                                                final double price = (p is num)
                                                    ? p.toDouble()
                                                    : double.tryParse(
                                                            p
                                                                    ?.toString()
                                                                    .replaceAll(
                                                                      "€",
                                                                      "",
                                                                    )
                                                                    .trim() ??
                                                                "",
                                                          ) ??
                                                          0.0;
                                                final int q =
                                                    (item["qty"] ?? 1) as int;
                                                final double lineTotal =
                                                    price * q;
                                                return Text(
                                                  "€${price.toStringAsFixed(2)} × $q = €${lineTotal.toStringAsFixed(2)}",
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.black54,
                                                  ),
                                                );
                                              },
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.green.shade50,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: Colors.green.shade200,
                                                ),
                                              ),
                                              child: const Text(
                                                "In stock",
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.green,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (item.containsKey("size") ||
                                            item.containsKey("colorIndex"))
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 6.0,
                                            ),
                                            child: Row(
                                              children: [
                                                if (item["size"] != null)
                                                  Text(
                                                    "Size: ${item["size"]}",
                                                    style: const TextStyle(
                                                      color: Colors.black45,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                if (item["size"] != null &&
                                                    item["colorIndex"] != null)
                                                  const SizedBox(width: 10),
                                                if (item["colorIndex"] != null)
                                                  Row(
                                                    children: [
                                                      Container(
                                                        width: 14,
                                                        height: 14,
                                                        decoration: BoxDecoration(
                                                          color:
                                                              colorChoices[(item["colorIndex"]
                                                                      as int)
                                                                  .clamp(
                                                                    0,
                                                                    colorChoices
                                                                            .length -
                                                                        1,
                                                                  )],
                                                          shape:
                                                              BoxShape.circle,
                                                          border: Border.all(
                                                            color:
                                                                Colors.black26,
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 6),
                                                      Text(
                                                        colorNames[(item["colorIndex"]
                                                                as int)
                                                            .clamp(
                                                              0,
                                                              colorNames
                                                                      .length -
                                                                  1,
                                                            )],
                                                        style: const TextStyle(
                                                          color: Colors.black45,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            item["qty"] =
                                                ((item["qty"] ?? 1) as int) + 1;
                                          });
                                        },
                                      ),
                                      Text("${item["qty"] ?? 1}"),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            final int q =
                                                (item["qty"] ?? 1) as int;
                                            if (q > 1) {
                                              item["qty"] = q - 1;
                                            } else {
                                              cart.removeAt(index);
                                            }
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, -2),
                      ),
                    ],
                    border: Border(top: BorderSide(color: Colors.black12)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // price breakdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal",
                            style: TextStyle(color: Colors.black54),
                          ),
                          Text(
                            "€${subtotal.toStringAsFixed(2)}",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      if (_discount > 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Discount",
                              style: TextStyle(color: Colors.black54),
                            ),
                            Text(
                              "-€${_discount.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Shipping",
                            style: TextStyle(color: Colors.black54),
                          ),
                          Text(
                            _shipping == 0
                                ? "Free"
                                : "€${_shipping.toStringAsFixed(2)}",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "€${totalPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // promo code input
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              decoration: const InputDecoration(
                                hintText: 'Promo code',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => _promo = v.trim(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 42,
                            child: OutlinedButton(
                              onPressed: _promoApplied
                                  ? null
                                  : () {
                                      setState(() {
                                        if (_promo.toUpperCase() == 'SAVE10') {
                                          _discount = (subtotal * 0.10);
                                          _promoApplied = true;
                                        } else if (_promo.toUpperCase() ==
                                            'FREESHIP') {
                                          _shipping = 0.0;
                                          _promoApplied = true;
                                        } else if (_promo == 'kareemSobh12') {
                                          _discount = (subtotal * 0.10);
                                          _promoApplied = true;
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Invalid promo code',
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                    },
                              child: Text(_promoApplied ? 'Applied' : 'Apply'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // estimated delivery
                      Row(
                        children: const [
                          Icon(Icons.local_shipping_outlined, size: 18),
                          SizedBox(width: 6),
                          Text('Estimated delivery: 2–4 days'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Checkout successfully'),
                              ),
                            );
                            Future.delayed(
                              const Duration(milliseconds: 600),
                              () {
                                Navigator.of(
                                  context,
                                ).popUntil((route) => route.isFirst);
                              },
                            );
                          },
                          child: const Text('Proceed to Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class CartItemDetails extends StatelessWidget {
  final Map<String, dynamic> item;
  const CartItemDetails({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final String name = (item["name"] ?? "").toString();
    final dynamic p = item["price"];
    final double price = (p is num)
        ? p.toDouble()
        : double.tryParse(p?.toString().replaceAll("€", "") ?? "") ?? 0.0;
    final String image = (item["image"] ?? "").toString();
    final int qty = (item["qty"] ?? 1) as int;

    final String? size = (item["size"])?.toString();
    final int? colorIndex = item["colorIndex"] is int
        ? item["colorIndex"] as int
        : null;
    final List<Color> colorChoices = [
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.brown,
    ];
    final List<String> colorNames = ['Black', 'Red', 'Blue', 'Green', 'Brown'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          name,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : Colors.black,
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.black
            : Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  image,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 240,
                    child: Center(child: Icon(Icons.image)),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  "€${price.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Text(
                  "Quantity:",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      Text("$qty"),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (size != null || colorIndex != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Item options",
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (size != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Text("Size: $size"),
                      ),
                    if (colorIndex != null)
                      Row(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color:
                                  colorChoices[colorIndex.clamp(
                                    0,
                                    colorChoices.length - 1,
                                  )],
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black26),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            colorNames[colorIndex.clamp(
                              0,
                              colorNames.length - 1,
                            )],
                          ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Proceeding to checkout...")),
                );
              },
              child: const Text("Check out"),
            ),
          ),
        ),
      ),
    );
  }
}
