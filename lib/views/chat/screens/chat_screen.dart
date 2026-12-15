import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../viewmodels/auth_viewmodel.dart';
import '../../../viewmodels/chat_viewmodel.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/typing_indicator.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollCtrl = ScrollController();
  int _lastItemCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userId = context.read<AuthViewModel>().user?.uid;
      if (userId != null) {
        context.read<ChatViewModel>().initialize(userId);
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!mounted || !_scrollCtrl.hasClients) return;
    _scrollCtrl.animateTo(
      _scrollCtrl.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Text('AI hỏi đáp sức khỏe', style: AppTextStyles.titleMedium),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Xóa cuộc trò chuyện'),
                content: const Text('Bạn có chắc muốn xóa lịch sử chat không?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                  TextButton(
                    onPressed: () {
                      context.read<ChatViewModel>().clearChat();
                      Navigator.pop(context);
                    },
                    child: const Text('Xóa', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatViewModel>(
              builder: (_, chat, child) {
                if (chat.messages.isEmpty) {
                  _lastItemCount = 0;
                  return _buildEmptyState();
                }
                final itemCount = chat.messages.length + (chat.isTyping ? 1 : 0);
                if (itemCount != _lastItemCount) {
                  _lastItemCount = itemCount;
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                }
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: itemCount,
                  itemBuilder: (_, i) {
                    if (chat.isTyping && i == chat.messages.length) return const TypingIndicator();
                    return ChatBubble(message: chat.messages[i]);
                  },
                );
              },
            ),
          ),
          ChatInput(onSend: (text) {
            context.read<ChatViewModel>().sendMessage(text);
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.coloredShadow(AppColors.primary),
              ),
              child: const Icon(Icons.smart_toy_rounded, size: 38, color: Colors.white),
            ),
            const SizedBox(height: 18),
            Text('Xin chào! Tôi là AI Sức Khỏe', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Tôi có thể giải đáp kiến thức sức khỏe, chế độ ăn, tập luyện và sinh hoạt lành mạnh.',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: const [
                _SuggestionChip('BMI của tôi bao nhiêu là chuẩn?'),
                _SuggestionChip('Làm sao để uống đủ nước mỗi ngày?'),
                _SuggestionChip('Cách giảm mỡ bụng an toàn hiệu quả'),
                _SuggestionChip('Thực đơn lành mạnh cho bữa tối'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String text;
  const _SuggestionChip(this.text);
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<ChatViewModel>().sendMessage(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
          boxShadow: AppColors.softShadow,
        ),
        child: Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.primaryDark,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
