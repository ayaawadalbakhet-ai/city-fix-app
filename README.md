
# City Fix App

A smart city reporting application built with Flutter and Firebase,
designed to help citizens report, identify, and track urban issues
through a simple and user-friendly interface.

## Project Overview

City Fix App provides a digital platform that connects citizens
with city administrators to improve urban issue management.

Users can submit reports about city problems, view reported issues
on an interactive map, and track the progress of their reports.

Administrators can monitor submitted reports and update their
status through a dedicated admin dashboard.

## Screenshots

### Application Showcase

An overview of the City Fix App user interfaces,
presented using Samsung smartphone mockups.
![City Fix App Showcase](screenshots/app_showcase.png)

## Key Features

City Fix App provides features for both citizens and administrators
to simplify urban issue reporting, monitoring, and management.

### User Features

- User registration and login.
- Password reset through Firebase Authentication.
- Report urban issues by category.
- GPS-based location detection.
- Camera and image selection for local preview.
- Interactive map displaying reported issues.
- Personal report history.
- Report status tracking.
- City insights and visual statistics.
- User profile.
- Responsive and reusable UI components.
- Smooth interface animations.

### Admin Features

- Dedicated admin dashboard.
- View submitted reports.
- Monitor report statistics.
- Manage report statuses.
- Synchronize status updates between private and public reports.
- Role-based access control.

## Report Categories

- Waste
- Electricity
- Road Issues
- Public Property

## Report Status

Each report can have one of the following statuses:

| Status | Description |
|--------|-------------|
| Pending | The report has been submitted. |
| In Progress | The issue is being addressed. |
| Resolved | The issue has been resolved. |

## Technologies Used

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database and real-time data |
| Flutter Map | Interactive maps |
| Geolocator | GPS location detection |
| Image Picker | Image selection |
| Camera | Camera functionality |
| FL Chart | Data visualization |
| HTTP | API requests |
| Flutter Test | Automated widget testing |
| Git & GitHub | Version control |

## Application Screens

1. Splash Screen
2. Login Screen
3. Sign Up Screen
4. Home Screen
5. Add Report Screen
6. Confirm Report Screen
7. Map Screen
8. My Reports Screen
9. City Insights Screen
10. Profile Screen
11. Admin Dashboard
12. Web Camera Screen

## Project Structure

```text
city_fix_app/
â”œâ”€â”€ android/
â”œâ”€â”€ assets/
â”‚   â””â”€â”€ images/
â”œâ”€â”€ ios/
â”œâ”€â”€ lib/
â”‚   â”œâ”€â”€ screens/
â”‚   â”‚   â”œâ”€â”€ add_report_screen.dart
â”‚   â”‚   â”œâ”€â”€ admin_screen.dart
â”‚   â”‚   â”œâ”€â”€ city_insights_screen.dart
â”‚   â”‚   â”œâ”€â”€ confirm_report_screen.dart
â”‚   â”‚   â”œâ”€â”€ home_screen.dart
â”‚   â”‚   â”œâ”€â”€ login_screen.dart
â”‚   â”‚   â”œâ”€â”€ map_screen.dart
â”‚   â”‚   â”œâ”€â”€ my_report_screen.dart
â”‚   â”‚   â”œâ”€â”€ profile_screen.dart
â”‚   â”‚   â”œâ”€â”€ sign_up_screen.dart
â”‚   â”‚   â”œâ”€â”€ splash_screen.dart
â”‚   â”‚   â””â”€â”€ web_camera_screen.dart
â”‚   â”œâ”€â”€ widgets/
â”‚   â”‚   â”œâ”€â”€ app_animations.dart
â”‚   â”‚   â”œâ”€â”€ auth_button.dart
â”‚   â”‚   â”œâ”€â”€ auth_text_field.dart
â”‚   â”‚   â”œâ”€â”€ bottom_nav_bar.dart
â”‚   â”‚   â”œâ”€â”€ quick_action_card.dart
â”‚   â”‚   â””â”€â”€ stat_card.dart
â”‚   â”œâ”€â”€ constants.dart
â”‚   â”œâ”€â”€ firebase_options.dart
â”‚   â””â”€â”€ main.dart
â”œâ”€â”€ screenshots/
â”‚   â””â”€â”€ app_showcase.png
â”œâ”€â”€ test/
â”‚   â””â”€â”€ widget_test.dart
â”œâ”€â”€ web/
â”œâ”€â”€ firebase.json
â”œâ”€â”€ firestore.rules
â”œâ”€â”€ pubspec.yaml
â””â”€â”€ README.md
```

## Database Design

The application uses Cloud Firestore with two main collections:

### reports

Stores private report information, including:

- Report category
- Description
- Location
- Latitude and longitude
- Report status
- User ID
- User email
- Creation timestamp

### publicReports

Stores report information that authenticated users can access
without exposing the report owner's ID or email.

Firestore batch operations are used to maintain consistency
between private and public reports.

## Security

The project includes custom Firestore Security Rules designed
to enforce:

- Authentication-based access.
- Report ownership verification.
- Administrator-only status updates.
- Report field validation.
- Geographic coordinate validation.
- Restricted document fields.
- Prevention of unauthorized deletion.
- Consistency between private and public reports.

The Firestore rules are documented in `firestore.rules`.

## Software Testing

The application includes 24 automated widget tests covering
five reusable UI components.

| Widget | Tests |
|--------|------:|
| AuthButton | 4 |
| AuthTextField | 6 |
| StatCard | 4 |
| QuickActionCard | 4 |
| AppBottomNavBar | 6 |
| **Total** | **24** |

### Latest Test Results

- 24 out of 24 widget tests passed.
- Flutter Analyzer: No issues found.

### Run Tests

```bash
flutter test
```

### Analyze Code

```bash
flutter analyze
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Firebase account
- Firebase CLI
- FlutterFire CLI
- Supported device, emulator, or browser

### Installation

1. Clone or download this repository.

2. Open the project directory.

3. Install the required dependencies.

```bash
flutter pub get
```

4. Configure your own Firebase project using FlutterFire.

```bash
flutterfire configure
```

5. Enable Email/Password Authentication and Cloud Firestore
   in the Firebase Console.

6. Create an administrator account and update the administrator
   UID in `lib/main.dart`, `lib/screens/admin_screen.dart`,
   and `firestore.rules`.

7. Review and deploy the Firestore security rules.

```bash
firebase deploy --only firestore:rules
```

8. Run the application.

```bash
flutter run
```

To run the application on Chrome:

```bash
flutter run -d chrome
```

## Current Limitations

- Selected images are available for local preview only and
  are not permanently uploaded to cloud storage.
- Administrator access currently uses a predefined Firebase UID.
- Automated tests currently focus on reusable UI components.
- Comprehensive integration and security testing is planned
  for future development.

## Future Improvements

- Cloud image storage for report attachments.
- Push notifications for report status updates.
- Dynamic administrator role management.
- Advanced report filtering and searching.
- Additional integration and security tests.
- Multilingual support.

## Skills Demonstrated

- Flutter application development.
- Dart programming.
- Object-oriented programming.
- Reusable widget development.
- Responsive UI design.
- Firebase integration.
- User authentication.
- Cloud database management.
- Database security rules.
- Real-time data synchronization.
- GPS and map integration.
- Data visualization.
- Error handling.
- Automated widget testing.
- Git version control.

## Developer

**Aya Awad**

Computer Information Systems Student  
Al al-Bayt University, Jordan

Interested in mobile application development, software engineering,
and building practical technology solutions.

---

Built with Flutter and Firebase.


