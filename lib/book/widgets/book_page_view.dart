import 'package:flutter/material.dart';

class BookPageView extends StatelessWidget {
  const BookPageView({
    super.key,
    required this.passwordController,
    required this.isLoading,
    required this.isBookLoading,
    required this.isDownloading,
    required this.isBatchDownloading,
    required this.tags,
    required this.selectedCategory,
    required this.selectedType,
    required this.selectedPage,
    required this.lastDownloadTrace,
    required this.batchTotal,
    required this.batchDone,
    required this.batchSuccess,
    required this.batchFailed,
    required this.batchSkipped,
    required this.batchCurrentTitle,
    required this.batchLogs,
    required this.errorText,
    required this.catalog,
    required this.onTagTap,
    required this.onPrevPage,
    required this.onNextPage,
    required this.onDownloadCurrentPage,
    required this.onOpenBook,
  });

  final TextEditingController passwordController;
  final bool isLoading;
  final bool isBookLoading;
  final bool isDownloading;
  final bool isBatchDownloading;
  final List<Map<String, String>> tags;
  final String? selectedCategory;
  final String selectedType;
  final int selectedPage;
  final List<String> lastDownloadTrace;
  final int batchTotal;
  final int batchDone;
  final int batchSuccess;
  final int batchFailed;
  final int batchSkipped;
  final String batchCurrentTitle;
  final List<String> batchLogs;
  final String? errorText;
  final List<Map<String, String>> catalog;
  final ValueChanged<Map<String, String>> onTagTap;
  final VoidCallback onPrevPage;
  final VoidCallback onNextPage;
  final VoidCallback onDownloadCurrentPage;
  final ValueChanged<Map<String, String>> onOpenBook;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 50,
            width: double.infinity,
            color: Colors.black45,
          ),
          const SizedBox(height: 8),
          if (tags.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(8),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((tag) {
                    final slug = tag['slug'] ?? '';
                    final title = tag['title'] ?? slug;
                    final selected = slug == selectedCategory && (tag['type'] ?? 'category') == selectedType;
                    return ActionChip(
                      onPressed: () {
                        if (isLoading) return;
                        onTagTap(tag);
                      },
                      label: Text(
                        title,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected ? Colors.orange[800] : Colors.grey[800],
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                      backgroundColor: selected ? Colors.orange[100] : Colors.grey[100],
                      side: BorderSide(
                        color: selected ? Colors.orange[300]! : Colors.grey[300]!,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Expanded(
              child: catalog.isEmpty
                  ? const Center(child: Text('暂无数据'))
                  : GridView.builder(
                    padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 10,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 0.7,
                      ),
                      itemCount: catalog.length,
                      itemBuilder: (_, i) {
                        final book = catalog[i];
                        return InkWell(
                          onTap: () => onOpenBook(book),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 8,
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                    child: (book['cover'] ?? '').isEmpty
                                        ? Container(
                                            color: Colors.grey[200],
                                            alignment: Alignment.center,
                                            child: const Icon(Icons.menu_book_outlined, color: Colors.grey),
                                          )
                                        : Image.network(
                                            book['cover']!,
                                            width: double.infinity,
                                            fit: BoxFit.fill,
                                            errorBuilder: (_, __, ___) => Container(
                                              color: Colors.grey[200],
                                              alignment: Alignment.center,
                                              child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
                                            ),
                                          ),
                                  ),
                                ),
                               Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            book['title'] ?? '',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                        if ((book['downloaded'] ?? '0') == '1')
                                          Container(
                                            margin: const EdgeInsets.only(left: 6),
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.green[50],
                                              borderRadius: BorderRadius.circular(10),
                                              border: Border.all(color: Colors.green[300]!),
                                            ),
                                            child: Text(
                                              '已下载',
                                              style: TextStyle(fontSize: 10, color: Colors.green[700]),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (isBatchDownloading || batchDone > 0) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isBatchDownloading) const LinearProgressIndicator(minHeight: 6),
                    const SizedBox(height: 6),
                    Text(
                      '批量下载：$batchDone/$batchTotal，成功 $batchSuccess，失败 $batchFailed'
                      '，跳过 $batchSkipped'
                      '${batchCurrentTitle.isNotEmpty ? '，当前：$batchCurrentTitle' : ''}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    if (batchLogs.isNotEmpty)
                      SizedBox(
                        height: 72,
                        child: ListView(
                          children: batchLogs
                              .take(8)
                              .toList()
                              .reversed
                              .map((e) => Text(e, style: const TextStyle(fontSize: 11, color: Colors.black87)))
                              .toList(),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
            Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: isLoading || isBatchDownloading || isDownloading || catalog.isEmpty
                      ? null
                      : onDownloadCurrentPage,
                  child: Text(isBatchDownloading ? '批量下载中...' : '下载当前页'),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: isLoading || selectedPage <= 1 ? null : onPrevPage,
                  child: const Text('上一页'),
                ),
                const SizedBox(width: 8),
                Text('第 $selectedPage 页'),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: isLoading ? null : onNextPage,
                  child: const Text('下一页'),
                ),
              ],
            )),
        ],
      ),
    );
  }
}
