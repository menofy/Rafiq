// import 'dart:async';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:rafiq_app/core/di/injection_container.dart';
// import 'package:rafiq_app/core/extensions/theme_extensions.dart';
// import 'package:rafiq_app/core/models/domain_models.dart';
// import 'package:rafiq_app/core/models/extended_models.dart';
// import 'package:rafiq_app/features/specialist/data/services/services.dart';
// import 'package:rafiq_app/core/services/auth_storage.dart';
// import 'package:rafiq_app/core/services/children_service.dart';
// import 'package:rafiq_app/core/services/messages_service.dart';
// import 'package:rafiq_app/core/services/parent_profile_service.dart';
// import 'package:rafiq_app/core/theme/app_colors.dart';
// import 'package:rafiq_app/core/theme/app_tokens.dart';
// import 'package:rafiq_app/shared/widgets/shared_widgets.dart';
// import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_shared_widgets.dart';

// class SpecialistLiveAppointmentPage extends StatefulWidget {
//   const SpecialistLiveAppointmentPage({
//     super.key,
//     required this.appointment,
//     required this.childId,
//   });

//   final Appointment appointment;
//   final String childId;

//   @override
//   State<SpecialistLiveAppointmentPage> createState() =>
//       _SpecialistLiveAppointmentPageState();
// }

// class _SpecialistLiveAppointmentPageState
//     extends State<SpecialistLiveAppointmentPage> with WidgetsBindingObserver {
//   final AppointmentsService _appointmentsService = sl<AppointmentsService>();
//   final ChildrenService _childrenService = sl<ChildrenService>();
//   final MessagesService _messagesService = sl<MessagesService>();
//   final ParentProfileService _parentProfileService = ParentProfileService();
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _chatScrollController = ScrollController();

//   late final String _currentUserId;

//   Timer? _refreshTimer;
//   Child? _child;
//   String _receiverUserId = '';
//   List<MessageItem> _messages = const [];
//   bool _isMessagesLoading = true;
//   bool _isSending = false;
//   bool _isCompleting = false;
//   String? _messagesError;

//   DateTime get _scheduledAt => widget.appointment.scheduledAtUtc.toLocal();

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _currentUserId = AuthStorage().getUserId() ?? '';
//     _prepareSession();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {}

//   Future<void> _prepareSession() async {
//     await _requestMediaPermissions();
//     if (!mounted) return;
//     await _initializePage();
//   }

//   Future<void> _requestMediaPermissions() async {
//     if (kIsWeb) return;

//     try {
//       await Permission.camera.request();
//       await Permission.microphone.request();
//     } on MissingPluginException {
//       debugPrint('permission_handler missing');
//     } catch (_) {}
//   }

//   Future<void> _initializePage() async {
//     await _loadChild();
//     await _refreshMessages(showLoader: true);
//     await _resolveReceiverUserId();
//   }

//   Future<void> _loadChild() async {
//     try {
//       final child =
//           await _childrenService.getChildById(childId: widget.childId);
//       if (!mounted) return;
//       setState(() {
//         _child = child;
//       });
//     } catch (_) {}
//   }

//   String _resolveReceiverFromMessages(List<MessageItem> items) {
//     for (final item in items) {
//       if (item.senderUserId.trim() != _currentUserId.trim()) {
//         return item.senderUserId.trim();
//       }
//       if (item.receiverUserId.trim() != _currentUserId.trim()) {
//         return item.receiverUserId.trim();
//       }
//     }
//     return '';
//   }

//   Future<void> _resolveReceiverUserId() async {
//     final resolvedFromMessages = _resolveReceiverFromMessages(_messages);
//     if (resolvedFromMessages.isNotEmpty) {
//       if (!mounted) return;
//       setState(() {
//         _receiverUserId = resolvedFromMessages;
//       });
//       return;
//     }

//     final parentProfileId = _child?.parentProfileId.trim() ?? '';
//     if (parentProfileId.isEmpty) return;

//     try {
//       final resolved = await _parentProfileService.getParentUserIdByProfileId(
//         parentProfileId: parentProfileId,
//       );

//       if (!mounted || resolved.trim().isEmpty) return;

//       setState(() {
//         _receiverUserId = resolved.trim();
//       });
//     } catch (_) {}
//   }

//   Future<void> _refreshMessages({bool showLoader = false}) async {
//     if (showLoader && mounted) {
//       setState(() {
//         _isMessagesLoading = true;
//         _messagesError = null;
//       });
//     }

//     try {
//       final result = await _messagesService.getMessagesByChild(
//         childId: widget.childId,
//         pageSize: 100,
//       );

//       final items = [...result.items]
//         ..sort((a, b) => a.sentAtUtc.compareTo(b.sentAtUtc));

//       if (!mounted) return;

//       setState(() {
//         _messages = items;
//         _isMessagesLoading = false;
//         _messagesError = null;
//       });

//       if (_receiverUserId.isEmpty) {
//         final resolved = _resolveReceiverFromMessages(items);
//         if (resolved.isNotEmpty) {
//           setState(() {
//             _receiverUserId = resolved;
//           });
//         }
//       }

//       _scrollToBottom();

//       _refreshTimer ??= Timer.periodic(
//         const Duration(seconds: 4),
//         (_) => _refreshMessages(),
//       );
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         _isMessagesLoading = false;
//         _messagesError = 'تعذر تحميل الرسائل الحالية.';
//       });
//     }
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!_chatScrollController.hasClients) return;
//       _chatScrollController.jumpTo(
//         _chatScrollController.position.maxScrollExtent,
//       );
//     });
//   }

//   Future<void> _sendMessage() async {
//     final text = _messageController.text.trim();

//     if (text.isEmpty || _isSending) return;

//     if (_receiverUserId.isEmpty) {
//       _showSnackBar('تعذر تحديد ولي الأمر لهذه المحادثة.');
//       return;
//     }

//     _messageController.clear();

//     setState(() {
//       _isSending = true;
//     });

//     try {
//       final sentMessage = await _messagesService.sendMessage(
//         childId: widget.childId,
//         receiverUserId: _receiverUserId,
//         content: text,
//       );

//       if (!mounted) return;

//       setState(() {
//         _messages = [..._messages, sentMessage]
//           ..sort((a, b) => a.sentAtUtc.compareTo(b.sentAtUtc));
//         _isSending = false;
//       });

//       _scrollToBottom();
//     } catch (_) {
//       if (!mounted) return;

//       setState(() {
//         _isSending = false;
//       });

//       _showSnackBar('تعذر إرسال الرسالة حالياً.');
//     }
//   }

//   Future<void> _completeAppointment() async {
//     if (_isCompleting) return;

//     setState(() {
//       _isCompleting = true;
//     });

//     try {
//       await _appointmentsService.completeAppointment(
//         appointmentId: widget.appointment.id,
//       );

//       if (!mounted) return;
//       Navigator.of(context).pop(true);
//     } catch (_) {
//       _showSnackBar('تعذر إنهاء الموعد حالياً.');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isCompleting = false;
//         });
//       }
//     }
//   }

//   void _showSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message)),
//     );
//   }

//   String _formatDate(DateTime value) {
//     return '${value.day}/${value.month}/${value.year}';
//   }

//   String _formatTime(DateTime value) {
//     return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _refreshTimer?.cancel();
//     _messageController.dispose();
//     _chatScrollController.dispose();
//     super.dispose();
//   }

//   Widget _buildHeader() {
//     return Column(
//       children: [
//         SpecialistTopBar(
//           title: 'الاستشارة المباشرة',
//           leadingIcon: Icons.arrow_forward_rounded,
//           onLeadingTap: () => Navigator.of(context).maybePop(),
//         ),
//         const SizedBox(height: AppSpacing.sm),
//         SpecialistSurfaceCard(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Row(
//                 children: [
//                   CircleAvatar(
//                     radius: 24,
//                     backgroundColor: AppColor.primarySoft,
//                     child: const Icon(
//                       Icons.medical_services_rounded,
//                       color: AppColor.primaryColor,
//                     ),
//                   ),
//                   const SizedBox(width: AppSpacing.sm),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.end,
//                       children: [
//                         Text(
//                           _child?.fullName ?? 'جلسة علاجية مباشرة',
//                           textAlign: TextAlign.right,
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                         const SizedBox(height: AppSpacing.xxs),
//                         Text(
//                           _child?.diagnosis?.trim().isNotEmpty == true
//                               ? _child!.diagnosis!
//                               : 'جلسة استشارة وتأهيل مباشرة داخل التطبيق.',
//                           textAlign: TextAlign.right,
//                           style: TextStyle(
//                             color: context.adaptiveTextSecondary,
//                             height: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: AppSpacing.sm),
//                   SpecialistStatusChip(
//                     label: widget.appointment.status.displayName,
//                     color: AppColor.primarySoft,
//                     textColor: AppColor.primaryColor,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: AppSpacing.md),
//               Wrap(
//                 alignment: WrapAlignment.end,
//                 spacing: AppSpacing.sm,
//                 runSpacing: AppSpacing.sm,
//                 children: [
//                   _SpecialistAppointmentInfoChip(
//                       label: 'التاريخ',
//                       value: _formatDate(_scheduledAt),
//                       icon: Icons.calendar_today_rounded),
//                   _SpecialistAppointmentInfoChip(
//                       label: 'الوقت',
//                       value: _formatTime(_scheduledAt),
//                       icon: Icons.access_time_rounded),
//                   _SpecialistAppointmentInfoChip(
//                       label: 'المدة',
//                       value: '${widget.appointment.durationMinutes} دقيقة',
//                       icon: Icons.timer_outlined),
//                   _SpecialistAppointmentInfoChip(
//                       label: 'الملاحظات',
//                       value: widget.appointment.notes?.trim().isNotEmpty == true
//                           ? widget.appointment.notes!
//                           : 'لا توجد',
//                       icon: Icons.note_alt_outlined),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMeetingSection() {
//     final roomId = 'rafiq_${widget.appointment.id}';
//     final userId = _currentUserId.isEmpty
//         ? DateTime.now().millisecondsSinceEpoch.toString()
//         : _currentUserId;

//     final userName = _child?.fullName ?? 'Rafiq User';

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         const Text(
//           'المقابلة المرئية',
//           textAlign: TextAlign.right,
//           style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
//         ),
//         const SizedBox(height: AppSpacing.sm),
//         Expanded(
//           child: SpecialistSurfaceCard(
//             padding: EdgeInsets.zero,
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(AppRadius.lg),
//               child: AppointmentMeetingView(
//                 roomId: roomId,
//                 userId: userId,
//                 userName: userName,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMessagesBody() {
//     if (_isMessagesLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (_messagesError != null && _messages.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               _messagesError!,
//               textAlign: TextAlign.center,
//               style: TextStyle(color: context.adaptiveTextSecondary),
//             ),
//             const SizedBox(height: AppSpacing.sm),
//             SpecialistOutlineButton(
//               label: 'إعادة المحاولة',
//               onPressed: () => _refreshMessages(showLoader: true),
//               icon: Icons.refresh_rounded,
//             ),
//           ],
//         ),
//       );
//     }

//     if (_messages.isEmpty) {
//       return Center(
//         child: Text(
//           'لا توجد رسائل بعد. ابدأ التنسيق مع ولي الأمر أثناء الجلسة.',
//           textAlign: TextAlign.center,
//           style: TextStyle(color: context.adaptiveTextSecondary),
//         ),
//       );
//     }

//     return ListView.builder(
//       controller: _chatScrollController,
//       padding: const EdgeInsets.only(bottom: AppSpacing.xs),
//       itemCount: _messages.length,
//       itemBuilder: (context, index) {
//         final item = _messages[index];
//         final mine = item.senderUserId.trim() == _currentUserId.trim();
//         final time = _formatTime(item.sentAtUtc.toLocal());

//         return Align(
//           alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
//           child: Container(
//             margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
//             padding: const EdgeInsets.symmetric(
//               horizontal: AppSpacing.sm,
//               vertical: AppSpacing.xs,
//             ),
//             constraints: BoxConstraints(
//               maxWidth: MediaQuery.of(context).size.width * 0.72,
//             ),
//             decoration: BoxDecoration(
//               color: mine ? AppColor.primaryColor : context.adaptiveBackground,
//               borderRadius: BorderRadius.only(
//                 topLeft: const Radius.circular(AppRadius.md),
//                 topRight: const Radius.circular(AppRadius.md),
//                 bottomLeft:
//                     Radius.circular(mine ? AppRadius.md : AppSpacing.xs),
//                 bottomRight:
//                     Radius.circular(mine ? AppSpacing.xs : AppRadius.md),
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment:
//                   mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.content,
//                   textAlign: TextAlign.right,
//                   style: TextStyle(
//                     color: mine ? AppColor.white : context.adaptiveTextPrimary,
//                     height: 1.5,
//                   ),
//                 ),
//                 const SizedBox(height: AppSpacing.xxs),
//                 Text(
//                   time,
//                   style: TextStyle(
//                     color: mine
//                         ? AppColor.white.withValues(alpha: 0.8)
//                         : context.adaptiveTextSecondary,
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildComposer() {
//     final canSend = _receiverUserId.isNotEmpty;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         if (!canSend)
//           Padding(
//             padding: const EdgeInsets.only(bottom: AppSpacing.xs),
//             child: Text(
//               'جارٍ تحديد حساب ولي الأمر لبدء المحادثة...',
//               textAlign: TextAlign.right,
//               style: TextStyle(
//                 color: context.adaptiveTextSecondary,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         Row(
//           children: [
//             InkWell(
//               onTap: _isSending || !canSend ? null : _sendMessage,
//               borderRadius: BorderRadius.circular(AppRadius.pill),
//               child: Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: canSend ? AppColor.primaryColor : AppColor.grayColor,
//                   shape: BoxShape.circle,
//                 ),
//                 child: _isSending
//                     ? const Padding(
//                         padding: EdgeInsets.all(AppSpacing.sm),
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: AppColor.white,
//                         ),
//                       )
//                     : const Icon(Icons.send_rounded, color: AppColor.white),
//               ),
//             ),
//             const SizedBox(width: AppSpacing.sm),
//             Expanded(
//               child: TextField(
//                 controller: _messageController,
//                 textAlign: TextAlign.right,
//                 minLines: 1,
//                 maxLines: 4,
//                 enabled: canSend,
//                 onSubmitted: (_) => _sendMessage(),
//                 decoration: InputDecoration(
//                   hintText: 'اكتب رسالة لولي الأمر...',
//                   filled: true,
//                   fillColor: context.adaptiveInputFill,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(AppRadius.xl),
//                     borderSide: BorderSide.none,
//                   ),
//                   contentPadding: const EdgeInsets.symmetric(
//                     horizontal: AppSpacing.md,
//                     vertical: AppSpacing.sm,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildChatSection() {
//     return SpecialistSurfaceCard(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           const Text(
//             'محادثة ولي الأمر',
//             textAlign: TextAlign.right,
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
//           ),
//           const SizedBox(height: AppSpacing.sm),
//           Expanded(child: _buildMessagesBody()),
//           const SizedBox(height: AppSpacing.sm),
//           _buildComposer(),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final mediaQuery = MediaQuery.of(context);
//     final viewportHeight = mediaQuery.size.height;
//     final meetingHeight =
//         (viewportHeight * 0.34).clamp(220.0, 320.0).toDouble();
//     final chatHeight = (viewportHeight * 0.30).clamp(260.0, 360.0).toDouble();

//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: context.adaptiveBackground,
//         resizeToAvoidBottomInset: true,
//         body: SafeArea(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.fromLTRB(
//               AppSpacing.md,
//               AppSpacing.sm,
//               AppSpacing.md,
//               mediaQuery.viewInsets.bottom + AppSpacing.md,
//             ),
//             child: Column(
//               children: [
//                 _buildHeader(),
//                 const SizedBox(height: AppSpacing.md),
//                 SizedBox(height: meetingHeight, child: _buildMeetingSection()),
//                 const SizedBox(height: AppSpacing.md),
//                 SizedBox(height: chatHeight, child: _buildChatSection()),
//                 const SizedBox(height: AppSpacing.md),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     onPressed: _isCompleting ? null : _completeAppointment,
//                     icon: _isCompleting
//                         ? const SizedBox(
//                             width: 18,
//                             height: 18,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : const Icon(Icons.stop_circle_outlined),
//                     label: Text(_isCompleting
//                         ? 'جارٍ إنهاء الموعد...'
//                         : 'إنهاء الموعد'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColor.error,
//                       foregroundColor: AppColor.white,
//                       padding:
//                           const EdgeInsets.symmetric(vertical: AppSpacing.md),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(AppRadius.md),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SpecialistAppointmentInfoChip extends StatelessWidget {
//   const _SpecialistAppointmentInfoChip({
//     required this.label,
//     required this.value,
//     required this.icon,
//   });

//   final String label;
//   final String value;
//   final IconData icon;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       constraints: const BoxConstraints(minWidth: 132),
//       padding: const EdgeInsets.symmetric(
//         horizontal: AppSpacing.sm,
//         vertical: AppSpacing.sm,
//       ),
//       decoration: BoxDecoration(
//         color: context.adaptiveBackground,
//         borderRadius: BorderRadius.circular(AppRadius.md),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 18, color: AppColor.primaryColor),
//           const SizedBox(width: AppSpacing.xs),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Text(
//                   label,
//                   textAlign: TextAlign.right,
//                   style: TextStyle(
//                     color: context.adaptiveTextSecondary,
//                     fontSize: 12,
//                   ),
//                 ),
//                 const SizedBox(height: AppSpacing.xxs),
//                 Text(
//                   value,
//                   textAlign: TextAlign.right,
//                   style: const TextStyle(fontWeight: FontWeight.w700),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
