import 'dart:async';

import 'package:rubrium_engine/rubrium_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../ui/icons.dart';
import 'engine_tasks.dart';
import 'engine_worker.dart';
import 'reader_controller.dart';

/// Results outlive the screen, so going back to them is instant.
class BookSearch {
  BookSearch(this.book);
  final ReaderController book;
  String query = '';
  List<SearchHit> hits = const [];
  bool running = false;
  double scroll = 0;
  StreamSubscription<List<SearchHit>>? _work;

  static const limit = 1000;

  void run(String text, VoidCallback changed) {
    _work?.cancel();
    query = text.trim();
    hits = const [];
    scroll = 0;
    running = query.length > 1;
    changed();
    if (!running) return;
    void finish() {
      running = false;
      changed();
    }

    _work = book
        .search(query)
        .listen(
          (found) {
            if (found.isEmpty) return;
            hits = [...hits, ...found];
            if (hits.length >= limit) {
              _work?.cancel();
              finish();
            } else {
              changed();
            }
          },
          onDone: finish,
          onError: (Object e) {
            if (e is WorkCancelled || e is EngineException) finish();
          },
        );
  }

  void dispose() => _work?.cancel();
}

/// Searches inside the open book. Pops with the chosen [SearchHit].
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.search});
  final BookSearch search;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _text = TextEditingController(text: widget.search.query);
  late final _scroll = ScrollController(initialScrollOffset: widget.search.scroll);
  Timer? _typing;

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = widget.search, book = search.book;
    final c = context.colors;
    final hits = search.hits;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xs, Space.s, Space.gutter, Space.s),
              child: Row(
                children: [
                  GlyphButton(RubriumIcon.back, label: 'Back to the page', onPressed: () => Navigator.pop(context)),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      autofocus: search.query.isEmpty,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(hintText: 'Search this book'),
                      onChanged: (value) {
                        _typing?.cancel();
                        _typing = Timer(const Duration(milliseconds: 350), () => search.run(value, _changed));
                      },
                      onSubmitted: (value) {
                        _typing?.cancel();
                        if (value.trim() != search.query || hits.isEmpty) search.run(value, _changed);
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 2,
              child: search.running ? LinearProgressIndicator(color: c.accent, backgroundColor: c.hairline) : null,
            ),
            if (search.query.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.gutter, Space.s, Space.gutter, Space.s),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      hits.isEmpty
                          ? (search.running ? 'Searching' : 'No matches for “${search.query}”')
                          : '${hits.length >= BookSearch.limit ? 'First ${BookSearch.limit}' : hits.length} ${hits.length == 1 ? 'match' : 'matches'}${search.running ? ' so far' : ''}',
                      style: context.type.bodyMedium?.copyWith(color: c.muted),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                controller: _scroll,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: Space.xl),
                itemCount: hits.length,
                separatorBuilder: (_, _) => const Divider(indent: Space.gutter, endIndent: Space.gutter),
                itemBuilder: (_, i) {
                  final hit = hits[i];
                  final place = (chapter: book.reflowable ? hit.section : 0, page: hit.page);
                  final page = book.absolutePage(place);
                  final chapter = book.entryFor(place)?.title;
                  final label = [?chapter, if (page != null) 'page ${page + 1}'].join(', ');
                  return InkWell(
                    onTap: () {
                      search.scroll = _scroll.offset;
                      Navigator.pop(context, hit);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Space.gutter, vertical: Space.m),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: hit.before),
                                TextSpan(
                                  text: hit.match,
                                  style: TextStyle(fontWeight: FontWeight.w700, color: c.accent),
                                ),
                                TextSpan(text: hit.after),
                              ],
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: context.type.bodyLarge?.copyWith(height: 1.4),
                          ),
                          if (label.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodySmall),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
