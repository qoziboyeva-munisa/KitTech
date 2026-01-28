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
                    decoration: BoxDecoration(color: colors.cardDark),
                  ),
                  Expanded(child: Container(color: colors.blue)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
