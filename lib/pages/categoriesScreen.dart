import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:shopping_app/models/product_model.dart';
import 'package:shopping_app/pages/Product_details.dart';
import 'package:shopping_app/widgets/category_Filter.dart';
import 'package:shopping_app/widgets/custom_appbar.dart';
import 'package:shopping_app/models/cart_store.dart';
import 'package:shopping_app/pages/cart_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final Set<String> _favs = {};
  int _selectedFilter = 0;
  final List<String> _filters = [
    'All',
    'Jackets',
    'T-Shirts',
    'Jeans',
    'Shoes',
  ];
  bool _onlyNew = false;

  // Lightweight per-item tags so filters can be precise without changing ProductModel
  final Map<String, Set<String>> _tags = {
    // T‑shirts (half-sleeved)
    "assets/image/models/model3.png": {"tshirt", "half"},
    "assets/image/models/model4.png": {"tshirt", "half"},

    // Jacket (open)
    "assets/image/models/Jacket model.png": {"jacket", "open"},

    // Shoes / boots
    "assets/image/models/model 6.png": {"shoes"},
  };

  bool _hasAllTags(ProductModel item, List<String> mustHave) {
    final tags = _tags[item.image];
    if (tags == null) return false;
    for (final t in mustHave) {
      if (!tags.contains(t)) return false;
    }
    return true;
  }

  bool _hasAnyTag(ProductModel item, List<String> anyOf) {
    final tags = _tags[item.image];
    if (tags == null) return false;
    for (final t in anyOf) {
      if (tags.contains(t)) return true;
    }
    return false;
  }

  bool _matchesChipFilter(ProductModel item) {
    final name = item.name.toLowerCase();
    switch (_selectedFilter) {
      case 1: // Jackets -> only open jackets
        // Prefer tags for precision; fallback to name when tags missing
        return _hasAllTags(item, ["jacket", "open"]) ||
            (name.contains('jacket') || name.contains('jecket'));

      case 2: // T-Shirts -> half-sleeved only
        // Must be a t-shirt AND half-sleeved (by tags). Fallback to common name patterns if no tags.
        return _hasAllTags(item, ["tshirt", "half"]) ||
            ((name.contains('t-sh') ||
                    name.contains('tshirt') ||
                    name.contains('t-shirt')) &&
                !(name.contains('long') ||
                    name.contains('hoodie') ||
                    name.contains('sweater')));

      case 3: // Pants
        return name.contains('trous') || name.contains('pants');

      case 4: // Shoes (boots) -> models wearing shoes only
        return _hasAnyTag(item, ["shoes", "boots"]) ||
            name.contains('shoe') ||
            name.contains('boot');

      default:
        return true; // All
    }
  }

  double _parsePrice(dynamic price) {
    return double.tryParse(price.toString().replaceAll('€', '').trim()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    List<ProductModel> products = [
      ProductModel(
        image: "assets/image/models/model1.png",
        name: "Top black T-shirt",
        price: "20",
      ),
      ProductModel(
        image: "assets/image/models/model2.png",
        name: " Deep gray essential regul..",
        price: "30",
      ),
      ProductModel(
        image: "assets/image/models/model3.png",
        name: "Gray coat and white ",
        price: "60",
      ),
      ProductModel(
        image: "assets/image/models/model4.png",
        name: "Pullovers ",
        price: "40",
      ),
      ProductModel(
        image: "assets/image/models/model 5.png",
        name: "Navy blue coat white shirt",
        price: "120",
      ),
      ProductModel(
        image: "assets/image/models/model 6.png",
        name: "Top man black with Trous..",
        price: "100",
      ),
      ProductModel(
        image: "assets/image/models/Brown jackeet.png",
        name: " brown Jecket ",
        price: "120",
      ),
    ];

    return Scaffold(
      appBar: CustomAppbar(
        title: "Men",
        prefix: "assets/svgs/arrow-left (1).svg",
        suffix: "assets/svgs/cart.svg",
        badgeCount: CartStore.items.length,
        onSuffixTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartScreen()),
          ).then((_) => setState(() {}));
        },
      ),
      body: Column(
        children: [
          /// first section
          IconTheme(
            data: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
            child: CategoryFilter(),
          ),
          Gap(13),
          InkWell(
            onTap: () => setState(() => _onlyNew = !_onlyNew),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: Theme.of(context).colorScheme.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _onlyNew ? "Men • New Arrivals (ON)" : "Men • New Arrivals",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Icon(
                    _onlyNew ? Icons.toggle_on : Icons.toggle_off,
                    size: 28,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ],
              ),
            ),
          ),
          const Gap(6),
          IconTheme(
            data: IconThemeData(color: Theme.of(context).colorScheme.onSurface),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemBuilder: (ctx, i) {
                  final bool sel = _selectedFilter == i;
                  return ChoiceChip(
                    label: Text(_filters[i]),
                    selected: sel,
                    onSelected: (_) => setState(() => _selectedFilter = i),
                    labelStyle: TextStyle(
                      color: sel
                          ? Theme.of(context).colorScheme.onPrimary
                          : (Theme.of(context).brightness == Brightness.light
                                ? Colors.black
                                : Colors.white),
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: const Color.fromARGB(255, 143, 143, 143),
                    backgroundColor: Colors.black12,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: sel
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                      ),
                    ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _filters.length,
              ),
            ),
          ),
          const Gap(8),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13.0),
              child: GridView.builder(
                itemCount: products
                    .where((p) => _matchesChipFilter(p))
                    .where((p) => _onlyNew ? _parsePrice(p.price) > 50 : true)
                    .length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1 / 1.75,
                ),
                itemBuilder: (context, index) {
                  final filteredProducts = products
                      .where((p) => _matchesChipFilter(p))
                      .where((p) => _onlyNew ? _parsePrice(p.price) > 50 : true)
                      .toList(growable: false);
                  final item = filteredProducts[index];
                  return Card(
                    color: item.name.trim().toLowerCase().contains("jecket men")
                        ? Colors.white
                        : Theme.of(context).colorScheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.12),
                      ),
                    ),
                    elevation: 0,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (c) => ProductDetails(
                            image: item.image,
                            name: item.name,
                            price: item.price,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Image with overlays
                          AspectRatio(
                            aspectRatio: 1,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Hero(
                                    tag: item.image,
                                    child: Container(
                                      color:
                                          (item.name
                                                  .trim()
                                                  .toLowerCase()
                                                  .contains("brown jecket") &&
                                              Theme.of(context).brightness ==
                                                  Brightness.dark)
                                          ? const Color.fromARGB(
                                              255,
                                              35,
                                              35,
                                              35,
                                            )
                                          : Colors.transparent,
                                      child: Image.asset(
                                        item.image,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.topCenter,
                                        errorBuilder: (_, __, ___) => Center(
                                          child: Icon(
                                            Icons.image_not_supported,
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.light
                                                ? Colors.black
                                                : Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Favorite
                                Positioned(
                                  left: 8,
                                  top: 8,
                                  child: Material(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    shape: const CircleBorder(),
                                    elevation: 2,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () {
                                        setState(() {
                                          if (_favs.contains(item.image)) {
                                            _favs.remove(item.image);
                                          } else {
                                            _favs.add(item.image);
                                          }
                                        });
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Icon(
                                          _favs.contains(item.image)
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: _favs.contains(item.image)
                                              ? Colors.red
                                              : Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Small badge
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Builder(
                                    builder: (_) {
                                      final double p =
                                          double.tryParse(
                                            item.price
                                                .toString()
                                                .replaceAll('€', '')
                                                .trim(),
                                          ) ??
                                          0.0;
                                      final bool isSale = p <= 50;
                                      final String label = isSale
                                          ? 'SALE'
                                          : 'NEW';
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              (isSale
                                                      ? Colors.red
                                                      : Colors.green)
                                                  .withOpacity(0.9),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          label,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Info & actions
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '€${item.price}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                    ),
                                    // rating mock
                                    Row(
                                      children: const [
                                        Icon(
                                          Icons.star,
                                          size: 14,
                                          color: Colors.amber,
                                        ),
                                        Icon(
                                          Icons.star,
                                          size: 14,
                                          color: Colors.amber,
                                        ),
                                        Icon(
                                          Icons.star,
                                          size: 14,
                                          color: Colors.amber,
                                        ),
                                        Icon(
                                          Icons.star_half,
                                          size: 14,
                                          color: Colors.amber,
                                        ),
                                        Icon(
                                          Icons.star_border,
                                          size: 14,
                                          color: Colors.amber,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  height: 40,
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.add_shopping_cart),
                                    label: const Text('Add to bag'),
                                    style: OutlinedButton.styleFrom(
                                      shape: const StadiumBorder(),
                                      side: BorderSide(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                      foregroundColor: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                                    onPressed: () {
                                      final double parsedPrice =
                                          double.tryParse(
                                            item.price
                                                .toString()
                                                .replaceAll('€', '')
                                                .trim(),
                                          ) ??
                                          0.0;
                                      CartStore.items.add({
                                        'name': item.name,
                                        'price': parsedPrice,
                                        'image': item.image,
                                        'qty': 1,
                                      });
                                      setState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Added to bag'),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
