import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/book_service.dart';

class BookDetailDialog extends StatelessWidget {
  const BookDetailDialog({
    super.key,
    required this.fallbackTitle,
    required this.detail,
    required this.onDownload,
    required this.downloadStatusListenable,
  });

  final String fallbackTitle;
  final BookDetailData detail;
  final ValueChanged<String> onDownload;
  final ValueListenable<String?> downloadStatusListenable;

  @override
  Widget build(BuildContext context) {
    final title = detail.title.trim().isNotEmpty ? detail.title : fallbackTitle;
    final intro = detail.intro.trim().isNotEmpty ? detail.intro : '暂无简介';

    return ValueListenableBuilder<String?>(
      valueListenable: downloadStatusListenable,
      builder: (context, status, _) {
        final isDownloading = status != null && status.isNotEmpty;
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(intro),
                  const SizedBox(height: 12),
                  if (isDownloading) ...[
                    const LinearProgressIndicator(minHeight: 6),
                    const SizedBox(height: 6),
                    Text(status, style: const TextStyle(fontSize: 12, color: Colors.black87)),
                    const SizedBox(height: 12),
                  ],
                  const Text('下载链接：', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  ...detail.links.map((u) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              u,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: isDownloading ? null : () => onDownload(u),
                            child: const Text('下载'),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }
}
