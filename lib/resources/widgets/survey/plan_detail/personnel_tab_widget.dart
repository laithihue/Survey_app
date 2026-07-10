import 'package:flutter/material.dart';

import '../../../../app/models/response/investigation_list.dart';

class PersonnelTab extends StatelessWidget {
  const PersonnelTab({super.key, required this.keHoach});
  final InvestigationListResponse keHoach;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (keHoach.dsNhansu == null || keHoach.dsNhansu!.isEmpty)
            const Text('Không có nhân sự nào.')
          else
            ListView.builder(
              shrinkWrap:
                  true, // Bắt buộc phải có khi lồng ListView trong SingleChildScrollView
              physics: const NeverScrollableScrollPhysics(),
              itemCount: keHoach.dsNhansu!.length,
              itemBuilder: (context, dtIndex) {
                final nhanSu = keHoach.dsNhansu![dtIndex];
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nhanSu.userName ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(nhanSu.email ?? ''),
                            Text(nhanSu.phoneNumber ?? ''),
                          ],
                        ),
                      ),
                      Icon(Icons.phone),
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
