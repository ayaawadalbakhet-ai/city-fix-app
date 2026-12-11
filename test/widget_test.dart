import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:city_fix_app/widgets/auth_button.dart';
import 'package:city_fix_app/widgets/auth_text_field.dart';
import 'package:city_fix_app/widgets/stat_card.dart';
import 'package:city_fix_app/widgets/quick_action_card.dart';
import 'package:city_fix_app/widgets/bottom_nav_bar.dart';

void main() {
  // Test 1: Check the button text.
  testWidgets('Auth button displays correct text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthButton(
            text: 'Login',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('Login'), findsOneWidget);
  });

  // Test 2: Check the button action.
  testWidgets('Auth button responds to tap', (tester) async {
    bool isPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthButton(
            text: 'Login',
            onPressed: () {
              isPressed = true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(isPressed, isTrue);
  });

  // Test 3: Check the loading indicator.
  testWidgets('Auth button shows loading indicator', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthButton(
            text: 'Login',
            onPressed: () {},
            isLoading: true,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Login'), findsNothing);
  });

  // Test 4: Check that the button is disabled while loading.
  testWidgets('Auth button is disabled while loading', (tester) async {
    bool isPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthButton(
            text: 'Login',
            onPressed: () {
              isPressed = true;
            },
            isLoading: true,
          ),
        ),
      ),
    );

    final button = tester.widget<ElevatedButton>(
      find.byType(ElevatedButton),
    );

    expect(button.onPressed, isNull);

    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    expect(isPressed, isFalse);
  });
  // Test 5: Check the field label.
  testWidgets('Auth text field displays correct label', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: controller,
          ),
        ),
      ),
    );

    expect(find.text('Email'), findsOneWidget);
  });

  // Test 6: Check the hint text.
  testWidgets('Auth text field displays correct hint', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: controller,
          ),
        ),
      ),
    );

    expect(find.text('Enter your email'), findsOneWidget);
  });

  // Test 7: Check text input.
  testWidgets('Auth text field accepts user input', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: controller,
          ),
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextField),
      'user@example.com',
    );

    expect(controller.text, 'user@example.com');
  });

  // Test 8: Check that the password is hidden.
  testWidgets('Password is hidden by default', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Password',
            hint: 'Enter your password',
            controller: controller,
            isPassword: true,
          ),
        ),
      ),
    );

    final textField = tester.widget<TextField>(
      find.byType(TextField),
    );

    expect(textField.obscureText, isTrue);
  });

  // Test 9: Check password visibility toggle.
  testWidgets('Password visibility can be toggled', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Password',
            hint: 'Enter your password',
            controller: controller,
            isPassword: true,
          ),
        ),
      ),
    );

    // Show the password.
    await tester.tap(
      find.byIcon(Icons.visibility_off_outlined),
    );
    await tester.pump();

    expect(
      tester.widget<TextField>(
        find.byType(TextField),
      ).obscureText,
      isFalse,
    );

    // Hide the password again.
    await tester.tap(
      find.byIcon(Icons.visibility_outlined),
    );
    await tester.pump();

    expect(
      tester.widget<TextField>(
        find.byType(TextField),
      ).obscureText,
      isTrue,
    );
  });

  // Test 10: Check the email keyboard type.
  testWidgets('Auth text field uses correct keyboard type', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AuthTextField(
            label: 'Email',
            hint: 'Enter your email',
            controller: controller,
            keyboardType: TextInputType.emailAddress,
          ),
        ),
      ),
    );

    final textField = tester.widget<TextField>(
      find.byType(TextField),
    );

    expect(
      textField.keyboardType,
      TextInputType.emailAddress,
    );
  });
  // Test 11: Check the stat card title.
  testWidgets('Stat card displays correct title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCard(
            title: 'Total Reports',
            value: '10',
            icon: Icons.description,
            color: Colors.blue,
          ),
        ),
      ),
    );

    expect(find.text('Total Reports'), findsOneWidget);
  });

  // Test 12: Check the stat card value.
  testWidgets('Stat card displays correct value', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCard(
            title: 'Pending',
            value: '5',
            icon: Icons.pending,
            color: Colors.orange,
          ),
        ),
      ),
    );

    expect(find.text('5'), findsOneWidget);
  });

  // Test 13: Check the stat card icon.
  testWidgets('Stat card displays correct icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCard(
            title: 'Resolved',
            value: '8',
            icon: Icons.check_circle,
            color: Colors.green,
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  // Test 14: Check the stat card icon color.
  testWidgets('Stat card displays correct icon color', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCard(
            title: 'Pending',
            value: '3',
            icon: Icons.pending,
            color: Colors.red,
          ),
        ),
      ),
    );

    final icon = tester.widget<Icon>(
      find.byIcon(Icons.pending),
    );

    expect(icon.color, Colors.red);
  });
  // Test 15: Check the quick action card title.
  testWidgets('Quick action card displays correct title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickActionCard(
            title: 'Add Report',
            subtitle: 'Report a city issue',
            icon: Icons.add,
            actionLabel: 'Report Now',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Add Report'), findsOneWidget);
  });

  // Test 16: Check the subtitle and action label.
  testWidgets('Quick action card displays subtitle and action label',
          (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: QuickActionCard(
                title: 'Add Report',
                subtitle: 'Report a city issue',
                icon: Icons.add,
                actionLabel: 'Report Now',
                onTap: () {},
              ),
            ),
          ),
        );

        expect(find.text('Report a city issue'), findsOneWidget);
        expect(find.text('Report Now'), findsOneWidget);
      });

  // Test 17: Check the card icons.
  testWidgets('Quick action card displays correct icons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickActionCard(
            title: 'Reports Map',
            subtitle: 'View city reports',
            icon: Icons.map,
            actionLabel: 'View Map',
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.map), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
  });

  // Test 18: Check the card action.
  testWidgets('Quick action card responds to tap', (tester) async {
    bool isTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickActionCard(
            title: 'Add Report',
            subtitle: 'Report a city issue',
            icon: Icons.add,
            actionLabel: 'Report Now',
            onTap: () {
              isTapped = true;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Report Now'));
    await tester.pump();

    expect(isTapped, isTrue);
  });
  // Test 19: Check navigation labels.
  testWidgets('Bottom navigation displays correct labels', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (index) {},
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  // Test 20: Check navigation icons.
  testWidgets('Bottom navigation displays correct icons', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (index) {},
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
    expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });

  // Test 21: Check the selected navigation index.
  testWidgets('Bottom navigation uses correct current index', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 2,
            onTap: (index) {},
          ),
        ),
      ),
    );

    final navigationBar = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );

    expect(navigationBar.currentIndex, 2);
  });

  // Test 22: Check the Report navigation action.
  testWidgets('Report navigation responds to tap', (tester) async {
    int selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (index) {
              selectedIndex = index;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Report'));
    await tester.pump();

    expect(selectedIndex, 1);
  });

  // Test 23: Check the Map navigation action.
  testWidgets('Map navigation responds to tap', (tester) async {
    int selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (index) {
              selectedIndex = index;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Map'));
    await tester.pump();

    expect(selectedIndex, 2);
  });

  // Test 24: Check the Profile navigation action.
  testWidgets('Profile navigation responds to tap', (tester) async {
    int selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: 0,
            onTap: (index) {
              selectedIndex = index;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Profile'));
    await tester.pump();

    expect(selectedIndex, 3);
  });
}