import 'package:flutter/material.dart';

const ink = Color(0xff112942);
const muted = Color(0xff526577);
const blue = Color(0xff14578f);

class RewardsPage extends StatelessWidget {
  final String Function(String) label;
  final String current;
  final String? next;
  final int points, value, expiring;
  final int? spend, remaining;
  const RewardsPage(
      {super.key,
      required this.label,
      required this.current,
      required this.points,
      required this.value,
      required this.expiring,
      this.next,
      this.spend,
      this.remaining});
  String fmt(int n) => n
      .toString()
      .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  String line(String key, int n) =>
      label('loyalty_$key').replaceAll('{n}', fmt(n));
  Widget txt(String s, double size, [Color color = ink, bool bold = false]) =>
      Text(s,
          style: TextStyle(
              fontSize: size,
              color: color,
              height: 1.35,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400));
  @override
  Widget build(BuildContext context) {
    final left = remaining ?? 0;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xff101923) : const Color(0xfff3f6f9);
    final title = dark ? Colors.white : ink;
    final secondary = dark ? Colors.white70 : muted;
    return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
            backgroundColor: bg,
            surfaceTintColor: Colors.transparent,
            centerTitle: true,
            leading: BackButton(color: title),
            title: txt(label('Loyalty_program_menu'), 19, title, true)),
        body: SafeArea(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
                children: [
              Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                          colors: [Color(0xff0a213d), Color(0xff185581)],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight)),
                  child: Stack(children: [
                    PositionedDirectional(
                        end: -105,
                        top: -80,
                        child: CustomPaint(
                            size: const Size.square(320), painter: _Rings())),
                    Padding(
                        padding: const EdgeInsets.all(21),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                const Icon(Icons.workspace_premium_outlined,
                                    color: Color(0xffffdb98)),
                                const SizedBox(width: 7),
                                Expanded(
                                    child: txt(
                                        label(current), 17, Colors.white, true))
                              ]),
                              const SizedBox(height: 21),
                              txt(label('loyalty_your_points'), 14,
                                  Colors.white70),
                              txt(fmt(points), 40, Colors.white, true),
                              txt(line('points_value', value), 16,
                                  Colors.white),
                              if (spend != null || left > 0 && next != null)
                                const Divider(
                                    height: 32, color: Colors.white24),
                              if (left > 0 && next != null) ...[
                                txt(
                                    line('next_tier_line', left)
                                        .replaceAll('{tier}', next!),
                                    14,
                                    Colors.white,
                                    true),
                                if (spend != null && spend! >= 0)
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      child: LinearProgressIndicator(
                                          value: spend! / (spend! + left),
                                          minHeight: 6,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          backgroundColor: Colors.white24,
                                          color: const Color(0xff9adfff))),
                              ],
                              if (spend != null)
                                txt(line('spend_line', spend!), 13,
                                    Colors.white70),
                            ]))
                  ])),
              if (expiring > 0)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: txt(
                        line('expiring', expiring),
                        14,
                        dark ? Colors.orangeAccent : const Color(0xff943b0a),
                        true)),
              const SizedBox(height: 23),
              tier(current.split('_').last, dark),
              txt(label('loyalty_all_tiers'), 21, title, true),
              const SizedBox(height: 12),
              for (final id in ['plus', 'premium', 'elite'])
                if (current != 'loyalty_tier_$id') tier(id, dark),
              const SizedBox(height: 8),
              txt(label('loyalty_points_help'), 14, secondary),
              const SizedBox(height: 10),
              txt(label('loyalty_welcome_note'), 14, secondary)
            ])));
  }

  Widget tier(String id, bool dark) {
    final icon = id == 'plus'
        ? Icons.layers_outlined
        : id == 'premium'
            ? Icons.star_outline_rounded
            : Icons.diamond_outlined;
    final color = dark
        ? const Color(0xffa9d6ff)
        : Color(id == 'plus'
            ? 0xff35647e
            : id == 'premium'
                ? 0xff956319
                : 0xff514882);

    final key = 'loyalty_tier_$id';
    final active = key == current;
    return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: dark ? const Color(0xff202f40) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: active
                    ? (dark ? color : blue)
                    : (dark ? Colors.white24 : const Color(0xffdfe6ed)),
                width: active ? 1.6 : 1)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                radius: 19,
                backgroundColor: color.withOpacity(.10),
                child: Icon(icon, color: color)),
            const SizedBox(width: 10),
            Expanded(
                child: txt(label(key), 17, dark ? Colors.white : ink, true)),
            if (active)
              Flexible(
                  child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                          color: const Color(0xffe6f1fb),
                          borderRadius: BorderRadius.circular(12)),
                      child: txt(label('loyalty_your_tier'), 11, blue, true)))
          ]),
          const SizedBox(height: 11),
          txt(label('loyalty_req_$id'), 13, dark ? Colors.white70 : muted),
          const Divider(height: 22, color: Color(0xffe6ebef)),
          for (final benefit
              in label('loyalty_perk_$id').split(RegExp(r'\.\s+')))
            Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline, size: 18, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                          child: txt(benefit, 14, dark ? Colors.white : ink))
                    ]))
        ]));
  }
}

class _Rings extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withOpacity(.13);
    for (double i = 0; i < 18; i++) {
      canvas.drawCircle(Offset(180 + i * 2, 140), 70 + i * 5, pen);
    }
  }

  @override
  bool shouldRepaint(_Rings oldDelegate) => false;
}
