import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:volvo/gen/assets.gen.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/ui.dart';
import 'package:volvo/ui/screens/home_screen/home_screen.dart';
import 'package:volvo/ui/screens/profile_screen/profile_screen.dart';

class HomePageAppBarWidget extends StatelessWidget {
  const HomePageAppBarWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () {
            UI.push(context, const ProfileScreen());
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
                decoration: BoxDecoration(boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 12,
                  ),
                ], borderRadius: BorderRadius.circular(8), color: Colors.white),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Center(
                      child: SvgPicture.asset(Assets.profileCircle,
                          color: primaryColor)),
                )),
          ),
        ),
        Image.asset(
          Assets.newlogowhiteblue.path,
          height: 60,
        ),
        InkWell(
          onTap: () {
            homeScaffoldKey.currentState!.openEndDrawer();
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
                decoration: BoxDecoration(boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 12,
                  ),
                ], borderRadius: BorderRadius.circular(8), color: Colors.white),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Center(
                      child: SvgPicture.asset(Assets.menu,
                          color: primaryColor)),
                )),
          ),
        ),
      ],
    );
  }
}
