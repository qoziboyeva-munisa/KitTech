import 'package:boilerplate/core/utils/app_state_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: AppStateWrapper(
        builder: (colors, texts, colorScheme) => CustomScrollView(
          slivers: [
            SliverFillRemaining(
              child: Row(
                children: [
                  Container(
                    width: 90.w,
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(color: colors.cardDark),
                    child: Column(
                      children: [
                        Container(
                          height: 65.r,
                          width: double.infinity,
                          decoration: BoxDecoration(color: colors.cardLight),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(16.r),
                      color: colors.blue,
                      child: ListView.builder(
                        itemCount: 5,

                        itemBuilder: (context, index) => Container(
                          width: double.infinity,
                          height: 70.h,
                          margin: EdgeInsets.only(bottom: 16.r),
                          decoration: BoxDecoration(color: colors.borderLight),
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
