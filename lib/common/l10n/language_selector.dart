import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'localization.dart';

class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key, required this.cubit});
  final LocaleCubit cubit;

  @override
  Widget build(BuildContext context) => BlocBuilder<LocaleCubit, AppLanguage>(
    bloc: cubit,
    builder: (context, language) => DropdownButton<AppLanguage>(
      value: language,
      underline: const SizedBox.shrink(),
      items: [
        DropdownMenuItem(
          value: AppLanguage.system,
          child: Text(context.l10n.system),
        ),
        const DropdownMenuItem(value: AppLanguage.en, child: Text('English')),
        const DropdownMenuItem(value: AppLanguage.zhHans, child: Text('简体中文')),
      ],
      onChanged: (value) {
        if (value != null) cubit.setLanguage(value);
      },
    ),
  );
}
