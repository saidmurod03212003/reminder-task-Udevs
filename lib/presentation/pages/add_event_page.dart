import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:calendar/domain/entities/event.dart';
import 'package:calendar/presentation/bloc/event_bloc.dart';
import 'package:calendar/presentation/bloc/event_event.dart';
import 'package:calendar/presentation/bloc/calendar_cubit.dart';

class AddEventPage extends StatefulWidget {
  final EventEntity? eventToEdit;

  const AddEventPage({super.key, this.eventToEdit});

  @override
  State<AddEventPage> createState() => _AddEventPageState();
}

class _AddEventPageState extends State<AddEventPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _locationController;
  int _selectedColor = Colors.blue.value;
  late DateTime _selectedDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  final List<Color> _colors = [
    Colors.blue,
    Colors.red,
    Colors.orange,
    Colors.green,
    Colors.purple,
    Colors.pinkAccent,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.eventToEdit?.name ?? '');
    _descController = TextEditingController(text: widget.eventToEdit?.description ?? '');
    _locationController = TextEditingController(text: widget.eventToEdit?.location ?? '');
    _selectedColor = widget.eventToEdit?.colorCode ?? Colors.blue.value;
    _selectedDate = widget.eventToEdit?.date ?? context.read<CalendarCubit>().state.selectedDate;

    _startTime = widget.eventToEdit != null 
        ? TimeOfDay.fromDateTime(widget.eventToEdit!.startTime)
        : TimeOfDay.now();
        
    _endTime = widget.eventToEdit != null 
        ? TimeOfDay.fromDateTime(widget.eventToEdit!.endTime)
        : TimeOfDay(hour: TimeOfDay.now().hour + 1, minute: TimeOfDay.now().minute);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _saveEvent() {
    if (_formKey.currentState!.validate()) {
      final startTimeDatetime = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day,
        _startTime.hour, _startTime.minute
      );
      final endTimeDatetime = DateTime(
        _selectedDate.year, _selectedDate.month, _selectedDate.day,
        _endTime.hour, _endTime.minute
      );

      final event = EventEntity(
        id: widget.eventToEdit?.id,
        name: _nameController.text,
        description: _descController.text,
        location: _locationController.text,
        colorCode: _selectedColor,
        startTime: startTimeDatetime,
        endTime: endTimeDatetime,
        date: _selectedDate,
      );

      if (widget.eventToEdit == null) {
        context.read<EventBloc>().add(AddEventEvent(event));
      } else {
        context.read<EventBloc>().add(UpdateEventEvent(event));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Event name'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  fillColor: Colors.grey[200],
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                validator: (val) => val!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              
              const Text('Event description'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: InputDecoration(
                  fillColor: Colors.grey[200],
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                validator: (val) => val!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: 16),
              
              const Text('Event location'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  fillColor: Colors.grey[200],
                  filled: true,
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: SvgPicture.asset('assets/icons/fluent_location-24-filled.svg', colorFilter: const ColorFilter.mode(Colors.blue, BlendMode.srcIn)),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),

              const Text('Priority color'),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButton<int>(
                    value: _selectedColor,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.lightBlue),
                    items: _colors.map((color) {
                      return DropdownMenuItem<int>(
                        value: color.value,
                        child: Container(
                          width: 24,
                          height: 24,
                          color: color.withAlpha(50),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedColor = val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text('Event time'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final time = await showTimePicker(context: context, initialTime: _startTime);
                        if (time != null) setState(() => _startTime = time);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                        child: Text(_startTime.format(context), textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final time = await showTimePicker(context: context, initialTime: _endTime);
                        if (time != null) setState(() => _endTime = time);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
                        child: Text(_endTime.format(context), textAlign: TextAlign.center),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.lightBlue,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _saveEvent,
            child: Text(widget.eventToEdit == null ? 'Add' : 'Edit', style: const TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ),
      ],
    ),
  ),
),
    );
  }
}
