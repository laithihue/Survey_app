import 'package:flutter/material.dart';
import 'package:survey_app/app/models/response/marker_response.dart';

class MarkerDetailDialog extends StatelessWidget {
  final MarkerResponse data;
  final String fullImageUrl;

  const MarkerDetailDialog({
    Key? key,
    required this.data,
    required this.fullImageUrl,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0)),
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // --- HEADER TIÊU ĐỀ ---
            _buildHeader(context),

            // --- NỘI DUNG CHÍNH (Bảng & Ảnh) ---
            Flexible(child: _buildTable()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Thông tin phiếu điều tra",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          IconButton(
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.close, color: Colors.black54),
            onPressed: () =>
                //Navigator.of(context).pop(),
                Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    //dynamic token = Auth.data(field: 'token');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              child: const Text(
                "Ảnh thực địa",
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // Giới hạn chiều cao cho khu vực hiển thị ảnh (ví dụ: cố định 200px)
            SizedBox(
              height: 150,
              child: fullImageUrl.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          fullImageUrl,
                          //Uri.encodeFull(fullImageUrl),
                          //"https://dtn.vggisopen.com/_images/media/0dc0b4af3729770d2f59e67bd6064abb.png",

                          //"https://picsum.photos/250?image=9",
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),
                    )
                  : Container(
                      margin: const EdgeInsets.all(4.0),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(child: Text("Không có ảnh")),
                    ),
            ),
          ],
        ),

        const Divider(height: 20, thickness: 1),

        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4.0),
            child: SingleChildScrollView(
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(4),
                  1: FlexColumnWidth(4),
                },
                border: TableBorder.all(color: Colors.grey[300]!, width: 0.5),
                children: [
                  _buildTableHeader("Thuộc tính", "Giá trị"),
                  ...data.rawData?.entries.map((entry) {
                        String displayValue = entry.value.toString();
                        if (entry.value is bool) {
                          displayValue = entry.value ? "Có" : "Không";
                        }
                        return _buildTableRow(entry.key, displayValue);
                      }).toList() ??
                      [],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildTableHeader(String col1, String col2) {
    return TableRow(
      //backgroundColor: Colors.grey[50],
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            col1,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            col2,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
      ],
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
