// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:volvo/common_widgets/custom_forms/input_decoration.dart';
// import 'package:volvo/config/colors.dart';
// import 'package:volvo/services/localization/app_localization.dart';
// import 'package:reactive_forms/reactive_forms.dart';

// enum CustomInputFields {
//   TEXT,
//   PASSWORD,
// }

// class CustomInputField extends StatelessWidget {
//   final CustomInputFields type;
//   final String controllerName;
//   final String? label;
//   final int? maxLines;
//   final Color? hoverColor;
//   final double? width;
//   final TextInputAction? textInputAction;
//   final Map<String, String>? validationMesseges;
//   final TextInputType? keyboardType;
//   final InputDecoration? decoration;
//   final String? hint, radioTitle, radioVal;
//   final Color? borderColor, hintColor, textColor, fillColor, enabledBorderColor;
//   final bool? secure, autoFocus, filled;
//   final bool readOnly;
//   final List<dynamic>? items;
//   final BuildContext? context;
//   final VoidCallback? onTap;
//   final VoidCallback? onSubmitted;
//   final TextStyle? labelStyle;
//   final Widget? icon, suffixIcon;
//   final Function? function;
//   final List<TextInputFormatter>? inputFormatters;

//   final Iterable<String>? autofillHints;
//   const CustomInputField({Key? key, 
//     required this.type,
//     this.inputFormatters,
//     required this.controllerName,
//     this.label = '',
//     this.validationMesseges,
//     this.hint,
//     this.labelStyle,
//     this.onSubmitted,
//     this.function,
//     this.hoverColor,
//     this.autofillHints,
//     this.width = double.infinity,
//     this.keyboardType = TextInputType.emailAddress,
//     this.secure = false,
//     this.autoFocus = false,
//     this.readOnly = false,
//     this.icon,
//     this.suffixIcon,
//     this.onTap,
//     this.textInputAction,
//     this.radioTitle = '',
//     this.borderColor = greyDarkColor,
//     this.hintColor = Colors.black,
//     this.textColor = Colors.black,
//     this.fillColor = Colors.transparent,
//     this.enabledBorderColor = Colors.white,
//     this.maxLines = 1,
//     this.filled = false,
//     this.radioVal = '',
//     this.items,
//     this.context,
//     this.decoration,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     TextEditingController controller = TextEditingController();
//     return Padding(
//       padding: const EdgeInsets.symmetric(
//         vertical: 8,
//       ),
//       child: SizedBox(
//         width: width,
//         child: buildReactiveField(context, controller),
//       ),
//     );
//   }

//   buildReactiveField(context, controller) {
//     var validationM = validationMesseges ??
//         {
//           'required': translate(context, "Required"),
//           'minLength': translate(context, "Password must exceed 6 characters"),
//           'phoneValidation':
//               translate(context, "Please Enter a valid Phone Number"),
//           'mustMatch': translate(context, "Password Must Match"),
//           'email': translate(context, "Invalid email address"),
//           'number': translate(context, "Please Enter Numbers"),
//           'weak': translate(context, "Weak"),
//           'average': translate(context, "average"),
//           'Strong': translate(context, "Strong")
//         };

//     switch (type) {
//       case CustomInputFields.TEXT:
//         return ReactiveTextField(
//           autofillHints: autofillHints,
//           // toolbarOptions: const ToolbarOptions(
//           //   selectAll: true,
//           //   copy: true,
//           //   cut: true,
//           //   paste: true,
//           // ),
//           formControlName: controllerName,
//           // validationMessages: (controller) => validationM,
//           keyboardType: keyboardType,
//           style: Theme.of(context).textTheme.titleMedium!.copyWith(
//                 color: textColor,
//               ),
//           textInputAction: textInputAction,
//           maxLines: maxLines,
//           autocorrect: false,
//           inputFormatters: inputFormatters,
//           textCapitalization: TextCapitalization.sentences,
//           decoration: decoration ??
//               customInputDecoration(
//                   suffixIcon: suffixIcon,
//                   hoverColor: hoverColor,
//                   borderColor: borderColor,
//                   icon: icon,
//                   label: label,
//                   labelStyle: labelStyle,
//                   context: context,
//                   hintColor: hintColor,
//                   hint: hint,
//                   fillColor: fillColor,
//                   filled: filled),
//           autofocus: autoFocus!,
//           readOnly: readOnly,
//           obscureText: secure!,
//         );
//       case CustomInputFields.PASSWORD:
//         return ReactiveTextField(
//           autofillHints: autofillHints,
//           formControlName: controllerName,
//           textInputAction: textInputAction,
//           // validationMessages: (controller) => validationM,
//           keyboardType: TextInputType.visiblePassword,
//           style: TextStyle(color: textColor),
//           decoration: decoration ??
//               customInputDecoration(
//                   suffixIcon: suffixIcon,
//                   hoverColor: hoverColor,
//                   borderColor: borderColor,
//                   icon: icon,
//                   label: label,
//                   labelStyle: labelStyle,
//                   context: context,
//                   hintColor: hintColor,
//                   hint: hint,
//                   fillColor: fillColor,
//                   filled: filled),
//           controller: controller,
//           autofocus: autoFocus!,
//           readOnly: readOnly,
//           obscureText: secure!,
//         );
//     }
//   }
// }
