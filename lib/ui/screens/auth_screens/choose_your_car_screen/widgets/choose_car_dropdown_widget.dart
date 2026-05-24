import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';

/// Model years available when registering a vehicle (newest first).
const int kCarModelYearEnd = 2026;
const int kCarModelYearStart = 2013;

/// When [yearFrom]/[yearTo] are null, uses [kCarModelYearStart]–[kCarModelYearEnd].
List<String> carModelYearDropdownValues({int? yearFrom, int? yearTo}) {
  var from = yearFrom ?? kCarModelYearStart;
  var to = yearTo ?? kCarModelYearEnd;
  if (from > to) {
    final tmp = from;
    from = to;
    to = tmp;
  }
  return List<String>.generate(
    to - from + 1,
    (i) => '${to - i}',
  );
}

class ChooceCardDropDownWidget extends StatelessWidget {
  const ChooceCardDropDownWidget({
    super.key,
    required this.dropdownvalue,
    this.yearFrom,
    this.yearTo,
  });

  final ValueNotifier<String> dropdownvalue;
  final int? yearFrom;
  final int? yearTo;

  @override
  Widget build(BuildContext context) {
    final years = carModelYearDropdownValues(yearFrom: yearFrom, yearTo: yearTo);
    final current = years.contains(dropdownvalue.value)
        ? dropdownvalue.value
        : years.first;

    return Container(
      width: 100.w,
      decoration: BoxDecoration(
          color: whiteColor,
          border: Border.all(color: primaryColor),
          borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Center(
          child: DropdownButton<String>(
            underline: const SizedBox(),
            value: current,
            dropdownColor: whiteColor,
            style: TextStyles.h2Medium(size: 16, color: primaryTextColor),
            iconEnabledColor: primaryColor,
            isExpanded: true,
            items: years.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: TextStyles.h2Medium(size: 14, color: primaryTextColor),
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) dropdownvalue.value = value;
            },
          ),
        ),
      ),
    );
  }
}
