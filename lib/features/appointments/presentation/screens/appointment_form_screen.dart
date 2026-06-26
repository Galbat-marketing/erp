import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:newerp/features/auth/domain/entities/user_role.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../sales/presentation/providers/sales_providers.dart' show customersProvider;
import '../../../sales/domain/entities/customer.dart' as sales_customer;
import '../providers/appointments_providers.dart';
import '../widgets/employee_picker.dart';

/// Provider auxiliar: lista de empleados (cualquier usuario, ya que
/// cualquier rol puede recibir una cita asignada en este diseño).
/// Reutiliza la tabla `profiles` vía una consulta directa simple.
final FutureProvider<List<UserProfile>> employeesProvider =
FutureProvider<List<UserProfile>>((Ref ref) async {
  final client = ref.watch(supabaseClientProvider);
  try {
    final List<dynamic> data = await client.from('profiles').select().eq('is_active', true);
    return data.map((dynamic e) {
      final Map<String, dynamic> json = e as Map<String, dynamic>;
      return UserProfile(
        id: json['id'] as String,
        email: json['email'] as String,
        fullName: (json['full_name'] as String?) ?? '',
        role: UserRole.fromString(json['role'] as String),
        isActive: json['is_active'] as bool,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
    }).toList();
  } on PostgrestException catch (e) {
    throw Exception('No se pudieron cargar los empleados: ${e.message}');
  }
});

class AppointmentFormScreen extends ConsumerStatefulWidget {
  const AppointmentFormScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  ConsumerState<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends ConsumerState<AppointmentFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  String? _assignedTo;
  String? _customerId;
  late DateTime _date;
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  int _reminderMinutes = 60;

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  DateTime _combine(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_assignedTo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona a quién asignar la cita.')),
      );
      return;
    }

    final DateTime start = _combine(_date, _startTime);
    final DateTime end = _combine(_date, _endTime);

    await ref.read(appointmentFormControllerProvider.notifier).create(
      title: _titleController.text,
      assignedTo: _assignedTo!,
      startTime: start,
      endTime: end,
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      customerId: _customerId,
      location: _locationController.text.trim().isEmpty
          ? null
          : _locationController.text.trim(),
      reminderMinutesBefore: _reminderMinutes,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppointmentFormState>(appointmentFormControllerProvider,
            (AppointmentFormState? previous, AppointmentFormState next) {
          if (next is AppointmentFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cita creada correctamente.')),
            );
            context.pop();
          } else if (next is AppointmentFormError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(next.message)));
          }
        });

    final AsyncValue<List<UserProfile>> employeesAsync = ref.watch(employeesProvider);
    final AsyncValue<List<sales_customer.Customer>> customersAsync =
    ref.watch(customersProvider);
    final AppointmentFormState formState = ref.watch(appointmentFormControllerProvider);
    final bool isSubmitting = formState is AppointmentFormSubmitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cita')),
      body: employeesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object e, StackTrace s) => Center(child: Text('Error: $e')),
        data: (List<UserProfile> employees) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              AppTextField(
                label: 'Título',
                controller: _titleController,
                validator: (String? v) => Validators.required(v, field: 'El título'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Descripción (opcional)', controller: _descriptionController),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Fecha'),
                  child: Text('${_date.day}/${_date.month}/${_date.year}'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final TimeOfDay? picked =
                        await showTimePicker(context: context, initialTime: _startTime);
                        if (picked != null) setState(() => _startTime = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Hora inicio'),
                        child: Text(_startTime.format(context)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final TimeOfDay? picked =
                        await showTimePicker(context: context, initialTime: _endTime);
                        if (picked != null) setState(() => _endTime = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Hora fin'),
                        child: Text(_endTime.format(context)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              EmployeePicker(
                employees: employees,
                selected: _assignedTo,
                onChanged: (String? v) => setState(() => _assignedTo = v),
              ),
              const SizedBox(height: AppSpacing.md),
              customersAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (Object e, StackTrace s) => const SizedBox.shrink(),
                data: (List<sales_customer.Customer> customers) =>
                    DropdownButtonFormField<String>(
                      initialValue: _customerId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Cliente (opcional)'),
                      items: customers
                          .map((sales_customer.Customer c) =>
                          DropdownMenuItem<String>(value: c.id, child: Text(c.fullName)))
                          .toList(),
                      onChanged: (String? v) => setState(() => _customerId = v),
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(label: 'Ubicación (opcional)', controller: _locationController),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                initialValue: _reminderMinutes,
                decoration: const InputDecoration(labelText: 'Recordatorio'),
                items: const <DropdownMenuItem<int>>[
                  DropdownMenuItem<int>(value: 15, child: Text('15 minutos antes')),
                  DropdownMenuItem<int>(value: 30, child: Text('30 minutos antes')),
                  DropdownMenuItem<int>(value: 60, child: Text('1 hora antes')),
                  DropdownMenuItem<int>(value: 1440, child: Text('1 día antes')),
                ],
                onChanged: (int? v) => setState(() => _reminderMinutes = v ?? 60),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Crear cita',
                isLoading: isSubmitting,
                onPressed: isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}