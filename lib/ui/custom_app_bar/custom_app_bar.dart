import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:volvo/ui/config/text_utils.dart';

class CustomAppBar extends HookWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool hideBack;
  final Color backgroundColor;

  const CustomAppBar({
    required this.title,
    this.backgroundColor = Colors.transparent,
    this.actions = const [],
    this.hideBack = false,
    Key? key,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(65.0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: AppBar(
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: !hideBack
            ? InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                      decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 2,
                              blurRadius: 12,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white),
                      child: const Center(
                          child: Icon(Icons.arrow_back_ios_new_rounded))),
                ),
              )
            : const SizedBox(),
        actions: actions!.toList(),
        centerTitle: true,
        title: TextUtils(
          text: title,
          style: Theme.of(context)
              .textTheme
              .bodyLarge!
              .copyWith(color: Colors.black, fontSize: 16),
        ),
      ),
    );
  }
}
