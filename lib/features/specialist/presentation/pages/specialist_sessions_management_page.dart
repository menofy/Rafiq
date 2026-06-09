import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq_app/core/di/injection_container.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_cubit.dart';
import 'package:rafiq_app/features/specialist/presentation/cubit/specialist_sessions/specialist_sessions_state.dart';
import 'package:rafiq_app/features/specialist/presentation/widgets/specialist_sessions_widgets.dart';

class SpecialistSessionsManagementPage extends StatefulWidget {
  const SpecialistSessionsManagementPage({super.key});

  @override
  State<SpecialistSessionsManagementPage> createState() =>
      _SpecialistSessionsManagementPageState();
}

class _SpecialistSessionsManagementPageState
    extends State<SpecialistSessionsManagementPage> {
  late SpecialistSessionsCubit _cubit;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _cubit = sl<SpecialistSessionsCubit>();
    _scrollController = ScrollController();
    _cubit.loadAssignedChildren();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _cubit.loadMoreSessions();
    }
  }

  void _showCreateSessionForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreateSessionFormModal(cubit: _cubit),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SpecialistSessionsCubit>(
      create: (_) => _cubit,
      child: BlocListener<SpecialistSessionsCubit, SpecialistSessionsState>(
        listener: _handleStateListener,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Sessions Management'),
            elevation: 0,
          ),
          body: BlocBuilder<SpecialistSessionsCubit, SpecialistSessionsState>(
            builder: (context, state) {
              if (state.isInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              return Column(
                children: [
                  // Children Dropdown
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildChildrenDropdown(state),
                  ),

                  // Sessions List
                  Expanded(
                    child: _buildSessionsList(state),
                  ),
                ],
              );
            },
          ),
          floatingActionButton:
              BlocBuilder<SpecialistSessionsCubit, SpecialistSessionsState>(
            builder: (context, state) {
              return FloatingActionButton(
                onPressed: state.selectedChildId != null
                    ? _showCreateSessionForm
                    : null,
                child: const Icon(Icons.add),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChildrenDropdown(SpecialistSessionsState state) {
    if (state.status == SpecialistSessionsStatus.loadingChildren) {
      return const CircularProgressIndicator();
    }

    return DropdownButtonFormField<String>(
      initialValue: state.selectedChildId,
      hint: const Text('Select a child'),
      items: state.children.map((child) {
        return DropdownMenuItem<String>(
          value: child.id,
          child: Text(child.fullName),
        );
      }).toList(),
      onChanged: (childId) {
        if (childId != null) {
          _cubit.selectChild(childId);
        }
      },
      decoration: InputDecoration(
        labelText: 'Select Child',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  Widget _buildSessionsList(SpecialistSessionsState state) {
    // No child selected
    if (state.selectedChildId == null) {
      return Center(
        child: Text(
          'Select a child to view sessions',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    // Loading sessions
    if (state.status == SpecialistSessionsStatus.loadingSessions) {
      return const Center(child: CircularProgressIndicator());
    }

    // No sessions found
    if (state.sessions.isEmpty) {
      return Center(
        child: Text(
          'No sessions found',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    // Display sessions list
    return ListView.builder(
      controller: _scrollController,
      itemCount: state.sessions.length + (state.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        // Loading indicator for pagination
        if (index == state.sessions.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          );
        }

        final session = state.sessions[index];
        return SpecialistSessionCard(session: session);
      },
    );
  }

  void _handleStateListener(
      BuildContext context, SpecialistSessionsState state) {
    // Error handling
    if (state.hasError && state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: Colors.red,
        ),
      );
    }

    // Success message
    if (state.status == SpecialistSessionsStatus.sessionCreated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
