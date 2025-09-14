import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:shopping_app/models/category_model.dart';
import 'package:shopping_app/pages/categoriesScreen.dart';
import 'package:shopping_app/widgets/custom_appbar.dart';
import 'package:video_player/video_player.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    _controller = VideoPlayerController.asset("assets/video/video.mp4")
      ..initialize().then((_) {
        setState(() {
          _controller.play();
        });
      })
      ..setLooping(true);
    super.initState();
  }

  List<CategoryModel> category = [
    CategoryModel(image: "assets/image/category/woman.png", name: "Woman"),
    CategoryModel(image: "assets/image/category/meen.png", name: "Men"),
    CategoryModel(image: "assets/image/category/kids.png", name: "Kids"),
    CategoryModel(image: "assets/image/category/Deals.png", name: "Deals"),
    CategoryModel(image: "assets/image/category/healthy.png", name: "Healthy"),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppbar(
        title: "Runway",
        prefix: "assets/svgs/bar-chart-2.svg",
        suffix: "assets/svgs/notification.svg",
      ),
      body: Stack(
        children: [
          AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              width: double.infinity,
              height: 240,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.light
                    ? Colors.white
                    : Theme.of(context).colorScheme.surface,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 0.8),
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Gap(10),
                      Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: Text(
                          "Categories",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      Gap(10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: BouncingScrollPhysics(),
                        primary: false,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...List.generate(category.length, (index) {
                              final item = category[index];
                              return Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (c) => CategoriesScreen(),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      ClipOval(
                                        child: Image.asset(
                                          item.image,
                                          width: 75,
                                          height: 75,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Gap(10),
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 24),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
