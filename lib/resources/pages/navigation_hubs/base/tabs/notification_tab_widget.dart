import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/notification.dart';

import '../../../../../app/models/body_params/notification_list_.dart';
import '../../../../../app/models/extends/rest_paged_data.dart';
import '../../../../../app/models/extends/rest_status.dart';
import '../../../../../app/networking/common_api_service.dart';

class NotificationTab extends NyStatefulWidget {
  static RouteView path = ("/notificationtab", (_) => NotificationTab());

  NotificationTab({super.key}) : super(child: () => _NotificationTabState());
}

class _NotificationTabState extends NyPage<NotificationTab> {
  List<NotificationListResponse> _notifiList = [];

  @override
  get init => () async {
    RestPagedData<NotificationListResponse>? response =
        await api<CommonApiService>(
          (request) => request.getNotificationList(NotificationListParams()),
        );

    _notifiList = response?.data ?? [];
  };

  @override
  Widget view(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildContent());
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Thông báo'),
      centerTitle: true,
      elevation: 0.5,
      actions: [
        IconButton(
          icon: const Icon(Icons.done_all),
          tooltip: 'Đánh dấu tất cả đã đọc',
          onPressed: () async {
            // Xử lý gọi API đánh dấu đã đọc nếu có
            if (_notifiList.isEmpty) {
              showToastInfo(title: "Không có thông báo nào để đánh dấu đọc");
              return;
            }
            if (_notifiList.every(
              (notification) => notification.isRead == true,
            )) {
              showToastInfo(title: "Tất cả thông báo đã được đánh dấu đọc");
              return;
            }
            await api<CommonApiService>(
                  (request) => request.seenAllNotification(),
                )
                .then((result) {
                  if (result.status == ResponseStatus.OK) {
                    setState(() {
                      for (var notification in _notifiList) {
                        notification.isRead = true;
                      }
                    });
                    showToastSuccess(title: "Đã đánh dấu đọc tất cả");
                  } else {
                    showToastDanger(
                      title: "Đánh dấu đọc tất cả thất bại",
                      description: result.metadata.toString(),
                    );
                  }
                })
                .catchError((error) {
                  showToastDanger(
                    title: "Đánh dấu đọc tất cả thất bại",
                    description: error.toString(),
                  );
                });
          },
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_notifiList.isEmpty) {
      return const Center(child: Text('Không có thông báo nào.'));
    }

    return ListView.builder(
      itemCount: _notifiList.length,
      itemBuilder: (context, index) {
        final notification = _notifiList[index];

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: InkWell(
            onTap: () {
              // Xử lý khi người dùng nhấn vào thông báo
              if (notification.isRead == false) {
                api<CommonApiService>(
                      (request) =>
                          request.readNotification(notification.id ?? 0),
                    )
                    .then((result) {
                      if (result.status == ResponseStatus.OK) {
                        setState(() {
                          notification.isRead = true;
                        });
                      } else {
                        showToastDanger(
                          title: "Đánh dấu đọc thất bại",
                          description: result.metadata.toString(),
                        );
                      }
                    })
                    .catchError((error) {
                      showToastDanger(
                        title: "Đánh dấu đọc thất bại",
                        description: error.toString(),
                      );
                    });
              }
              showToastSuccess(
                title: "Đã đọc thông báo ID: ${notification.id}",
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Hiển thị ID thông báo hình tròn bên trái
                  CircleAvatar(
                    backgroundColor: Colors.blue.shade50,
                    radius: 20,
                    child: Text(
                      '#${notification.id ?? ''}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // 2. Phần nội dung chính (Name, Content, Created At)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hiển thị NAME (Tiêu đề)
                        Text(
                          notification.name ?? 'Không có tiêu đề',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Hiển thị CONTENT (Nội dung)
                        Text(
                          notification.content ?? 'Không có nội dung',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),

                        // Hiển thị CREATED_AT_STRING (Thời gian)
                        Text(
                          notification.createdAtString ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 3. Icon trạng thái đọc/chưa đọc bên phải ngoài cùng
                  Icon(
                    notification.isRead == true
                        ? Icons.mark_email_read
                        : Icons.mark_email_unread,
                    color: notification.isRead == true
                        ? Colors.green
                        : Colors.red,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
