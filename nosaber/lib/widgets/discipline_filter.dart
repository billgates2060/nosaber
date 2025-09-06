import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/discipline.dart';

class DisciplineFilter extends StatelessWidget {
  const DisciplineFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: provider.disciplines.length + 1, // +1 para "Todas"
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildAllDisciplinesChip(context, provider);
              }
              
              final discipline = provider.disciplines[index - 1];
              return _buildDisciplineChip(context, provider, discipline);
            },
          ),
        );
      },
    );
  }

  Widget _buildAllDisciplinesChip(BuildContext context, AppProvider provider) {
    final isSelected = provider.selectedDiscipline == null;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: const Text('Todas'),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            provider.setDisciplineFilter(null);
          }
        },
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
        checkmarkColor: Theme.of(context).primaryColor,
        labelStyle: TextStyle(
          color: isSelected ? Theme.of(context).primaryColor : null,
          fontWeight: isSelected ? FontWeight.bold : null,
        ),
      ),
    );
  }

  Widget _buildDisciplineChip(
    BuildContext context,
    AppProvider provider,
    Discipline discipline,
  ) {
    final isSelected = provider.selectedDiscipline == discipline.id;
    
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(discipline.displayName),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            provider.setDisciplineFilter(discipline.id);
          } else {
            provider.setDisciplineFilter(null);
          }
        },
        selectedColor: _getDisciplineColor(discipline.color).withOpacity(0.2),
        checkmarkColor: _getDisciplineColor(discipline.color),
        labelStyle: TextStyle(
          color: isSelected ? _getDisciplineColor(discipline.color) : null,
          fontWeight: isSelected ? FontWeight.bold : null,
        ),
        avatar: isSelected
            ? Icon(
                _getDisciplineIcon(discipline.icon),
                size: 16,
                color: _getDisciplineColor(discipline.color),
              )
            : null,
      ),
    );
  }

  Color _getDisciplineColor(String colorHex) {
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.blue;
    }
  }

  IconData _getDisciplineIcon(String iconName) {
    switch (iconName) {
      case 'calculate':
        return Icons.calculate;
      case 'book':
        return Icons.book;
      case 'science':
        return Icons.science;
      case 'history_edu':
        return Icons.history_edu;
      case 'public':
        return Icons.public;
      case 'speed':
        return Icons.speed;
      case 'biotech':
        return Icons.biotech;
      case 'eco':
        return Icons.eco;
      case 'language':
        return Icons.language;
      case 'psychology':
        return Icons.psychology;
      case 'groups':
        return Icons.groups;
      case 'palette':
        return Icons.palette;
      case 'sports':
        return Icons.sports;
      case 'category':
        return Icons.category;
      default:
        return Icons.school;
    }
  }
}
