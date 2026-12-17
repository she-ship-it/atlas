import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/enums.dart';
import '../models/note.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../models/user.dart';

/// Local sample data for Phase 1. Later phases replace this with Firestore.
class SampleData {
  SampleData._();

  static const String meId = 'u_juan';

  static final AppUser me = AppUser(
    id: meId,
    name: 'Juan Dela Cruz',
    email: 'juan@school.edu',
    initials: 'JD',
    avatarColor: AppColors.watermelon,
    isMe: true,
  );

  static final Map<String, AppUser> users = <String, AppUser>{
    meId: me,
    'u_maria': const AppUser(
      id: 'u_maria',
      name: 'Maria Alvarez',
      email: 'maria@school.edu',
      initials: 'MA',
      avatarColor: Color(0xFFE7A9C6),
    ),
    'u_ryan': const AppUser(
      id: 'u_ryan',
      name: 'Ryan Santos',
      email: 'ryan@school.edu',
      initials: 'RS',
      avatarColor: Color(0xFFC7B98A),
    ),
    'u_kyle': const AppUser(
      id: 'u_kyle',
      name: 'Kyle Lim',
      email: 'kyle@school.edu',
      initials: 'KL',
      avatarColor: Color(0xFF474329),
    ),
    'u_sam': const AppUser(
      id: 'u_sam',
      name: 'Sam Reyes',
      email: 'sam@school.edu',
      initials: 'SR',
      avatarColor: Color(0xFF8E9E7B),
    ),
  };

  /// Date helpers anchored to today so the sample always feels current.
  static DateTime _day(int offset) {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  static DateTime _noteTime(int daysAgo, int hour, int minute) {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
  }

  static final List<Project> projects = <Project>[
    Project(
      id: 'p_capstone',
      type: ProjectType.group,
      name: 'Capstone',
      description:
          'A web-based enrollment system for our school: student records, '
          'class scheduling, and printable reports.',
      subject: 'IT 401 - Capstone Project',
      startDate: _day(-74),
      dueDate: _day(4),
      ownerId: meId,
      memberIds: <String>[
        meId,
        'u_maria',
        'u_ryan',
        'u_kyle',
        'u_sam',
      ],
      inviteCode: 'CAP-7K2Q',
      links: <String>['Project folder (Drive)', 'Manuscript draft'],
    ),
    Project(
      id: 'p_research',
      type: ProjectType.solo,
      name: 'Research Paper',
      description:
          'A short paper on study habits and academic performance.',
      subject: 'English 102',
      startDate: _day(-20),
      dueDate: _day(23),
      ownerId: meId,
      memberIds: <String>[meId],
      inviteCode: null,
      links: const <String>[],
    ),
    Project(
      id: 'p_math',
      type: ProjectType.group,
      name: 'Math Reporting',
      description:
          'Group reporting on statistics and probability problem sets.',
      subject: 'Math 301',
      startDate: _day(-40),
      dueDate: _day(-2),
      ownerId: meId,
      memberIds: <String>[meId, 'u_maria', 'u_ryan'],
      inviteCode: 'MTH-3AB9',
      links: const <String>[],
    ),
  ];

  static final Map<String, List<Task>> tasksByProject = <String, List<Task>>{
    'p_capstone': <Task>[
      Task(
        id: 't1',
        projectId: 'p_capstone',
        title: 'Login screen',
        assigneeId: 'u_ryan',
        dueDate: _day(0),
        status: TaskStatus.inProgress,
      ),
      Task(
        id: 't2',
        projectId: 'p_capstone',
        title: 'Testing and bug fixes',
        assigneeId: 'u_maria',
        dueDate: _day(3),
        status: TaskStatus.todo,
      ),
      Task(
        id: 't3',
        projectId: 'p_capstone',
        title: 'Presentation slides',
        assigneeId: 'u_ryan',
        dueDate: _day(3),
        status: TaskStatus.todo,
      ),
      Task(
        id: 't4',
        projectId: 'p_capstone',
        title: 'Database design',
        assigneeId: 'u_maria',
        dueDate: _day(-4),
        status: TaskStatus.done,
      ),
      Task(
        id: 't5',
        projectId: 'p_capstone',
        title: 'Chapter 1: Introduction',
        assigneeId: 'u_kyle',
        dueDate: _day(-6),
        status: TaskStatus.done,
      ),
      Task(
        id: 't6',
        projectId: 'p_capstone',
        title: 'Requirements gathering',
        assigneeId: meId,
        dueDate: _day(-12),
        status: TaskStatus.done,
      ),
      Task(
        id: 't7',
        projectId: 'p_capstone',
        title: 'Entity relationship diagram',
        assigneeId: 'u_maria',
        dueDate: _day(-10),
        status: TaskStatus.done,
      ),
      Task(
        id: 't8',
        projectId: 'p_capstone',
        title: 'Project proposal',
        assigneeId: meId,
        dueDate: _day(-30),
        status: TaskStatus.done,
      ),
      Task(
        id: 't9',
        projectId: 'p_capstone',
        title: 'Dashboard layout',
        assigneeId: 'u_sam',
        dueDate: _day(-8),
        status: TaskStatus.done,
      ),
      Task(
        id: 't10',
        projectId: 'p_capstone',
        title: 'User interviews',
        assigneeId: 'u_kyle',
        dueDate: _day(-18),
        status: TaskStatus.done,
      ),
    ],
    'p_research': <Task>[
      Task(
        id: 'r1',
        projectId: 'p_research',
        title: 'Choose a topic',
        dueDate: _day(-18),
        status: TaskStatus.done,
      ),
      Task(
        id: 'r2',
        projectId: 'p_research',
        title: 'Collect sources',
        dueDate: _day(-12),
        status: TaskStatus.done,
      ),
      Task(
        id: 'r3',
        projectId: 'p_research',
        title: 'Write outline',
        dueDate: _day(-6),
        status: TaskStatus.done,
      ),
      Task(
        id: 'r4',
        projectId: 'p_research',
        title: 'Draft introduction',
        dueDate: _day(5),
        status: TaskStatus.inProgress,
      ),
      Task(
        id: 'r5',
        projectId: 'p_research',
        title: 'Draft body paragraphs',
        dueDate: _day(10),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'r6',
        projectId: 'p_research',
        title: 'Write conclusion',
        dueDate: _day(15),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'r7',
        projectId: 'p_research',
        title: 'Format references',
        dueDate: _day(20),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'r8',
        projectId: 'p_research',
        title: 'Proofread',
        dueDate: _day(22),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'r9',
        projectId: 'p_research',
        title: 'Submit final copy',
        dueDate: _day(23),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'r10',
        projectId: 'p_research',
        title: 'Backup to Drive',
        dueDate: _day(23),
        status: TaskStatus.todo,
      ),
    ],
    'p_math': <Task>[
      Task(
        id: 'm1',
        projectId: 'p_math',
        title: 'Chapter 5 problems',
        assigneeId: 'u_maria',
        dueDate: _day(-10),
        status: TaskStatus.done,
      ),
      Task(
        id: 'm2',
        projectId: 'p_math',
        title: 'Chapter 6 problems',
        assigneeId: 'u_ryan',
        dueDate: _day(-8),
        status: TaskStatus.done,
      ),
      Task(
        id: 'm3',
        projectId: 'p_math',
        title: 'Slide deck',
        assigneeId: meId,
        dueDate: _day(-2),
        status: TaskStatus.inProgress,
      ),
      Task(
        id: 'm4',
        projectId: 'p_math',
        title: 'Practice quiz',
        assigneeId: 'u_maria',
        dueDate: _day(-1),
        status: TaskStatus.todo,
      ),
      Task(
        id: 'm5',
        projectId: 'p_math',
        title: 'Final presentation',
        assigneeId: meId,
        dueDate: _day(-2),
        status: TaskStatus.todo,
      ),
    ],
  };

  static final Map<String, List<Note>> notesByProject = <String, List<Note>>{
    'p_capstone': <Note>[
      Note(
        id: 'n1',
        projectId: 'p_capstone',
        text: 'Prof. Ramos asked us to revise the ERD before we start the '
            'login module. Her comments are in the shared log.',
        authorId: 'u_maria',
        authorName: 'Maria Alvarez',
        createdAt: _noteTime(0, 13, 40),
      ),
      Note(
        id: 'n2',
        projectId: 'p_capstone',
        text: 'Defense is on Dec 20, 9:00 AM at Room 204. Bring two printed '
            'copies of the manuscript.',
        authorId: meId,
        authorName: 'Juan Dela Cruz',
        createdAt: _noteTime(0, 8, 25),
        editedAt: _noteTime(0, 9, 12),
      ),
      Note(
        id: 'n3',
        projectId: 'p_capstone',
        text: "Login screen is done on my side. I'll push it to the repo tonight.",
        authorId: 'u_ryan',
        authorName: 'Ryan Santos',
        createdAt: _noteTime(1, 18, 31),
      ),
    ],
    'p_research': <Note>[
      Note(
        id: 'n4',
        projectId: 'p_research',
        text: 'Remember to cite at least five peer-reviewed sources.',
        authorId: meId,
        authorName: 'Juan Dela Cruz',
        createdAt: _noteTime(2, 20, 15),
      ),
    ],
    'p_math': <Note>[
      Note(
        id: 'n5',
        projectId: 'p_math',
        text: 'We present after the quiz. Bring your own calculator.',
        authorId: 'u_ryan',
        authorName: 'Ryan Santos',
        createdAt: _noteTime(3, 16, 5),
      ),
    ],
  };
}
