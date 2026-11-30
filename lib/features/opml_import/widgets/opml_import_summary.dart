import 'package:bunpod/bunpod.dart';
import 'package:material_ui/material_ui.dart';

class OpmlImportSummary extends StatelessWidget {
  const OpmlImportSummary({
    super.key,
    required this.result,
  });

  final OpmlImport result;

  @override
  Widget build(BuildContext context) {
    final int added = result.subscribed.length;
    final int open = result.suggestions.length;
    final String unsure = context.l10n.unsureShows(open);

    final String title;
    final String message;
    if (added > 0) {
      title = context.l10n.showsMovedIn(added);
      message = open > 0 ? unsure : context.l10n.showsInFeed;
    } else if (open > 0) {
      title = context.l10n.almostThere;
      message = unsure;
    } else {
      title = context.l10n.nothingImported;
      message = context.l10n.noImportedShowsBody;
    }

    return Column(
      crossAxisAlignment: .start,
      children: [
        if (added > 0) ...[
          OpmlCoverStack(
            channels: result.subscribed,
          ),
          24.gap,
        ],
        OpmlImportHero(
          title: title,
          message: message,
        ),
      ],
    );
  }
}
