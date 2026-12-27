import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import 'chat_room_screen.dart';

class ChatInboxScreen extends StatelessWidget {
  final CampusTradeState appState;
  final int? initialThreadId;

  const ChatInboxScreen({
    super.key,
    required this.appState,
    this.initialThreadId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Pesan In-App',
          style: SwissTheme.display(size: 16, weight: FontWeight.w800),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: SwissColors.borderHairline),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ChatInboxView(
          appState: appState,
          isAdminMode: false,
          initialThreadId: initialThreadId,
        ),
      ),
    );
  }
}

class ChatInboxView extends StatefulWidget {
  final CampusTradeState appState;
  final bool isAdminMode;
  final int? initialThreadId;

  const ChatInboxView({
    super.key,
    required this.appState,
    this.isAdminMode = false,
    this.initialThreadId,
  });

  @override
  State<ChatInboxView> createState() => _ChatInboxViewState();
}

class _ChatInboxViewState extends State<ChatInboxView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _filterType = 'all'; // 'all', 'buyer_seller', 'support'
  int? _selectedThreadId;

  @override
  void initState() {
    super.initState();
    _selectedThreadId = widget.initialThreadId;
    widget.appState.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ChatThreadModel> _filteredThreads(UserModel me) {
    final String query = _searchCtrl.text.trim().toLowerCase();
    return widget.appState.myChatThreads.where((t) {
      if (_filterType == 'buyer_seller' && t.type != 'buyer_seller') {
        return false;
      }
      if (_filterType == 'support' &&
          t.type != 'order_support' &&
          t.type != 'admin_support') {
        return false;
      }
      if (query.isEmpty) return true;
      final UserModel? other =
          widget.appState.findUserById(t.otherParticipantId(me.id));
      final String otherName = (other?.nama ?? '').toLowerCase();
      final String lastText = (t.lastMessage?.text ?? '').toLowerCase();
      return t.subject.toLowerCase().contains(query) ||
          otherName.contains(query) ||
          lastText.contains(query);
    }).toList();
  }

  void _openAdminSupport(bool isSplitLayout) {
    final ChatThreadModel? thread =
        widget.appState.openOrCreateAdminSupportChat();
    if (thread == null || !mounted) return;
    if (isSplitLayout) {
      setState(() => _selectedThreadId = thread.id);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            appState: widget.appState,
            threadId: thread.id,
            isAdminMode: widget.isAdminMode,
          ),
        ),
      );
    }
  }

  String _formatRelativeTime(DateTime dt) {
    final Duration diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} mnt';
    if (diff.inDays < 1) {
      final String hh = dt.hour.toString().padLeft(2, '0');
      final String mm = dt.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    return '${dt.day}/${dt.month}';
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.isAdminMode;
    final UserModel? me = widget.appState.currentUser;
    final Color panelBg = dark ? SwissColors.adminPanel : SwissColors.canvasPure;
    final Color hairline =
        dark ? SwissColors.adminHairline : SwissColors.borderHairline;
    final Color inkHigh =
        dark ? SwissColors.adminTextHigh : SwissColors.inkPrimary;
    final Color inkLow =
        dark ? SwissColors.adminTextLow : SwissColors.inkMuted;

    if (me == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Masuk akun terlebih dahulu untuk melihat kotak masuk pesan.',
            textAlign: TextAlign.center,
            style: SwissTheme.sans(size: 13, color: inkLow),
          ),
        ),
      );
    }

    final List<ChatThreadModel> threads = _filteredThreads(me);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isSplitLayout = constraints.maxWidth >= 820;

        if (isSplitLayout &&
            threads.isNotEmpty &&
            (_selectedThreadId == null ||
                !threads.any((t) => t.id == _selectedThreadId))) {
          _selectedThreadId = threads.first.id;
        }

        final Widget listPane = _buildThreadListPane(
          me: me,
          threads: threads,
          isSplitLayout: isSplitLayout,
          dark: dark,
          panelBg: panelBg,
          hairline: hairline,
          inkHigh: inkHigh,
          inkLow: inkLow,
        );

        if (!isSplitLayout) {
          return listPane;
        }

        return Container(
          decoration: dark
              ? BoxDecoration(
                  color: panelBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: hairline),
                )
              : null,
          clipBehavior: dark ? Clip.antiAlias : Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 340,
                child: Container(
                  decoration: BoxDecoration(
                    color: panelBg,
                    border: Border(right: BorderSide(color: hairline)),
                  ),
                  child: listPane,
                ),
              ),
              Expanded(
                child: _selectedThreadId != null
                    ? ChatRoomView(
                        appState: widget.appState,
                        threadId: _selectedThreadId!,
                        isAdminMode: dark,
                        showBackButton: false,
                      )
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.chat_bubble_outline,
                                  size: 38, color: inkLow),
                              const SizedBox(height: 12),
                              Text(
                                'Pilih Percakapan',
                                style: SwissTheme.display(
                                  size: 15,
                                  color: inkHigh,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Pilih salah satu pesan di sebelah kiri untuk membaca dan membalas langsung di aplikasi.',
                                textAlign: TextAlign.center,
                                style: SwissTheme.sans(
                                  size: 12,
                                  color: inkLow,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThreadListPane({
    required UserModel me,
    required List<ChatThreadModel> threads,
    required bool isSplitLayout,
    required bool dark,
    required Color panelBg,
    required Color hairline,
    required Color inkHigh,
    required Color inkLow,
  }) {
    return Container(
      color: panelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 44,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: SwissTheme.sans(size: 12.5, color: inkHigh),
                    decoration: InputDecoration(
                      hintText: 'Cari nama, barang, atau invoice...',
                      hintStyle: SwissTheme.sans(size: 12, color: inkLow),
                      prefixIcon: Icon(Icons.search, size: 18, color: inkLow),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan pencarian',
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                              icon: Icon(Icons.clear, size: 16, color: inkLow),
                            )
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'Semua', dark),
                      const SizedBox(width: 8),
                      if (!dark) ...[
                        _buildFilterChip('buyer_seller', 'Chat Produk', dark),
                        const SizedBox(width: 8),
                      ],
                      _buildFilterChip('support', 'Rekber & Admin', dark),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: hairline),
          if (!dark && me.role != 'admin') ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: OutlinedButton.icon(
                onPressed: () => _openAdminSupport(isSplitLayout),
                icon: const Icon(Icons.support_agent_outlined, size: 17),
                label: const Text('Chat Tim Rekber & Verifikator'),
              ),
            ),
            Divider(height: 1, color: hairline),
          ],
          Expanded(
            child: threads.isEmpty
                ? _buildEmptyState(
                    dark: dark,
                    inkHigh: inkHigh,
                    inkLow: inkLow,
                    isSplitLayout: isSplitLayout,
                  )
                : ListView.separated(
                    itemCount: threads.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: hairline),
                    itemBuilder: (context, index) {
                      final thread = threads[index];
                      return _buildThreadTile(
                        me: me,
                        thread: thread,
                        isSelected:
                            isSplitLayout && _selectedThreadId == thread.id,
                        isSplitLayout: isSplitLayout,
                        dark: dark,
                        inkHigh: inkHigh,
                        inkLow: inkLow,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, bool dark) {
    final bool active = _filterType == value;
    final Color activeBg =
        dark ? SwissColors.adminPrimaryBtn : SwissColors.inkPrimary;
    final Color idleBg =
        dark ? SwissColors.adminElevated : SwissColors.canvasWarm;
    final Color idleBorder =
        dark ? SwissColors.adminControlBorder : SwissColors.borderHairline;

    return InkWell(
      onTap: () => setState(() => _filterType = value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? activeBg : idleBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? activeBg : idleBorder),
        ),
        child: Text(
          label,
          style: SwissTheme.sans(
            size: 11.5,
            weight: FontWeight.w700,
            color: active
                ? Colors.white
                : (dark ? SwissColors.adminTextHigh : SwissColors.inkSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildThreadTile({
    required UserModel me,
    required ChatThreadModel thread,
    required bool isSelected,
    required bool isSplitLayout,
    required bool dark,
    required Color inkHigh,
    required Color inkLow,
  }) {
    final UserModel? other =
        widget.appState.findUserById(thread.otherParticipantId(me.id));
    final int unread = thread.unreadCountFor(me.id);
    final ChatMessageModel? last = thread.lastMessage;
    final bool isAdminOther = other?.role == 'admin';

    final Color selectedBg =
        dark ? SwissColors.adminElevated : SwissColors.zinc100;

    return InkWell(
      onTap: () {
        widget.appState.markThreadAsRead(thread.id);
        if (isSplitLayout) {
          setState(() => _selectedThreadId = thread.id);
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ChatRoomScreen(
                appState: widget.appState,
                threadId: thread.id,
                isAdminMode: dark,
              ),
            ),
          );
        }
      },
      child: Container(
        color: isSelected ? selectedBg : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isAdminOther
                    ? SwissColors.escrowIndigo
                    : (dark
                        ? SwissColors.adminPrimaryBtn
                        : SwissColors.inkPrimary),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                other?.initials ?? 'CT',
                style: SwissTheme.display(
                  size: 13.5,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          other?.nama ?? 'Pengguna CampusTrade',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwissTheme.display(
                            size: 13,
                            weight:
                                unread > 0 ? FontWeight.w800 : FontWeight.w700,
                            color: inkHigh,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatRelativeTime(thread.updatedAt),
                        style: SwissTheme.mono(size: 9.5, color: inkLow),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    thread.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwissTheme.mono(
                      size: 10,
                      weight: FontWeight.w700,
                      color: isAdminOther
                          ? (dark
                              ? SwissColors.adminTextIndigo
                              : SwissColors.escrowIndigo)
                          : (dark
                              ? SwissColors.adminTextEmerald
                              : SwissColors.rauschCoral),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          last?.text ?? 'Belum ada pesan',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwissTheme.sans(
                            size: 12,
                            weight:
                                unread > 0 ? FontWeight.w700 : FontWeight.w500,
                            color: unread > 0 ? inkHigh : inkLow,
                          ),
                        ),
                      ),
                      if (unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: dark
                                ? SwissColors.adminPrimaryBtn
                                : SwissColors.rauschCoral,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$unread',
                            style: SwissTheme.mono(
                              size: 9.5,
                              weight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required bool dark,
    required Color inkHigh,
    required Color inkLow,
    required bool isSplitLayout,
  }) {
    final bool hasFilter =
        _searchCtrl.text.trim().isNotEmpty || _filterType != 'all';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 38, color: inkLow),
            const SizedBox(height: 12),
            Text(
              hasFilter
                  ? 'Tidak ada percakapan yang cocok'
                  : 'Belum ada percakapan',
              textAlign: TextAlign.center,
              style: SwissTheme.display(size: 14.5, color: inkHigh),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilter
                  ? 'Coba ubah kata kunci pencarian atau filter kategori pesan.'
                  : 'Mulai chat langsung dari halaman detail barang atau hubungi Tim Rekber CampusTrade.',
              textAlign: TextAlign.center,
              style: SwissTheme.sans(size: 12, height: 1.45, color: inkLow),
            ),
            const SizedBox(height: 14),
            if (hasFilter)
              OutlinedButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() => _filterType = 'all');
                },
                child: const Text('Reset Filter'),
              )
            else if (!dark)
              ElevatedButton.icon(
                onPressed: () => _openAdminSupport(isSplitLayout),
                icon: const Icon(Icons.support_agent_outlined, size: 17),
                label: const Text('Chat Tim Rekber'),
              ),
          ],
        ),
      ),
    );
  }
}
