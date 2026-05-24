import 'package:flutter/material.dart';
import 'package:volvo/ui/common_widgets/success_dialog_widget/success_dialog_widget.dart';
import 'package:volvo/ui/config/colors.dart';

class UI {
  static Future<dynamic> push(
    BuildContext context,
    Widget page, {
    bool replace = false,
  }) async {
    final route = MaterialPageRoute(builder: (c) => page);

    return replace
        ? await Navigator.pushReplacement(context, route)
        : await Navigator.push(context, route);
  }

  static Future<dynamic> pushReplaceAll(
    BuildContext context,
    Widget page,
  ) async {
    return Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => page),
      (Route<dynamic> route) => false,
    );
  }

  static showCustomDialog(BuildContext context, {required Widget child}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: whiteColor,
          contentPadding: EdgeInsets.zero,
          content: child,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
          ),
        );
      },
    );
  }

  static successDialog(BuildContext context) {
    UI.showCustomDialog(
      context,
      child: SuccessDialogWidget(
        content:
            'Please check your What’s App massages to See booking details!',
        title: "Congratulation",
        confirmButton: 'Done',
        voidCallbackAction: () {
          Navigator.pop(context);
        },
        confirmColor: primaryColor,
      ),
    );
  }

  // static successToast({String? message, String? title}) {
  //   _showToast(
  //     icon: "assets/icons/Success.svg",
  //     primaryColor: successPrimaryColor,
  //     lightColor: successLightColor,
  //     message: message,
  //     title: title,
  //   );
  // }

  // static errorToast({String? message, String? title}) {
  //   _showToast(
  //     icon: "assets/icons/Error.svg",
  //     primaryColor: errorPrimaryColor,
  //     lightColor: errorLightColor,
  //     message: message,
  //     title: title,
  //   );
  // }

  // static infoToast({String? message, String? title}) {
  //   _showToast(
  //     icon: "assets/icons/Info.svg",
  //     primaryColor: infoPrimaryColor,
  //     lightColor: infoLightColor,
  //     message: message,
  //     title: title,
  //   );
  // }

  // static alertToast({String? message, String? title}) {
  //   _showToast(
  //     icon: "assets/icons/Alert.svg",
  //     primaryColor: warningPrimaryColor,
  //     lightColor: warningLightColor,
  //     message: message,
  //     title: title,
  //   );
  // }

  // static unfocus(context) {
  //   FocusScope.of(context).unfocus();
  // }
}

// _showToast({
//   required String icon,
//   required Color primaryColor,
//   required Color lightColor,
//   String? message,
//   String? title,
// }) {
//   showSimpleNotification(
//     Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               SvgPicture.asset(icon),
//               const SizedBox(width: 10),
//               TextUtils(
//                 text: message!,
//                 width: 230,
//                 truncate: false,
//                 textAlign: TextAlign.start,
//                 style: TextStyle(color: primaryColor),
//               ),
//             ],
//           ),
//           TextUtils(
//             text: title ?? "",
//             translateNumber: false,
//             style: const TextStyle(
//               color: Colors.black,
//               fontSize: 14,
//             ),
//           ),
//         ],
//       ),
//     ),
//     position: NotificationPosition.top,
//     background: lightColor,
//   );
// }
