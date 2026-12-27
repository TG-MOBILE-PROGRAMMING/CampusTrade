import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'admin_detail_pages.dart';
import 'order_detail_screen.dart';
import 'product_detail_screen.dart';

class ChatRoomScreen extends StatelessWidget {
  final CampusTradeState appState;
  final int threadId;
  final bool isAdminMode;
  final String? initialDraft;

  const ChatRoomScreen({
    super.key,
    required this.appState,
    required this.threadId,
    this.isAdminMode = false,
    this.initialDraft,
  });

  @override
  Widget build(BuildContext context) {
    final Widget body = ChatRoomView(
      appState: appState,
      threadId: threadId,
      isAdminMode: isAdminMode,
      initialDraft: initialDraft,
      showBackButton: true,
    );

    if (isAdminMode) {
      return Theme(
        data: SwissTheme.darkAdminTheme,
        child: Scaffold(
          backgroundColor: SwissColors.adminVoid,
          body: SafeArea(child: body),
        ),
      );
    }

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      body: SafeArea(child: body),
    );
  }
}

class ChatRoomView extends StatefulWidget {
  final CampusTradeState appState;
  final int threadId;
  final bool isAdminMode;
  final bool showBackButton;
  final String? initialDraft;

  const ChatRoomView({
    super.key,
    required this.appState,
    required this.threadId,
    this.isAdminMode = false,
    this.showBackButton = false,
    this.initialDraft,
  });

  @override
  State<ChatRoomView> createState() => _ChatRoomViewState();
}

class _ChatRoomViewState extends State<ChatRoomView> {
  final TextEditingController _messageCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FocusNode _inputFocusNode = FocusNode();
  String? _composerError;

  @override
  void initState() {
    super.initState();
    if (widget.initialDraft != null && widget.initialDraft!.isNotEmpty) {
      _messageCtrl.text = widget.initialDraft!;
    }
    widget.appState.addListener(_onStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.markThreadAsRead(widget.threadId);
      _scrollToBottom(jump: true);
    });
  }

  @override
  void didUpdateWidget(covariant ChatRoomView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.threadId != widget.threadId) {
      _composerError = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.appState.markThreadAsRead(widget.threadId);
        _scrollToBottom(jump: true);
      });
    }
  }

  void _onStateChanged() {
    if (!mounted) return;
    widget.appState.markThreadAsRead(widget.threadId);
    setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    if (!_scrollCtrl.hasClients) return;
    final double target = _scrollCtrl.position.maxScrollExtent;
    if (jump) {
      _scrollCtrl.jumpTo(target);
    } else {
      _scrollCtrl.animateTo(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage([String? overrideText]) {
    final String payload = (overrideText ?? _messageCtrl.text).trim();
    final String? err = widget.appState.sendChatMessage(
      threadId: widget.threadId,
      text: payload,
    );
    if (err != null) {
      setState(() => _composerError = err);
      return;
    }

    if (overrideText == null) {
      _messageCtrl.clear();
    }
    setState(() => _composerError = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  List<String> _quickRepliesFor(
    ChatThreadModel thread,
    OrderModel? order,
    ProductModel? product,
  ) {
    if (widget.isAdminMode) {
      if (order != null) {
        return [
          'Pembayaran ${order.kodeInvoice} sudah kami verifikasi. Jadwal serah terima: ${order.jadwalSerahTerima}.',
          'Mohon siapkan unit sesuai kondisi QC di ${order.titikCod}.',
          'Dana Rekber sudah kami teruskan. Terima kasih telah bertransaksi di CampusTrade.',
        ];
      }
      return [
        'Halo, Tim Verifikator CampusTrade siap membantu. Mohon jelaskan kendala Anda.',
        'Berkas KTM Anda sudah kami terima dan sedang dalam antrean verifikasi.',
      ];
    }

    if (thread.type == 'buyer_seller' && product != null) {
      return [
        'Apakah unit masih tersedia?',
        'Bisa COD di ${product.titikCod}?',
        'Apakah fungsi fisik masih normal 100%?',
      ];
    }
    if (thread.type == 'order_support' && order != null) {
      return [
        'Saya sudah transfer Rekber untuk ${order.kodeInvoice}.',
        'Mohon konfirmasi jadwal COD (${order.jadwalSerahTerima}).',
        'Barang sudah saya terima dengan baik.',
      ];
    }
    return [
      'Mohon bantu cek status verifikasi KTM saya.',
      'Saya butuh bantuan terkait pesanan Rekber.',
    ];
  }

  String _formatClock(DateTime dt) {
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.isAdminMode;
    final UserModel? me = widget.appState.currentUser;
    final ChatThreadModel? thread =
        widget.appState.findChatThreadById(widget.threadId);

    final Color panelBg = dark ? SwissColors.adminPanel : SwissColors.canvasPure;
    final Color canvasBg = dark ? SwissColors.adminVoid : SwissColors.canvasWarm;
    final Color hairline =
        dark ? SwissColors.adminHairline : SwissColors.borderHairline;
    final Color inkHigh =
        dark ? SwissColors.adminTextHigh : SwissColors.inkPrimary;
    final Color inkLow =
        dark ? SwissColors.adminTextLow : SwissColors.inkMuted;

    if (me == null) {
      return Container(
        color: canvasBg,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Text(
          'Masuk akun terlebih dahulu untuk membuka percakapan.',
          textAlign: TextAlign.center,
          style: SwissTheme.sans(size: 13, color: inkLow),
        ),
      );
    }

    if (thread == null || !thread.participantIds.contains(me.id)) {
      return Container(
        color: canvasBg,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 40, color: inkLow),
            const SizedBox(height: 12),
            Text(
              'Percakapan tidak ditemukan',
              style: SwissTheme.display(size: 15, color: inkHigh),
            ),
            const SizedBox(height: 6),
            Text(
              'Pilih ruang chat dari daftar pesan untuk mulai berkomunikasi.',
              textAlign: TextAlign.center,
              style: SwissTheme.sans(size: 12, color: inkLow),
            ),
          ],
        ),
      );
    }

    final int? otherId = thread.otherParticipantId(me.id);
    final UserModel? otherUser = widget.appState.findUserById(otherId);
    final ProductModel? product = thread.productId != null
        ? widget.appState.findProductById(thread.productId!)
        : null;
    final OrderModel? order = thread.orderId != null
        ? widget.appState.findOrderById(thread.orderId!)
        : null;
    final List<String> quickReplies = _quickRepliesFor(thread, order, product);

    return Container(
      color: canvasBg,
      child: Column(
        children: [
          _buildHeader(
            context: context,
            thread: thread,
            otherUser: otherUser,
            panelBg: panelBg,
            hairline: hairline,
            inkHigh: inkHigh,
            inkLow: inkLow,
          ),
          if (order != null)
            _buildOrderContextBanner(
              context: context,
              order: order,
              product: product,
              dark: dark,
              hairline: hairline,
              inkHigh: inkHigh,
              inkLow: inkLow,
            )
          else if (product != null)
            _buildProductContextBanner(
              context: context,
              product: product,
              dark: dark,
              hairline: hairline,
              inkHigh: inkHigh,
              inkLow: inkLow,
            ),
          Expanded(
            child: thread.messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Belum ada pesan di ruang ini. Tulis pesan pertama Anda di bawah.',
                        textAlign: TextAlign.center,
                        style: SwissTheme.sans(size: 12.5, color: inkLow),
                      ),
                    ),
                  )
                : ListView.separated(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: thread.messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final msg = thread.messages[index];
                      return _buildMessageBubble(
                        msg: msg,
                        isMine: msg.senderId == me.id,
                        dark: dark,
                        inkHigh: inkHigh,
                        inkLow: inkLow,
                      );
                    },
                  ),
          ),
          _buildQuickReplyBar(
            quickReplies: quickReplies,
            panelBg: panelBg,
            hairline: hairline,
            dark: dark,
          ),
          _buildComposer(
            panelBg: panelBg,
            hairline: hairline,
            inkHigh: inkHigh,
            inkLow: inkLow,
            dark: dark,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({
    required BuildContext context,
    required ChatThreadModel thread,
    required UserModel? otherUser,
    required Color panelBg,
    required Color hairline,
    required Color inkHigh,
    required Color inkLow,
  }) {
    final bool isAdminCounterparty = otherUser?.role == 'admin';
    final Color avatarBg = isAdminCounterparty
        ? SwissColors.escrowIndigo
        : (widget.isAdminMode
            ? SwissColors.adminPrimaryBtn
            : SwissColors.inkPrimary);
    final String displayName = otherUser?.nama ?? 'Pengguna CampusTrade';
    final String subtitle = isAdminCounterparty
        ? 'Tim Verifikator & Rekber Resmi'
        : '${otherUser?.jurusan ?? 'Mahasiswa UPI YPTK'} (${otherUser?.nim ?? '-'})';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(bottom: BorderSide(color: hairline)),
      ),
      child: Row(
        children: [
          if (widget.showBackButton) ...[
            IconButton(
              tooltip: 'Kembali',
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(Icons.arrow_back, color: inkHigh, size: 20),
            ),
            const SizedBox(width: 4),
          ],
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: avatarBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              otherUser?.initials ?? 'CT',
              style: SwissTheme.display(
                size: 13.5,
                weight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwissTheme.display(
                          size: 14,
                          weight: FontWeight.w700,
                          color: inkHigh,
                        ),
                      ),
                    ),
                    if (isAdminCounterparty ||
                        otherUser?.statusVerifikasi == 'approved') ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isAdminCounterparty
                              ? SwissColors.escrowIndigo
                              : SwissColors.verifiedEmerald,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isAdminCounterparty ? 'ADMIN' : 'KTM OK',
                          style: SwissTheme.mono(
                            size: 8.5,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.sans(size: 11, color: inkLow),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: widget.isAdminMode
                  ? SwissColors.adminElevated
                  : SwissColors.canvasWarm,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: hairline),
            ),
            child: Text(
              thread.typeLabel,
              style: SwissTheme.mono(
                size: 9.5,
                weight: FontWeight.w700,
                color: inkLow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductContextBanner({
    required BuildContext context,
    required ProductModel product,
    required bool dark,
    required Color hairline,
    required Color inkHigh,
    required Color inkLow,
  }) {
    final Color bg = dark ? SwissColors.adminElevated : SwissColors.canvasPure;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: hairline)),
      ),
      child: Row(
        children: [
          ProductImageBox(
            imageUrl: product.foto,
            productName: product.namaBarang,
            category: product.kategori,
            width: 48,
            height: 48,
            borderRadius: BorderRadius.circular(8),
            iconSize: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.namaBarang,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.display(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: inkHigh,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${SwissTheme.formatRupiah(product.harga)} • COD: ${product.titikCod}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: dark
                        ? SwissColors.adminTextEmerald
                        : SwissColors.rauschCoral,
                  ),
                ),
              ],
            ),
          ),
          if (!widget.isAdminMode) ...[
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(
                      appState: widget.appState,
                      product: product,
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              child: Text(
                'Lihat Unit',
                style: SwissTheme.sans(
                  size: 11,
                  weight: FontWeight.w700,
                  color: inkHigh,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderContextBanner({
    required BuildContext context,
    required OrderModel order,
    required ProductModel? product,
    required bool dark,
    required Color hairline,
    required Color inkHigh,
    required Color inkLow,
  }) {
    final Color bg = dark ? SwissColors.adminElevated : SwissColors.indigo50;
    final Color accent =
        dark ? SwissColors.adminTextIndigo : SwissColors.escrowIndigo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: hairline)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: dark ? SwissColors.adminPanel : SwissColors.canvasPure,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: hairline),
            ),
            child: Icon(Icons.receipt_long_outlined, size: 19, color: accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.kodeInvoice} • ${order.statusLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.mono(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${product?.namaBarang ?? 'Barang #${order.productId}'} (${SwissTheme.formatRupiah(order.totalBayar)})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.sans(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: inkHigh,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => widget.isAdminMode
                      ? AdminOrderProcessPage(
                          appState: widget.appState,
                          orderId: order.id,
                        )
                      : OrderDetailScreen(
                          appState: widget.appState,
                          orderId: order.id,
                        ),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            child: Text(
              'Rincian',
              style: SwissTheme.sans(
                size: 11,
                weight: FontWeight.w700,
                color: inkHigh,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required ChatMessageModel msg,
    required bool isMine,
    required bool dark,
    required Color inkHigh,
    required Color inkLow,
  }) {
    if (msg.senderRole == 'system') {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: dark ? SwissColors.adminPanel : SwissColors.zinc100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: dark
                    ? SwissColors.adminHairline
                    : SwissColors.borderHairline,
              ),
            ),
            child: Text(
              msg.text,
              textAlign: TextAlign.center,
              style: SwissTheme.sans(
                size: 11.5,
                height: 1.4,
                color: inkLow,
              ),
            ),
          ),
        ),
      );
    }

    final Color bubbleBg = isMine
        ? (dark ? SwissColors.adminPrimaryBtn : SwissColors.inkPrimary)
        : (dark ? SwissColors.adminPanel : SwissColors.canvasPure);
    final Color textColor = isMine ? Colors.white : inkHigh;
    final Color metaColor =
        isMine ? Colors.white.withValues(alpha: 0.78) : inkLow;
    final Border? bubbleBorder = isMine
        ? null
        : Border.all(
            color:
                dark ? SwissColors.adminHairline : SwissColors.borderHairline,
          );

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
          decoration: BoxDecoration(
            color: bubbleBg,
            border: bubbleBorder,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(12),
              topRight: const Radius.circular(12),
              bottomLeft: Radius.circular(isMine ? 12 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 12),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMine) ...[
                Text(
                  msg.senderRole == 'admin'
                      ? '${msg.senderName} (Admin)'
                      : msg.senderName,
                  style: SwissTheme.mono(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: msg.senderRole == 'admin'
                        ? (dark
                            ? SwissColors.adminTextIndigo
                            : SwissColors.escrowIndigo)
                        : inkLow,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                msg.text,
                style: SwissTheme.sans(
                  size: 13,
                  height: 1.45,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatClock(msg.createdAt),
                    style: SwissTheme.mono(size: 9.5, color: metaColor),
                  ),
                  if (isMine) ...[
                    const SizedBox(width: 6),
                    Text(
                      msg.isRead ? 'Dibaca' : 'Terkirim',
                      style: SwissTheme.mono(size: 9.5, color: metaColor),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickReplyBar({
    required List<String> quickReplies,
    required Color panelBg,
    required Color hairline,
    required bool dark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      decoration: BoxDecoration(
        color: panelBg,
        border: Border(top: BorderSide(color: hairline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: quickReplies.map((template) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: OutlinedButton(
                onPressed: () {
                  _messageCtrl.text = template;
                  _messageCtrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: _messageCtrl.text.length),
                  );
                  setState(() => _composerError = null);
                  _inputFocusNode.requestFocus();
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  side: BorderSide(
                    color: dark
                        ? SwissColors.adminControlBorder
                        : SwissColors.borderHairline,
                  ),
                ),
                child: Text(
                  template,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.sans(
                    size: 11,
                    weight: FontWeight.w600,
                    color: dark
                        ? SwissColors.adminTextHigh
                        : SwissColors.inkSecondary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildComposer({
    required Color panelBg,
    required Color hairline,
    required Color inkHigh,
    required Color inkLow,
    required bool dark,
  }) {
    final bool hasText = _messageCtrl.text.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      color: panelBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_composerError != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                _composerError!,
                style: SwissTheme.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: dark
                      ? SwissColors.adminTextRose
                      : SwissColors.dangerRose,
                ),
              ),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageCtrl,
                  focusNode: _inputFocusNode,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onChanged: (_) => setState(() {
                    if (_composerError != null) _composerError = null;
                  }),
                  onSubmitted: (_) => _sendMessage(),
                  style: SwissTheme.sans(size: 13, color: inkHigh),
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan in-app di sini...',
                    hintStyle: SwissTheme.sans(size: 12.5, color: inkLow),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: hasText ? () => _sendMessage() : null,
                  icon: const Icon(Icons.send_rounded, size: 17),
                  label: const Text('Kirim'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
