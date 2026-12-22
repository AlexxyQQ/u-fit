import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../config/constants/gen/locale_keys.g.dart';
import '../../../../domain/enums/pool_length.dart';
import 'pool_chips.dart';

class PoolLengthRow extends StatelessWidget {
  const PoolLengthRow({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final PoolLength selected;
  final ValueChanged<PoolLength> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: 10,
    children: [
      Expanded(
        child: Text(
          LocaleKeys.features_exercise_live_poolLength.tr(),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      PoolChips(selected: selected, onSelected: onSelected),
    ],
  );
}
