import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/dates.dart';
import '../widgets/common.dart';
import 'sheets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = state.patient;
    final g = state.gest;
    return ListView(
      primary: false,
      padding: tabListPadding(context),
      children: [
        PageIntro(
          eyebrow: 'МИНИЙ ПРОФАЙЛ',
          title: 'Эхийн мэдээлэл',
          desc: 'Жирэмсний хугацаа болон хүүхдийн хүйсийг өөрчилж, өнгөний загварыг туршаарай.',
          action: SecondaryButton(label: 'Засах', expand: false, icon: Icons.edit, onPressed: () => showProfileSheet(context, state)),
        ),
        AppCard(
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 55,
                    height: 55,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: state.colors.soft, borderRadius: BorderRadius.circular(13)),
                    child: Text('Э', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: state.colors.strong)),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                        Text('Жирэмсний цахим дэвтэр · ${p.id}', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _row('Хяналтын байгууллага', p.clinic),
              _row('Эмч', p.doctor),
              _row('Жирэмсний хугацаа', '${g.week} долоо хоног ${g.day} өдөр'),
              _row('Сүүлийн сарын тэмдгийн эхний өдөр', niceDate(p.lmp)),
              _row('Төрөх тооцоолсон өдөр', niceDate(p.dueDate())),
              _row('Хүүхдийн хүйс', p.genderText),
            ],
          ),
        ),
        const SizedBox(height: 15),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Хүүхдийн хүйс, өнгөний загвар', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Хүйсийг зөвхөн эмч баталгаажуулсан үед оруулаарай. Одоогоор тодорхойгүй бол зөөлөн саармаг өнгөтэй байна.', style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _gender(context, 'unknown', '♡', 'Тодорхойгүй', 'Neutral theme'),
                  const SizedBox(width: 8),
                  _gender(context, 'girl', '👸', 'Гүнж · ягаан', 'Princess theme'),
                  const SizedBox(width: 8),
                  _gender(context, 'boy', '🤴', 'Ханхүү · цэнхэр', 'Prince theme'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Миний өгөгдөл', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Мэдээлэл сервертэй холбогдож хадгалагдана. Эмчийн бүртгэсэн карт, үзлэг, асуултын хариу эндээс шинэчлэгдэнэ.', style: TextStyle(fontSize: 11, height: 1.65, color: Theme.of(context).hintColor)),
              const SizedBox(height: 10),
              const SoftCallout('Эхийн аппд эмчийн дотоод үнэлгээ, бусад эхийн бүртгэл, бүрэн өгөгдлийн экспорт харагдахгүй.'),
              const SizedBox(height: 12),
              SecondaryButton(
                label: 'Мэдээлэл шинэчлэх',
                expand: true,
                onPressed: () async {
                  final err = await state.refreshPatient();
                  if (!context.mounted) return;
                  toast(context, err ?? 'Мэдээлэл шинэчлэгдлээ.', error: err != null);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Миний нэвтрэх эрх', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${state.patient.phone} · Эхийн апп', style: const TextStyle(fontSize: 11, color: Color(0xFF858091))),
                  ],
                ),
              ),
              SecondaryButton(label: 'Гарах', expand: false, onPressed: state.logout),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Expanded(child: Text(k, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
          Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12, color: Color(0xFF8D8291)))),
        ],
      ),
    );
  }

  Widget _gender(BuildContext context, String value, String emoji, String title, String sub) {
    final selected = state.patient.gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () async {
          final err = await state.setGender(value);
          if (context.mounted && err != null) toast(context, err, error: true);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? state.colors.soft : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? state.colors.primary : state.colors.line),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 25)),
              const SizedBox(height: 5),
              Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: selected ? state.colors.strong : Theme.of(context).hintColor)),
              Text(sub, textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Theme.of(context).hintColor)),
            ],
          ),
        ),
      ),
    );
  }
}
