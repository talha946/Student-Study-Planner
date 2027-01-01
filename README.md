
# Student Study Planner & Task Manager

A Flutter-based mobile application designed to help students organize their academic activities, manage tasks, track assignments, and monitor their study progress.

## Project Overview

Student Study Planner & Task Manager provides students with a simple and organized platform to manage their daily academic responsibilities.

The application allows users to create and manage tasks, assignments, subjects, and study schedules while tracking their overall progress.

## Features

- User Registration and Login
- User Profile Management
- Dashboard with Personalized Greeting
- Task Management (Add, Edit, Delete)
- Assignment Management
- Subject Management
- Study Schedule Management
- Academic Progress Tracking
- In-App Notifications and Reminders
- Multiple Theme Colors
- Forgot Password Feature
- Local Database Storage

## Technologies Used

- Flutter
- Dart
- SQLite Database
- Android Studio
- Visual Studio Code
- Git and GitHub

## Architecture

The project follows a feature-based structure with separation of presentation, domain, and data layers.

```text
lib/
├── core/
│   ├── database/
│   ├── theme/
│   └── widgets/
│
├── features/
│   ├── authentication/
│   ├── dashboard/
│   ├── tasks/
│   ├── assignments/
│   ├── schedule/
│   ├── subjects/
│   ├── progress/
│   ├── settings/
│   └── notifications/
│
└── main.dart
```

## Installation and Setup

1. Clone the repository:

```bash
git clone https://github.com/talha946/Student-Study-Planner.git
```

2. Navigate to the project directory:

```bash
cd Student-Study-Planner
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Database

The application uses SQLite for local data storage.

User accounts and academic information are stored locally on the device. Data is not automatically synchronized between different devices.

## Notifications

The application provides in-app reminders for pending tasks, assignments, and today's study schedule.


## Project Information

**Project Name:** Student Study Planner & Task Manager

**Platform:** Android

**Framework:** Flutter

**Database:** SQLite

## Development Team

1. **Talha Shah**
2. **M. Azmeer**
3. **M. Asadullah**

## Repository

GitHub: https://github.com/talha946/Student-Study-Planner

