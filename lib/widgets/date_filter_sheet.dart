import 'package:flutter/material.dart';

import '../constants.dart';
import '../l10n/l10n.dart';
import '../services/camera_api.dart';
import '../theme/olympus_theme.dart';

class DateFilterSheet extends StatefulWidget {
  final List<CameraFile> files;
  final String? selectedDate;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final void Function(String?) onDateSelected;
  final void Function(DateTime?, DateTime?) onRangeSelected;
  final VoidCallback onClear;

  const DateFilterSheet({
    super.key,
    required this.files,
    this.selectedDate,
    this.dateFrom,
    this.dateTo,
    required this.onDateSelected,
    required this.onRangeSelected,
    required this.onClear,
  });

  @override
  State<DateFilterSheet> createState() => _DateFilterSheetState();
}

class _DateFilterSheetState extends State<DateFilterSheet> {
  DateTime? _from;
  DateTime? _to;

  @override
  void initState() {
    super.initState();
    _from = widget.dateFrom;
    _to = widget.dateTo;
  }

  Future<void> _pickDate(bool isFrom) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? (_from ?? now) : (_to ?? now),
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _from = picked;
        } else {
          _to = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uniqueDates = CameraApi.getUniqueDates(widget.files);
    final maxHeight = MediaQuery.of(context).size.height * 0.75;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: OlympusPalette.mutedText,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.filterByDate,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                _DateTile(
                  label: context.l10n.allDates,
                  count: widget.files.length,
                  active: widget.selectedDate == null && _from == null,
                  onTap: () => widget.onDateSelected(null),
                ),
                ...uniqueDates.map((d) {
                  final count = CameraApi.filterByDate(widget.files, d).length;
                  return _DateTile(
                    label: d,
                    count: count,
                    active: widget.selectedDate == d,
                    onTap: () => widget.onDateSelected(d),
                  );
                }),
                const SizedBox(height: 16),
                const Divider(color: kBorderColor),
                const SizedBox(height: 8),
                Text(
                  context.l10n.dateRange,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: OlympusPalette.secondaryText,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(true),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: OlympusPalette.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          _from != null
                              ? _from.toString().substring(0, 10)
                              : context.l10n.from,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        '—',
                        style: TextStyle(color: OlympusPalette.mutedText),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _pickDate(false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: OlympusPalette.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          _to != null
                              ? _to.toString().substring(0, 10)
                              : context.l10n.to,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_from != null || _to != null) ...[
                  ElevatedButton(
                    onPressed: () => widget.onRangeSelected(_from, _to),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      '${context.l10n.applyRange}'
                      '${_from != null && _to != null ? ' (${CameraApi.filterByDateRange(widget.files, _from, _to).length} ${context.l10n.files})' : ''}',
                      style: const TextStyle(color: OlympusPalette.onCoral),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: active
              ? OlympusPalette.coral.withValues(alpha: 0.12)
              : OlympusPalette.card,
          border: Border.all(
            color: active ? OlympusPalette.coral : OlympusPalette.border,
            width: active ? 1.2 : 0.7,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 15)),
            Text(
              "$count ${context.l10n.files}",
              style: const TextStyle(
                fontSize: 13,
                color: OlympusPalette.mutedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
