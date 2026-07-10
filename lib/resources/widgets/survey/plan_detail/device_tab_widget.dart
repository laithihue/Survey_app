import 'package:flutter/material.dart';

import '../../../../app/models/response/investigation_list.dart';

class DeviceTab extends StatelessWidget {
  const DeviceTab({super.key, required this.keHoach});
  final InvestigationListResponse keHoach;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (keHoach.dsThietbi == null || keHoach.dsThietbi!.isEmpty)
            const Text('Không có thiết bị nào.')
          else
            ListView.builder(
              shrinkWrap:
                  true, // Bắt buộc phải có khi lồng ListView trong SingleChildScrollView
              physics: const NeverScrollableScrollPhysics(),
              itemCount: keHoach.dsThietbi!.length,
              itemBuilder: (context, dtIndex) {
                final thietBi = keHoach.dsThietbi![dtIndex];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.devices),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              thietBi.name ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(thietBi.description ?? ''),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
