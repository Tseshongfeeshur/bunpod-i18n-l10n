import 'package:bunpod/bunpod.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class PodcastProxyTile extends StatelessWidget {
  const PodcastProxyTile({super.key, required this.cubit});

  final PodcastProxyCubit cubit;

  @override
  Widget build(BuildContext context) => BlocBuilder<PodcastProxyCubit, bool>(
    bloc: cubit,
    builder: (context, enabled) => MenuTile(
      icon: Icons.swap_calls_rounded,
      title: context.l10n.podcastProxy,
      subtitle: context.l10n.podcastProxyDescription,
      onTap: () => cubit.setEnabled(!enabled),
      trailing: Switch(
        value: enabled,
        onChanged: cubit.setEnabled,
      ),
    ),
  );
}
