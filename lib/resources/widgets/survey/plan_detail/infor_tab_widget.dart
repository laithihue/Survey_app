import 'package:flutter/material.dart';

import '../../../../app/models/response/investigation_list.dart';
import '../../../../app/models/response/progress.dart';

class InforTab extends StatelessWidget {
  const InforTab({super.key, required this.keHoach});

  final InvestigationListResponse keHoach;
  @override
  Widget build(BuildContext context) {
    final int daThuThap = keHoach.dsDoituong!.fold(
      0,
      (sum, dt) => sum + (dt.resultCount ?? 0),
    );
    final int tongChiTieu = keHoach.dsDoituong!.fold(
      0,
      (sum, dt) => sum + (dt.chiTieu ?? 0),
    );
    final int chuaThuThap = tongChiTieu - daThuThap;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Khối 0: Thông tin tổng quan về kế hoạch
          _buildSectionTitle('Thống kê'),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoRow(
                    Icons.check_circle_outline,
                    'Đã thu thập',
                    '$daThuThap',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.pending_actions_outlined,
                    'Chưa thu thập',
                    '$chuaThuThap',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.pending_actions_outlined,
                    'Tổng chỉ tiêu',
                    '$tongChiTieu',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Khối 1: Thông tin kế hoạch điều tra
          _buildSectionTitle('Thông tin kế hoạch'),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoRow(
                    Icons.tag,
                    'Mã số kế hoạch (ID)',
                    '#${keHoach.id}',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.assignment_outlined,
                    'Tên kế hoạch',
                    keHoach.name ?? 'Chưa có',
                    isMultiLine: true,
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.description_outlined,
                    'Mô tả chi tiết',
                    keHoach.description ?? 'Không có mô tả cho kế hoạch này.',
                    isMultiLine: true,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Khối 2: Thông tin dự án liên quan
          _buildSectionTitle('Thông tin dự án'),
          const SizedBox(height: 8),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildInfoRow(
                    Icons.fingerprint,
                    'ID Dự án',
                    '${keHoach.duan?.id ?? "N/A"}',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.folder_open,
                    'Mã dự án',
                    keHoach.duan?.maDuan ?? 'N/A',
                  ),
                  const Divider(height: 24),
                  _buildInfoRow(
                    Icons.analytics_outlined,
                    'Tên dự án',
                    keHoach.duan?.tenDuan ?? 'N/A',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget tạo tiêu đề phân khu (Section)
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  // Widget tạo từng dòng thông tin chi tiết
  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    bool isMultiLine = false,
  }) {
    return Row(
      crossAxisAlignment: isMultiLine
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 20, color: Colors.blueAccent),
        const SizedBox(width: 12),
        Expanded(
          child: isMultiLine
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
