import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class MessageInput extends StatelessWidget {
  final TextEditingController? controller;
  final VoidCallback? onSendPressed;
  final VoidCallback? onMicPressed;

  const MessageInput({
    super.key,
    this.controller,
    this.onSendPressed,
    this.onMicPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -1),
            blurRadius: 5,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.mic, color: AppColors.primary),
              onPressed: onMicPressed,
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: AppDecorations.messageInputDecoration,
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Message here...',
                    hintStyle: TextStyle(color: AppColors.textSecondary),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primary),
              onPressed: onSendPressed,
            ),
          ],
        ),
      ),
    );
  }
}
