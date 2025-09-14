import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:shopping_app/pages/categoriesScreen.dart';
import '../widgets/category_filter.dart';
import '../widgets/custom_appbar.dart';
import 'package:shopping_app/models/cart_store.dart';

class ProductDetails extends StatefulWidget {
  const ProductDetails({super.key, this.image, this.name, this.price});
  final String? image, name, price;

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showBottomSheet();
    });
  }

  void _showBottomSheet() {
    final parentContext = context;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        bool isFav = false;
        bool isColorSelected = false;
        bool isSizeSelected = false;
        String selectedSize = 'M';
        int selectedColor = 0; // index into a predefined colors list
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.17,
              minChildSize: 0.17,
              maxChildSize: 0.8,
              expand: false,
              builder:
                  (BuildContext context, ScrollController scrollController) {
                    return bottomWidget(
                      context,
                      scrollController,
                      widget.image,
                      widget.name,
                      widget.price,
                      isFav,
                      () => setModalState(() => isFav = !isFav),
                      isColorSelected,
                      () => setModalState(
                        () => isColorSelected = !isColorSelected,
                      ),
                      isSizeSelected,
                      () =>
                          setModalState(() => isSizeSelected = !isSizeSelected),
                      () => setState(() {}),
                      parentContext,
                      selectedSize,
                      (String s) => setModalState(() => selectedSize = s),
                      selectedColor,
                      (int i) => setModalState(() => selectedColor = i),
                    );
                  },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: "Men",
        prefix: "assets/svgs/arrow-left (1).svg",
        suffix: "assets/svgs/cart.svg",
        onTap: () => Navigator.pop(context),
        badgeCount: CartStore.items.length,
      ),
      body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            CategoryFilter(),
            Stack(
              children: [
                SizedBox(
                  width: 250,
                  height: 600,
                  child: Image.asset(
                    widget.image.toString(),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 10,
                  left: 10,
                  child: Image.asset("assets/image/Shadoow.png".toString()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Widget bottomWidget(
  BuildContext context,
  scroll,
  image,
  name,
  price,
  bool isFav,
  VoidCallback onFavToggle,
  bool isColorSelected,
  VoidCallback onColorToggle,
  bool isSizeSelected,
  VoidCallback onSizeToggle,
  VoidCallback onCartUpdated,
  BuildContext parentContext,
  String selectedSize,
  ValueChanged<String> onSelectSize,
  int selectedColor,
  ValueChanged<int> onSelectColor,
) {
  final List<String> sizes = ['S', 'M', 'L', 'XL'];
  final List<Color> colorChoices = [
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.brown,
  ];
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    padding: const EdgeInsets.all(16),
    child: ListView(
      controller: scroll,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 6,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        Gap(10),
        Text(
          name.toString(),
          maxLines: 1,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        Gap(20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              "€$price",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.grey,
                  ),
                  onPressed: onFavToggle,
                ),
                Gap(10),
                Text(
                  "450",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
        Gap(20),
        // === Select Size ===
        Text(
          'Select size',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Gap(10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in sizes)
              GestureDetector(
                onTap: () => onSelectSize(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: (selectedSize == s)
                        ? Theme.of(context).colorScheme.onSurface
                        : Theme.of(context).colorScheme.surface,
                    border: Border.all(
                      color: (selectedSize == s)
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.12),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    s,
                    style: TextStyle(
                      color: (selectedSize == s)
                          ? Theme.of(context).colorScheme.surface
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),

        const Gap(16),

        // === Select Color ===
        Text(
          'Select color',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Gap(10),
        Row(
          children: [
            for (int i = 0; i < colorChoices.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: GestureDetector(
                  onTap: () => onSelectColor(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: colorChoices[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (selectedColor == i)
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.26),
                        width: (selectedColor == i) ? 2 : 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),

        const Gap(20),
        InkWell(
          onTap: () {
            // Build a richer cart item with parsed price
            final double parsedPrice =
                double.tryParse(
                  price?.toString().replaceAll('€', '').trim() ?? '',
                ) ??
                0.0;
            final item = {
              "name": name?.toString() ?? "",
              "price": parsedPrice,
              "image": image?.toString() ?? "",
              "qty": 1,
              "size": selectedSize,
              "colorIndex": selectedColor,
            };

            CartStore.items.add(item);

            // Close the bottom sheet, refresh the app bar badge, and show a confirmation
            Navigator.pop(context);
            onCartUpdated();
            ScaffoldMessenger.of(
              parentContext,
            ).showSnackBar(const SnackBar(content: Text('Added to bag')));
          },
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              color: Theme.of(context).colorScheme.onSurface,
            ),
            child: Center(
              child: Text(
                "Add To Bag",
                style: TextStyle(
                  color: Theme.of(context).colorScheme.surface,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),

        Gap(16),

        // === Free delivery / Free return card ===
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
              width: 0.8,
            ),
            color: Theme.of(context).colorScheme.surface,
          ),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.local_shipping_outlined,
                title: "Free delivery",
              ),
              Divider(
                height: 1,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withOpacity(0.12),
              ),
              _InfoRow(
                icon: Icons.local_shipping,
                title: "Free return",
                trailing: Text(
                  "View return policy",
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.45),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        Gap(18),
        _SectionTitle("About product"),

        // === About product (expansion tiles) ===
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
              width: 0.8,
            ),
            color: Theme.of(context).colorScheme.surface,
          ),
          child: Column(
            children: [
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  initiallyExpanded: true,
                  tilePadding: const EdgeInsets.symmetric(horizontal: 12),
                  childrenPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  leading: const Icon(Icons.view_list_outlined),
                  title: const Text(
                    "Product details",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  children: const [
                    Text(
                      "• 100% cotton\n• Regular fit\n• Machine wash\n• Model is 185cm wearing size M",
                      style: TextStyle(height: 1.5),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withOpacity(0.12),
              ),
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: const ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: 12),
                  leading: Icon(Icons.checkroom_outlined),
                  title: Text(
                    "Brand",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Text(
                        "Your brand story or material sourcing notes.",
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withOpacity(0.12),
              ),
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: const ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: 12),
                  leading: Icon(Icons.straighten),
                  title: Text(
                    "Size and fit",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Text(
                        "True to size. Check the size guide for exact measurements.",
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withOpacity(0.12),
              ),
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: const ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: 12),
                  leading: Icon(Icons.history),
                  title: Text(
                    "History",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Text("Release 2025. Designed in EU."),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Gap(18),

        // === You might also like header ===
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "You might also like",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CategoriesScreen(),
                  ),
                );
              },
              child: Text(
                "View all",
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),

        Gap(12),

        // === Horizontal product cards ===
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            separatorBuilder: (_, __) => const Gap(12),
            itemBuilder: (context, index) {
              return _MiniProductCard(
                title: "Casual Shirt",
                price: "€29",
                imagePath: [
                  "assets/image/models/model1.png",
                  "assets/image/models/model2.png",
                  "assets/image/models/model3.png",
                  "assets/image/models/model4.png",
                  "assets/image/models/model 5.png",
                  "assets/image/models/model 6.png",
                ][index % 6],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const _InfoRow({required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 24),
          const Gap(12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _MiniProductCard extends StatelessWidget {
  final String title;
  final String price;
  final String imagePath;

  const _MiniProductCard({
    required this.title,
    required this.price,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.asset(
              imagePath,
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          const Gap(8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const Gap(4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const Gap(8),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:gap/gap.dart';
// import '../widgets/category_filter.dart';
// import '../widgets/custom_appbar.dart';

// class ProductDetails extends StatefulWidget {
//   const ProductDetails({super.key, this.image, this.name, this.price});
//   final String? image, name, price;

//   @override
//   State<ProductDetails> createState() => _ProductDetailsState();
// }

// class _ProductDetailsState extends State<ProductDetails> {
//   ScrollController scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _showBottomSheet();
//     });
//   }

//   void _showBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       builder: (context) {
//         bool isFav = false;
//         bool isColorSelected = false;
//         bool isSizeSelected = false;
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             return DraggableScrollableSheet(
//               initialChildSize: 0.17,
//               minChildSize: 0.17,
//               maxChildSize: 0.8,
//               expand: false,
//               builder:
//                   (BuildContext context, ScrollController scrollController) {
//                     return bottomWidget(
//                       scrollController,
//                       widget.name,
//                       widget.price,
//                       isFav,
//                       () => setModalState(() => isFav = !isFav),
//                       isColorSelected,
//                       () => setModalState(
//                         () => isColorSelected = !isColorSelected,
//                       ),
//                       isSizeSelected,
//                       () =>
//                           setModalState(() => isSizeSelected = !isSizeSelected),
//                     );
//                   },
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CustomAppbar(
//         title: "Men",
//         prefix: "assets/svgs/arrow-left (1).svg",
//         suffix: "assets/svgs/cart.svg",
//         onTap: () => Navigator.pop(context),
//       ),
//       body: SingleChildScrollView(
//         physics: NeverScrollableScrollPhysics(),
//         child: Column(
//           children: [
//             CategoryFilter(),
//             Stack(
//               children: [
//                 SizedBox(
//                   width: 250,
//                   height: 600,
//                   child: Image.asset(widget.image.toString()),
//                 ),
//                 Positioned(
//                   bottom: 20,
//                   right: 10,
//                   left: 10,
//                   child: Image.asset("assets/image/Shadoow.png".toString()),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// Widget bottomWidget(
//   scroll,
//   name,
//   price,
//   bool isFav,
//   VoidCallback onFavToggle,
//   bool isColorSelected,
//   VoidCallback onColorToggle,
//   bool isSizeSelected,
//   VoidCallback onSizeToggle,
// ) {
//   return Container(
//     width: double.infinity,
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.only(
//         topLeft: Radius.circular(20),
//         topRight: Radius.circular(20),
//       ),
//     ),
//     padding: const EdgeInsets.all(16),
//     child: ListView(
//       controller: scroll,
//       children: [
//         Center(
//           child: Container(
//             width: 42,
//             height: 6,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade300,
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         ),
//         Gap(10),
//         Text(
//           name.toString(),
//           maxLines: 1,
//           style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
//         ),
//         Gap(20),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           mainAxisSize: MainAxisSize.max,
//           children: [
//             Text(
//               "€${price}",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
//             ),
//             Row(
//               children: [
//                 IconButton(
//                   icon: Icon(
//                     isFav ? Icons.favorite : Icons.favorite_border,
//                     color: isFav ? Colors.red : Colors.grey,
//                   ),
//                   onPressed: onFavToggle,
//                 ),
//                 Gap(10),
//                 Text(
//                   "450",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         Gap(20),
//         Container(
//           padding: EdgeInsets.all(10),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(7),
//             border: Border.all(width: 0.7, color: Colors.black12),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   Text(
//                     "Select color",
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: isColorSelected ? Colors.red : Colors.black,
//                     ),
//                   ),
//                   Gap(10),
//                   GestureDetector(
//                     onTap: onColorToggle,
//                     child: SvgPicture.asset(
//                       "assets/svgs/select.svg",
//                       colorFilter: ColorFilter.mode(
//                         isColorSelected ? Colors.red : Colors.black,
//                         BlendMode.srcIn,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               Container(width: 2, height: 40, color: Colors.black12),

//               Row(
//                 children: [
//                   Text(
//                     "Select size",
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: isSizeSelected ? Colors.red : Colors.black,
//                     ),
//                   ),
//                   Gap(10),
//                   GestureDetector(
//                     onTap: onSizeToggle,
//                     child: SvgPicture.asset(
//                       "assets/svgs/select.svg",
//                       colorFilter: ColorFilter.mode(
//                         isSizeSelected ? Colors.red : Colors.black,
//                         BlendMode.srcIn,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//         Gap(20),
//         Container(
//           padding: EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(7),
//             color: Colors.black,
//           ),
//           child: Center(
//             child: Text(
//               "Add To Bag",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }
