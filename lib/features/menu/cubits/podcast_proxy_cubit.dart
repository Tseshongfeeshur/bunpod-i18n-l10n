import 'package:bunpod/bunpod.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PodcastProxyCubit extends Cubit<bool> {
  PodcastProxyCubit(this.preferences) : super(preferences.podcastProxyEnabled);

  final PreferencesLocalData preferences;

  Future<void> setEnabled(bool enabled) async {
    if (enabled == state) return;
    // Save before publishing so newly created requests observe the new route.
    await preferences.cachePodcastProxyEnabled(enabled);
    if (!isClosed) emit(enabled);
  }
}
