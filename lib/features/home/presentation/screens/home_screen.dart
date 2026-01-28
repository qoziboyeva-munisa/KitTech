import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              centerTitle: true,
              title: Text("Learning App"),
              backgroundColor: colors.blue,
            ),
            SliverFillRemaining(
              child: Row(
                children: [
                  Container(
                    width: 80.w,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(color: colors.cardDark),
                    child: Column(
                      spacing: 16.r,
                      children: [
                        Container(
                          height: 55.r,
                          width: double.infinity,
                          decoration: BoxDecoration(color: colors.cardLight),
                        ),
                        Container(
                          height: 55.r,
                          width: double.infinity,
                          decoration: BoxDecoration(color: colors.cardLight),
                        ),
                        Container(
                          height: 55.r,
                          width: double.infinity,
                          decoration: BoxDecoration(color: colors.cardLight),
                        ),
                        Container(
                          height: 55.r,
                          width: double.infinity,
                          decoration: BoxDecoration(color: colors.cardLight),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      color: colors.cardLight,
                      child: ListView.builder(
                        itemCount: 7,
                        padding: EdgeInsets.all(0),
                        itemBuilder: (context, index) => Container(
                          width: double.infinity,
                          height: 170.h,
                          margin: EdgeInsets.only(bottom: 12.r),
                          decoration: BoxDecoration(color: colors.cardLight),
                          child: Row(
                            spacing: 10.r,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    spacing: 5.h,
                                    children: [
                                      Expanded(
                                        child: Image.network(
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          "https://easyfoldablecreations.com/wp-content/uploads/2024/12/feature-2-water-lily-origami-flower.jpg",
                                        ),
                                      ),
                                      Text("Gul"),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  width: double.infinity,

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Column(
                                    spacing: 5.h,
                                    children: [
                                      Expanded(
                                        child: Image.network(
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          "https://origamiok.com/wp-content/uploads/2024/06/Easy-Origami-Frog-Jumping-Frog-2x3-Featured.webp",
                                        ),
                                      ),
                                      Text("Gul"),
                                    ],
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}
