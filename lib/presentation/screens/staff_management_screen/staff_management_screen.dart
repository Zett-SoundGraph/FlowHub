import 'package:flowhub/core/theme/app_theme.dart';
import 'package:flowhub/domain/entities/index.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_cubit.dart';
import 'package:flowhub/presentation/cubit/store_operation/store_operation_state.dart';
import 'package:flowhub/presentation/widgets/flowhub_sub_screen_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Staff Management: the staff picked in the DUMP popup. Kept on this Hub
/// for now; what else staff management needs is still to be agreed.
///
/// Needs [StoreOperationCubit] above it.
class StaffManagementScreen extends StatefulWidget {
  const StaffManagementScreen({super.key});

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen> {
  static const Color _textColor = Color(0xFF1A1C1E);
  static const Color _subTextColor = Color(0xFF5C646C);
  static const Color _accent = Color(0xFFA37B42);

  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _add(StoreOperationCubit cubit) async {
    await cubit.addStaff(_nameController.text);
    _nameController.clear();
  }

  Future<void> _confirmRemove(
    BuildContext context,
    StoreOperationCubit cubit,
    Staff staff,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('Remove ${staff.name}?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await cubit.removeStaff(staff.id);
  }

  @override
  Widget build(BuildContext context) {
    final double scale = FlowHubScale.of(context);
    return FlowHubSubScreenScaffold(
      scale: scale,
      title: 'Staff Management',
      headerIconAsset: 'assets/images/flowhub.png',
      headerIconWidth: 37,
      headerIconHeight: 30,
      headerIconLeft: 56,
      headerTitleGap: 48,
      body: BlocBuilder<StoreOperationCubit, StoreOperationState>(
        builder: (BuildContext context, StoreOperationState state) {
          final StoreOperationCubit cubit = context.read<StoreOperationCubit>();
          return Padding(
            padding: EdgeInsets.fromLTRB(48 * scale, 40 * scale, 48 * scale, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Staff',
                  style: _style(scale, 36, FontWeight.w700, _textColor),
                ),
                SizedBox(height: 8 * scale),
                Text(
                  'Staff added here can be picked when a DUMP reason is '
                  'recorded.',
                  style: _style(scale, 24, FontWeight.w400, _subTextColor),
                ),
                SizedBox(height: 32 * scale),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        maxLength: 40,
                        style: _style(scale, 30, FontWeight.w400, _textColor),
                        decoration: InputDecoration(
                          hintText: 'Staff name',
                          counterText: '',
                          border: const OutlineInputBorder(),
                          hintStyle:
                              _style(scale, 30, FontWeight.w400, _subTextColor),
                        ),
                        onSubmitted: (_) => _add(cubit),
                      ),
                    ),
                    SizedBox(width: 24 * scale),
                    SizedBox(
                      width: 200 * scale,
                      height: 88 * scale,
                      child: ElevatedButton(
                        onPressed: () => _add(cubit),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16 * scale),
                          ),
                        ),
                        child: Text(
                          'Add',
                          style:
                              _style(scale, 32, FontWeight.w700, Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                if (state.errorMessage != null) ...<Widget>[
                  SizedBox(height: 16 * scale),
                  Text(
                    'Not saved: ${state.errorMessage}',
                    style: _style(
                      scale,
                      24,
                      FontWeight.w400,
                      FlowHubColors.cancelRed,
                    ),
                  ),
                ],
                SizedBox(height: 32 * scale),
                Expanded(
                  child: !state.isLoaded
                      ? const Center(child: CircularProgressIndicator())
                      : state.staff.isEmpty
                          ? Text(
                              'No staff yet.',
                              style: _style(
                                scale,
                                28,
                                FontWeight.w400,
                                _subTextColor,
                              ),
                            )
                          : ListView.separated(
                              itemCount: state.staff.length,
                              separatorBuilder: (_, __) => const Divider(
                                height: 1,
                                color: FlowHubColors.divider,
                              ),
                              itemBuilder: (BuildContext context, int index) {
                                final Staff staff = state.staff[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    staff.name,
                                    style: _style(
                                      scale,
                                      30,
                                      FontWeight.w400,
                                      _textColor,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    iconSize: 40 * scale,
                                    icon: const Icon(Icons.delete_outline),
                                    color: _subTextColor,
                                    onPressed: () =>
                                        _confirmRemove(context, cubit, staff),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static TextStyle _style(
    double scale,
    double size,
    FontWeight weight,
    Color color,
  ) =>
      TextStyle(
        fontFamily: flowhubFontFamily,
        // Korean names: LineSeedJP has no Hangul.
        fontFamilyFallback: flowhubFontFallback,
        fontWeight: weight,
        fontSize: size * scale,
        height: 1.4,
        letterSpacing: -0.01 * size * scale,
        color: color,
      );
}
