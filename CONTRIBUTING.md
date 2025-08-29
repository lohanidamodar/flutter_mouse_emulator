# Contributing to Flutter Mouse Emulator

Thank you for your interest in contributing to Flutter Mouse Emulator! This document provides guidelines and instructions for contributing.

## Code of Conduct

Please be respectful and considerate of others when contributing to this project. Harassment or abusive behavior will not be tolerated.

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue on the GitHub repository with:

1. A clear and descriptive title
2. Detailed steps to reproduce the bug
3. Expected behavior
4. Screenshots if applicable
5. Your environment (OS, Flutter version, etc.)

### Suggesting Features

Have an idea for a new feature? Create an issue with:

1. A clear and descriptive title
2. Detailed description of the proposed feature
3. Any relevant mockups or diagrams
4. Use cases that demonstrate the value of the feature

### Pull Requests

1. Fork the repository
2. Create a new branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Run tests and ensure code quality:
   ```
   flutter analyze
   flutter test
   flutter format .
   ```
5. Commit your changes (`git commit -m 'Add some amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## Development Setup

1. Install Flutter SDK (>=3.9.0)
2. Clone the repository:
   ```
   git clone https://github.com/yourusername/flutter_mouse_emulator.git
   cd flutter_mouse_emulator
   ```
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the app:
   ```
   flutter run
   ```

## Style Guidelines

This project follows the standard Flutter/Dart style guidelines:

- Use the Dart formatter: `flutter format .`
- Follow the [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Write descriptive comments for complex logic
- Use meaningful variable and function names

## Testing

- Write tests for new features
- Update tests for bug fixes
- Run tests before submitting a PR: `flutter test`

## Documentation

- Update README.md with any new features or changes
- Document public APIs with dartdoc comments
- Keep the documentation up-to-date with code changes

## Review Process

All submissions require review before being merged:

1. A maintainer will review your PR
2. Changes may be requested
3. Once approved, your PR will be merged

## Thank You!

Your contributions are what make the open-source community such an amazing place to learn, inspire, and create. Thank you for taking the time to contribute to Flutter Mouse Emulator!
