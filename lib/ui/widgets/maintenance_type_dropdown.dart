import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:volvo/data/models/service_models.dart';
import 'package:volvo/ui/config/colors.dart';
import 'package:volvo/ui/config/localization/app_localization.dart';
import 'package:volvo/ui/config/text_styles/text_styles.dart';
import 'package:volvo/ui/utils/locale_text.dart';

class MaintenanceTypeDropdown extends StatelessWidget {
  const MaintenanceTypeDropdown({
    super.key,
    required this.types,
    required this.selectedTypeId,
    required this.onSelected,
  });

  final List<MaintenanceScheduleTypeData> types;
  final int? selectedTypeId;
  final ValueChanged<int> onSelected;

  MaintenanceScheduleTypeData? _selectedType() {
    for (final t in types) {
      if (t.id == selectedTypeId) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedType();
    final isPlaceholder = selected == null;
    final title = isPlaceholder
        ? translate(context, 'maint_choose_type')
        : localizedEnAr(context, selected.name, selected.nameAr);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (sheetCtx) {
              final maxH = MediaQuery.of(sheetCtx).size.height * 0.55;
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: greyLightColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              translate(sheetCtx, 'maint_step_select_type'),
                              style: TextStyles.h1Bold(size: 17),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(sheetCtx),
                          ),
                        ],
                      ),
                      const Gap(8),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: maxH),
                        child: ListView(
                          shrinkWrap: true,
                          children: types.map((t) {
                            final sel = selectedTypeId == t.id;
                            final label =
                                localizedEnAr(sheetCtx, t.name, t.nameAr);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    onSelected(t.id);
                                    Navigator.pop(sheetCtx);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: sel
                                            ? primaryColor
                                            : greyLightColor,
                                        width: sel ? 2 : 1,
                                      ),
                                      color: sel
                                          ? primaryColor.withValues(alpha: 0.07)
                                          : whiteColor,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.build_outlined,
                                          color: sel
                                              ? primaryColor
                                              : greyDarkColor,
                                          size: 22,
                                        ),
                                        const Gap(12),
                                        Expanded(
                                          child: Text(
                                            label,
                                            style: TextStyles.subtitleMedium(
                                              size: 15,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          sel
                                              ? Icons.check_circle_rounded
                                              : Icons.circle_outlined,
                                          color: sel
                                              ? primaryColor
                                              : greyDarkColor
                                                  .withValues(alpha: 0.35),
                                          size: sel ? 26 : 22,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPlaceholder ? greyLightColor : primaryColor,
              width: isPlaceholder ? 1 : 2,
            ),
            color: isPlaceholder
                ? whiteColor
                : primaryColor.withValues(alpha: 0.07),
            boxShadow: [
              BoxShadow(
                color: isPlaceholder
                    ? Colors.black.withValues(alpha: 0.05)
                    : primaryColor.withValues(alpha: 0.12),
                blurRadius: isPlaceholder ? 6 : 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPlaceholder
                      ? secondryColor.withValues(alpha: 0.06)
                      : primaryColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.build_outlined,
                  color: isPlaceholder ? secondryColor : primaryColor,
                  size: 24,
                ),
              ),
              const Gap(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: isPlaceholder
                          ? TextStyles.captionMedium(
                              size: 14,
                              color: secondryColor,
                            )
                          : TextStyles.subtitleMedium(),
                    ),
                    if (isPlaceholder) ...[
                      const Gap(2),
                      Text(
                        translate(context, 'book_dropdown_tap_hint'),
                        style: TextStyles.caption(
                          size: 12,
                          color: secondryColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Gap(4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: primaryColor,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
