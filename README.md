📿 عداد الإستغفار - Istighfar Counter

# 📿 عداد الإستغفار - Istighfar Counter

<div align="center">

**A beautiful, modern Islamic counter app for tracking your daily Istighfar (seeking forgiveness from Allah)**

[![Platform](https://img.shields.io/badge/Platform-Android-blue.svg)](https://www.android.com/)
[![Framework](https://img.shields.io/badge/Framework-Delphi%20FMX-brown.svg)](https://www.embarcadero.com/products/delphi)
[![License](https://img.shields.io/badge/License-MIT-white.svg)](LICENSE)

</div>

---

## 🌟 Overview

**Istighfar Counter** is a mobile application designed to help Muslims track their daily Istighfar (استغفار الله) - seeking forgiveness from Allah. With a sleek, minimalist design and smooth user experience, this app makes it easy to maintain your spiritual practice throughout the day.

The app features a tactile virtual button, haptic feedback, sound effects, and beautiful theme options to create an engaging and peaceful counting experience.

---

## ✨ Features

### Core Functionality
- 🔢 **Digital Counter** - Large, easy-to-read digital display with custom font
- 🎯 **Daily Goals** - Track progress towards 30,000 daily Istighfar
- 💾 **Session Persistence** - Automatically saves your count with SQLite database
- 🔄 **Session Management** - Save and reset sessions to track multiple counting periods

### User Experience
- 🎨 **Dual Themes** - Switch between beautiful dark and light themes
- 📱 **Responsive UI** - Large, touchable virtual button for comfortable tapping
- 🔊 **Sound Effects** - Pleasant audio feedback for each count (toggleable)
- 📳 **Haptic Feedback** - Subtle vibration with each tap (toggleable)
- ✨ **Visual Effects** - Smooth gradients, glows, and press animations

### Modes
The app supports three feedback modes:
- **📳 Vibration Only** - Haptic feedback for each count
- **🔊 Sound Only** - Audio feedback for each count  
- **🔇 Silent Mode** - No feedback (visual only)

---

## 📱 Screenshots

### Dark Theme
<div align="center">
  
<img width="494" alt="Dark Theme - Main Counter Screen" src="https://github.com/user-attachments/assets/b3b31df5-5c33-43b6-85fe-f92ebba13de7" />

*Main counter screen with dark theme - peaceful purple and teal gradients*

</div>

### Light Theme
<div align="center">

<img width="502" alt="Light Theme - Main Counter Screen" src="https://github.com/user-attachments/assets/435290aa-8bed-4148-9612-1166dbc00e5a" />

*Main counter screen with light theme - bright and vibrant colors*

</div>

---

## 🎥 Video Tutorial

<div align="center">

https://github.com/user-attachments/assets/4dafc4c4-a3b0-4831-b60c-c0e78ce80dca

*Quick demonstration of the app's main features and user interface*

</div>

---

## 💡 Usage

### Basic Counting
1. **Start the app** - The counter displays your current session count
2. **Tap the center button** - Each tap increments the counter by one
3. **View your progress** - The daily total shows your combined progress across sessions

### Customization

#### Switch Themes
- Tap the **🌙** (theme) button to toggle between dark and light modes
- Your theme preference is saved automatically

#### Adjust Feedback
- Tap the **🔊** (sound/vibration) button to cycle through:
  - 📳 Vibration mode
  - 🔊 Sound mode  
  - 🔇 Silent mode

#### Reset Session
- Tap the **🔄** (reset) button to save current session and start fresh
- Previous sessions are stored in the database for tracking

#### Rate the App
- Tap the **⭐** (rate) button to provide feedback (if connected to app store)

---

## 🛠️ Technologies

### Framework & Language
- **Delphi** - Object Pascal programming language
- **FireMonkey (FMX)** - Cross-platform UI framework
- **FireDAC** - Database connectivity framework

### Libraries & Components
- **Skia4Delphi** - High-performance 2D graphics rendering
- **BASS Audio Library** - Professional audio playback
- **SQLite** - Embedded database for data persistence

### Platform
- **Android** - Mobile platform (iOS support possible with minimal modifications)
- **Minimum SDK**: Android 5.0 (API 21)
- **Target SDK**: Android 15+ (API 35+)

### Key Features Implementation
- **Custom Virtual Button** - Hand-drawn canvas rendering with press effects
- **Gradient Themes** - Dynamic color schemes with smooth transitions
- **Digital Font** - Custom embedded font for counter display
- **Haptic Engine** - Native Android vibration API integration
- **Sound Management** - Resource-based audio system with BASS library

---

## 📊 Database Schema

The app uses SQLite to persist session data:

```sql
CREATE TABLE Sessions (
    ID INTEGER PRIMARY KEY AUTOINCREMENT,
    CountValue INTEGER,
    Target INTEGER,
    SessionDate DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

Each session captures:
- **ID** - Unique session identifier
- **CountValue** - Number of counts in the session
- **Target** - Daily goal (default: 30,000)
- **SessionDate** - Timestamp of session creation

---

## 🎨 Design Philosophy

The Istighfar Counter was designed with these principles in mind:

1. **Simplicity** - Clean, uncluttered interface focusing on the essential task
2. **Beauty** - Aesthetically pleasing gradients and smooth animations
3. **Tactility** - Physical button-like feel with visual and haptic feedback
4. **Accessibility** - Large, readable fonts and intuitive controls
5. **Spirituality** - Calming colors and peaceful user experience

---

### For Developers

#### Prerequisites
- **Delphi IDE** (i use Delphi-Athens 12.3.3 )
- **Android SDK** configured in Delphi
- **FireDAC SQLite** components (included with Delphi CE)
- **Skia4Delphi** library
- **[BASS](https://github.com/HemulGM/FMXAudio) Audio Library** for sound effects

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

### Reporting Bugs
- Use the [Issues](../../issues) tab to report bugs
- Include detailed steps to reproduce
- Mention your Android version and device model

### Suggesting Features
- Open a [Feature Request](../../issues/new)
- Describe the feature and its benefits
- Consider providing mockups if applicable

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 🙏 Acknowledgments

- **Digital Dismay Font** - Used for the counter display
- **Segoe Fluent Icons** - Icon font for UI elements
- **[BASS](https://github.com/HemulGM/FMXAudio) Audio Library** - Professional audio engine
- **Skia Graphics** - High-performance rendering
- **Islamic Community** - For inspiration and feedback
- **Delphi Community** - For support and resources

---

## 🌙 Future Enhancements

- 📅 Prayer times integration
- 📊 Weekly and monthly statistics
- ☁️ Cloud sync across devices
- 🏠 Home screen widget
- 🔔 Reminder notifications
- 📱 iOS version

---

<div align="center">

**May Allah accept our Istighfar and forgive our sins** 🤲

استغفر الله العظيم وأتوب إليه
---

Made with ❤️ for the Muslim Ummah and Delphi Community

</div>
