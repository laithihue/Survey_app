import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/dynamic_form.dart';

import '../../../app/controllers/form_controller.dart';

class InforFormTab extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final List<FormFieldGroups> groups;
  final List<FormFields> firstGroup;
  final FormController controller;
  const InforFormTab({
    super.key,
    required this.formKey,
    required this.groups,
    required this.firstGroup,
    required this.controller,
  });

  @override
  createState() => _InforFormTabState();
}

class _InforFormTabState extends NyState<InforFormTab>
    with TickerProviderStateMixin {
  TabController? _tabController;

  final Map<String, DateTime> _selectedDates = {};
  //final _formKey = GlobalKey<FormState>();
  bool get wantKeepAlive => true;

  @override
  get init => () {
    _tabController = TabController(
      length: widget.groups.length + 1,
      vsync: this,
    );

    widget.controller.infoData = widget.controller.infoData;
  };

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget view(BuildContext context) {
    List<FormFieldGroups> groups = widget.groups;
    List<FormFields> firstGroup = widget.firstGroup;

    return Column(
      children: [
        Material(
          color: Theme.of(context).cardColor,
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              const Tab(text: "Thông tin chung"),
              ...groups
                  .map((group) => Tab(text: group.name ?? "Nhóm"))
                  .toList(),
            ],
          ),
        ),
        Expanded(
          child: Form(
            key: widget.formKey,
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Nhóm đầu tiên
                _buildGroupFieldsList(firstGroup),

                ...groups.map((group) => _buildGroupFieldsList(group.fields)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupFieldsList(List<dynamic>? fieldList) {
    final fields = fieldList ?? [];
    if (fields.isEmpty) {
      return const Center(child: Text("Ko có trường nhập liệu"));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: fields.length,
      itemBuilder: (context, index) {
        final field = fields[index];
        final columnInfo = field.column;

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${field.label ?? columnInfo?.nameVn ?? ''} ${columnInfo?.require == true ? '*' : ''}",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              _buildDynamicInputField(columnInfo),
            ],
          ),
        );
      },
    );
  }

  /// Hàm cốt lõi: Phân tích dataType để trả về Widget Input tương ứng (Text, Dropdown, Số, Date...)
  /// ==== THÊM MỚI: mọi nhánh giờ đều đọc giá trị cũ từ infoData để prefill ====
  Widget _buildDynamicInputField(FormColumn? column) {
    if (column == null) return const SizedBox();

    final String fieldKey = column.columnName ?? '';
    final dynamic existingValue = widget.controller.infoData[fieldKey];

    final bool isRequired = column.require == true;
    final String labelName = column.nameVn ?? 'trường này';
    // 1. Danh mục lựa chọn (Lookup)
    if (column.hasCategory == true && column.lookupTableId != null) {
      return DropdownButtonFormField<String>(
        decoration: _inputDecoration(column),
        initialValue: existingValue?.toString(),
        items:
            const [], // Bạn đổ danh sách option (từ column.lookupData) vào đây

        validator: (value) {
          if (isRequired && (value == null || value.toString().isEmpty)) {
            return "Vui lòng chọn $labelName";
          }
          return null;
        },
        onChanged: column.readonly == true
            ? null
            : (value) {
                widget.controller.infoData[fieldKey] = value;
              },
      );
    }

    final dataType = column.dataType?.toLowerCase() ?? '';
    switch (dataType) {
      case "serial":
      case "uuid":
        return TextFormField(
          initialValue: existingValue?.toString(),
          readOnly: true,
          decoration: _inputDecoration(column),
          onChanged: (value) => {widget.controller.infoData[fieldKey] = value},
        );

      case "character varying":
      case "text":
      case "varchar":
      case "string":
        return TextFormField(
          initialValue: existingValue?.toString(),
          maxLines: (column.characterMaxLength ?? 0) > 255 ? 3 : 1,
          readOnly: column.readonly ?? false,
          maxLength: column.characterMaxLength,
          decoration: _inputDecoration(column),
          validator: (value) {
            if (isRequired && (value == null || value.toString().isEmpty)) {
              return "Vui lòng chọn $labelName";
            }
            return null;
          },
          onChanged: (value) => {widget.controller.infoData[fieldKey] = value},
        );

      case "double precision":
      case "numeric":
      case "real":
      case "integer":
      case "bigint":
      case "smallint":
        return TextFormField(
          initialValue: existingValue?.toString(),
          keyboardType: TextInputType.number,
          readOnly: column.readonly ?? false,
          decoration: _inputDecoration(column),
          validator: (value) {
            if (isRequired && (value == null || value.toString().isEmpty)) {
              return "Vui lòng chọn $labelName";
            }
            return null;
          },
          onChanged: (value) => {
            widget.controller.infoData[fieldKey] = num.tryParse(value) ?? value,
          },
        );

      case "timestamp without time zone":
      case "timestamp with time zone":
      case "date":
        // ==== THÊM MỚI: nạp ngày cũ (nếu có) vào _selectedDates đúng 1 lần ====
        if (!_selectedDates.containsKey(fieldKey) && existingValue != null) {
          final parsed = DateTime.tryParse(existingValue.toString());
          if (parsed != null) _selectedDates[fieldKey] = parsed;
        }
        final DateTime? currentDate = _selectedDates[fieldKey];
        final TextEditingController dateController = TextEditingController(
          text: currentDate != null
              ? "${currentDate.day}/${currentDate.month}/${currentDate.year}"
              : '',
        );
        return TextFormField(
          controller: dateController,
          readOnly: true,
          decoration: _inputDecoration(
            column,
          ).copyWith(suffixIcon: const Icon(Icons.calendar_today, size: 20)),
          onTap: () async {
            final DateTime? picked = await showDatePicker(
              context: context,
              initialDate: currentDate ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setState(() {
                _selectedDates[fieldKey] = picked;
              });
              widget.controller.infoData[fieldKey] = picked.toIso8601String();
            }
          },
        );

      default:
        return TextFormField(
          initialValue: existingValue?.toString(),
          readOnly: column.readonly ?? false,
          decoration: _inputDecoration(column),
        );
    }
  }

  InputDecoration _inputDecoration(FormColumn column) {
    return InputDecoration(
      filled: column.readonly == true,
      fillColor: column.readonly == true ? Colors.grey.shade100 : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
