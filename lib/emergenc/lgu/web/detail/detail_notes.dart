import 'package:flutter/material.dart';

import '../../../models/ec_models.dart';
import '../../../theme/ec_colors.dart';
import '../../../theme/ec_theme.dart';
import 'detail_kit.dart';
import 'detail_models.dart';

// ---------------------------------------------------------------------------
// Internal notes panel
// ---------------------------------------------------------------------------

class DetailNotesPanel extends StatefulWidget {
  const DetailNotesPanel({
    super.key,
    required this.report,
    this.onNoteAdded,
    this.onPin,
    this.onReply,
    this.onOpenMentions,
    this.onAttach,
  });

  final EcReport report;
  final ValueChanged<DetailNote>? onNoteAdded;
  final ValueChanged<DetailNote>? onPin;
  final ValueChanged<DetailNote>? onReply;
  final VoidCallback? onOpenMentions;
  final VoidCallback? onAttach;

  @override
  State<DetailNotesPanel> createState() => _DetailNotesPanelState();
}

class _DetailNotesPanelState extends State<DetailNotesPanel> {
  late List<DetailNote> _notes = DetailSample.notes(widget.report);
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _filter = 'All';
  bool _restricted = false;
  bool _pinNext = false;
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (_charCount != _controller.text.length) {
        setState(() => _charCount = _controller.text.length);
      }
    });
  }

  @override
  void didUpdateWidget(covariant DetailNotesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.id != widget.report.id) {
      setState(() => _notes = DetailSample.notes(widget.report));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pinned = _notes.where((note) => note.pinned).toList();
    final showPinned = pinned.isNotEmpty && _filter != 'Pinned';
    final filtered = _filtered()
        .where((note) => !(showPinned && note.pinned))
        .toList();
    return DetailPanel(
      icon: Icons.edit_note_rounded,
      eyebrow: 'Internal notes',
      title: 'Coordinator notes',
      subtitle: 'Visible to handling offices. Never shown on the public map.',
      badge: DetailChip(
        label: '${_notes.length} NOTES',
        color: EcColors.road,
        soft: EcColors.roadSoft,
        fontSize: 9,
        dense: true,
      ),
      trailing: DetailIconButton(
        icon: Icons.alternate_email_rounded,
        tooltip: 'Mentioned people',
        onPressed: widget.onOpenMentions,
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      footer: _footer(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _visibilityStrip(context),
          const SizedBox(height: 10),
          if (showPinned) ...[
            for (final note in pinned.take(1))
              _PinnedNote(
                note: note,
                onUnpin: () => _togglePin(note),
                onReply: () => _reply(note),
              ),
            const SizedBox(height: 10),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked = constraints.maxWidth < 430;
              final title = Row(
                children: [
                  const DetailMicroLabel('Note thread'),
                  const SizedBox(width: 6),
                  DetailCountChip(
                    count: '${filtered.length}',
                    color: EcColors.inkSoft,
                    soft: EcColors.surface2,
                  ),
                ],
              );
              final segmented = DetailSegmented(
                options: const ['All', 'Pinned', 'Restricted'],
                selected: _filter,
                compact: true,
                onChanged: (value) => setState(() => _filter = value),
              );
              if (stacked) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 6), segmented],
                );
              }
              return Row(children: [title, const Spacer(), segmented]);
            },
          ),
          const SizedBox(height: 7),
          if (filtered.isEmpty)
            DetailEmpty(
              icon: Icons.sticky_note_2_outlined,
              title: 'No notes in this view',
              message: _filter == 'Pinned'
                  ? 'Pin a note to keep it at the top of the case.'
                  : 'Try the All view, or add the first note below.',
            )
          else
            for (var i = 0; i < filtered.length; i++) ...[
              _NoteCard(
                note: filtered[i],
                onPin: () => _togglePin(filtered[i]),
                onReply: () => _reply(filtered[i]),
              ),
              if (i != filtered.length - 1) const SizedBox(height: 7),
            ],
          const SizedBox(height: 12),
          _composer(context),
        ],
      ),
    );
  }

  List<DetailNote> _filtered() {
    return switch (_filter) {
      'Pinned' => _notes.where((note) => note.pinned).toList(),
      'Restricted' => _notes.where((note) => note.restricted).toList(),
      _ => _notes,
    };
  }

  Widget _visibilityStrip(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: EcColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EcColors.hairline),
      ),
      child: Row(
        children: [
          DetailAvatarStack(
            labels: const ['RS', 'JC', 'ML', 'AD'],
            size: 24,
            limit: 4,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Visible to 4 handling desks',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 10.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: EcColors.inkSoft,
                  ),
                ),
                Text(
                  'Not visible to the reporter or public map',
                  style: TextStyle(
                    fontFamily: EcTheme.bodyFamily,
                    fontSize: 9,
                    height: 1.3,
                    color: EcColors.muted,
                  ),
                ),
              ],
            ),
          ),
          DetailChip(
            label: 'INTERNAL',
            color: EcColors.violet,
            soft: EcColors.violetSoft,
            icon: Icons.lock_outline_rounded,
            fontSize: 9,
            dense: true,
          ),
        ],
      ),
    );
  }

  Widget _composer(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: EcColors.border),
        boxShadow: DetailShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const DetailIconTile(
                icon: Icons.edit_note_rounded,
                color: EcColors.emerald700,
                soft: EcColors.mint,
                size: 30,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DetailMicroLabel('Add a note for the desk'),
                    SizedBox(height: 1),
                    Text(
                      'Factual, short and safe to share internally.',
                      style: TextStyle(
                        fontFamily: EcTheme.bodyFamily,
                        fontSize: 9,
                        height: 1.3,
                        color: EcColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              DetailChip(
                label: _restricted ? 'RESTRICTED' : 'ALL OFFICES',
                color: _restricted ? EcColors.violet : EcColors.emerald700,
                soft: _restricted ? EcColors.violetSoft : EcColors.mint,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 7),
          TextField(
            controller: _controller,
            focusNode: _focus,
            maxLines: 3,
            maxLength: 280,
            style: EcTheme.small.copyWith(
              fontSize: 11.5,
              height: 1.45,
              color: EcColors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'Write a coordination note…',
              hintStyle: EcTheme.tiny.copyWith(
                fontSize: 10.5,
                color: EcColors.mutedSoft,
              ),
              filled: true,
              fillColor: EcColors.surface2,
              counterText: '$_charCount / 280',
              counterStyle: EcTheme.tiny.copyWith(fontSize: 9),
              contentPadding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.hairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: EcColors.emerald500),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final template in DetailSample.noteTemplates(widget.report))
                DetailChip(
                  label: template,
                  color: EcColors.muted,
                  soft: EcColors.surface2,
                  fontSize: 9,
                  dense: true,
                  onTap: () {
                    _controller.text = template;
                    _controller.selection = TextSelection.collapsed(
                      offset: _controller.text.length,
                    );
                    _focus.requestFocus();
                  },
                ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              DetailButton(
                label: 'Attach',
                icon: Icons.attach_file_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: widget.onAttach,
              ),
              const SizedBox(width: 2),
              DetailToggle(
                value: _restricted,
                onChanged: (value) {
                  setState(() {
                    _restricted = value;
                    if (value) _pinNext = false;
                  });
                },
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  _restricted ? 'Privacy desk only' : 'All handling offices',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(fontSize: 9),
                ),
              ),
              const Spacer(),
              DetailButton(
                label: 'Post note',
                icon: Icons.add_rounded,
                tone: DetailButtonTone.primary,
                size: DetailButtonSize.small,
                onPressed: _post,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: DetailMeta(
            icon: Icons.visibility_off_rounded,
            label: 'Internal only · excluded from public updates',
            fontSize: 9,
          ),
        ),
        const SizedBox(width: 6),
        DetailChip(
          label: 'DEMO',
          color: EcColors.amber800,
          soft: EcColors.amberSoft,
          fontSize: 9,
          dense: true,
        ),
      ],
    );
  }

  void _post() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Write a note before posting.')),
      );
      return;
    }
    final note = DetailNote(
      id: 'note-local-${DateTime.now().microsecondsSinceEpoch}',
      author: 'R. Santos',
      role: 'Duty officer · ${widget.report.cluster.shortLabel}',
      at: DateTime.now(),
      text: text,
      pinned: _pinNext,
      restricted: _restricted,
      demo: true,
    );
    setState(() {
      if (note.pinned) {
        _notes = [
          for (final existing in _notes)
            existing.pinned ? existing.copyWith(pinned: false) : existing,
        ];
      }
      _notes.insert(0, note);
      _filter = 'All';
      _pinNext = false;
    });
    _controller.clear();
    widget.onNoteAdded?.call(note);
  }

  void _togglePin(DetailNote note) {
    setState(() {
      _notes = [
        for (final existing in _notes)
          existing.id == note.id
              ? existing.copyWith(pinned: !existing.pinned)
              : existing,
      ];
    });
    widget.onPin?.call(note);
  }

  void _reply(DetailNote note) {
    _controller.text = '@${note.author.split(' ').first} ';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    _focus.requestFocus();
    widget.onReply?.call(note);
  }
}

// ---------------------------------------------------------------------------
// Pinned note
// ---------------------------------------------------------------------------

class _PinnedNote extends StatelessWidget {
  const _PinnedNote({
    required this.note,
    required this.onUnpin,
    required this.onReply,
  });

  final DetailNote note;
  final VoidCallback onUnpin;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 11, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF4FCF6), Color(0xFFE9F8EE)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EcColors.emerald200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.push_pin_rounded,
                size: 13,
                color: EcColors.emerald700,
              ),
              const SizedBox(width: 4),
              const DetailMicroLabel(
                'Pinned note',
                color: EcColors.emerald700,
                fontSize: 9,
              ),
              const Spacer(),
              DetailChip(
                label: 'DEMO',
                color: EcColors.amber800,
                soft: EcColors.amberSoft,
                fontSize: 9,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            '“${note.text}”',
            style: EcTheme.small.copyWith(
              fontSize: 11.5,
              height: 1.55,
              color: EcColors.inkSoft,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              DetailAvatar(
                label: detailInitials(note.author),
                size: 23,
                background: Colors.white,
                color: EcColors.emerald700,
                ring: EcColors.emerald100,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${note.author} · ${detailAgo(note.at)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: EcTheme.tiny.copyWith(
                    fontSize: 9.5,
                    color: EcColors.emerald800,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DetailButton(
                label: 'Reply',
                icon: Icons.reply_rounded,
                tone: DetailButtonTone.soft,
                size: DetailButtonSize.small,
                onPressed: onReply,
              ),
              const SizedBox(width: 4),
              DetailIconButton(
                icon: Icons.push_pin_outlined,
                size: 28,
                soft: Colors.white,
                border: EcColors.emerald100,
                color: EcColors.emerald700,
                tooltip: 'Unpin note',
                onPressed: onUnpin,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Note card
// ---------------------------------------------------------------------------

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onPin,
    required this.onReply,
  });

  final DetailNote note;
  final VoidCallback onPin;
  final VoidCallback onReply;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 9, 10, 9),
      decoration: BoxDecoration(
        color: note.restricted
            ? EcColors.violetSoft.withValues(alpha: .48)
            : Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: note.restricted ? EcColors.violetLine : EcColors.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DetailAvatar(
                label: detailInitials(note.author),
                size: 28,
                color: note.restricted ? EcColors.violet : EcColors.emerald700,
                background: note.restricted ? Colors.white : EcColors.emerald50,
                ring: Colors.white,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            note.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: EcTheme.smallStrong.copyWith(fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 4),
                        if (note.pinned)
                          const Icon(
                            Icons.push_pin_rounded,
                            size: 10,
                            color: EcColors.emerald700,
                          ),
                      ],
                    ),
                    Text(
                      note.role,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EcTheme.tiny.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                detailAgo(note.at),
                style: EcTheme.tiny.copyWith(fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            note.text,
            style: EcTheme.tiny.copyWith(
              fontSize: 10.5,
              height: 1.5,
              color: EcColors.inkSoft,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (note.restricted)
                      DetailChip(
                        label: 'RESTRICTED',
                        color: EcColors.violet,
                        soft: Colors.white,
                        icon: Icons.lock_outline_rounded,
                        fontSize: 9,
                        dense: true,
                      )
                    else
                      const DetailChip(
                        label: 'INTERNAL',
                        color: EcColors.muted,
                        soft: EcColors.surface2,
                        fontSize: 9,
                        dense: true,
                      ),
                    if (note.demo)
                      const DetailChip(
                        label: 'DEMO',
                        color: EcColors.amber800,
                        soft: EcColors.amberSoft,
                        fontSize: 9,
                        dense: true,
                      ),
                    if (note.attachments > 0)
                      DetailMeta(
                        icon: Icons.attach_file_rounded,
                        label: '${note.attachments}',
                        fontSize: 9,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 3),
              DetailButton(
                label: 'Reply',
                icon: Icons.reply_rounded,
                tone: DetailButtonTone.ghost,
                size: DetailButtonSize.small,
                onPressed: onReply,
              ),
              DetailIconButton(
                icon: Icons.push_pin_outlined,
                size: 26,
                soft: Colors.transparent,
                border: Colors.transparent,
                color: EcColors.mutedSoft,
                tooltip: 'Pin note',
                onPressed: onPin,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
