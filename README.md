# Musicians Library - PyQt6 + QML Version

**Converted from Tkinter to PyQt6 + QML**

Practice analysis and progress tracking application for musicians. Analyzes pitch accuracy and timing using pYIN pitch detection and dynamic time warping algorithms.

---

## 🚀 Quick Start

### Installation

```bash
# Install dependencies
pip install -r requirements.txt

# Run the application
python3 src/main.py
```

---

## 📁 Project Structure

```
musicians-library-pyqt/
├── src/
│   ├── main.py                      # Entry point
│   ├── models/                      # PyQt business logic
│   │   ├── session_manager.py       # Session data management
│   │   ├── user_manager.py          # User authentication
│   │   └── analysis_manager.py      # Audio analysis
│   ├── qml/                         # UI components (QML)
│   │   ├── Main.qml                 # Main window & routing
│   │   ├── WelcomeScreen.qml        # Welcome screen
│   │   ├── LoginScreen.qml          # Login interface
│   │   ├── RegisterScreen.qml       # User registration
│   │   ├── Dashboard.qml            # User dashboard
│   │   ├── AnalysisView.qml         # Audio analysis interface
│   │   ├── HistoryView.qml          # Session history
│   │   ├── SessionCard.qml          # Session card component
│   │   ├── SessionDetailsView.qml   # Session details popup
│   │   ├── DashboardCard.qml        # Dashboard action cards
│   │   ├── StatCard.qml             # Statistics display
│   │   ├── ScoreDisplay.qml         # Score widget
│   │   ├── DetailScoreCard.qml      # Detailed score card
│   │   └── FileSelector.qml         # File selection widget
│   ├── audio_processing/            # Audio analysis (UNCHANGED)
│   │   ├── audio_loader.py
│   │   ├── pitch_detector.py        # pYIN algorithm
│   │   ├── timing_analyzer.py       # Onset detection
│   │   └── scorer.py                # Performance scoring
│   ├── storage/                     # Data persistence (UNCHANGED)
│   │   └── local_storage.py         # JSON storage
│   └── network/                     # Server client (UNCHANGED)
│       └── client.py                # For Nathan's server
└── requirements.txt
```

---

## ✨ Features

### Current Features
- ✅ User authentication & registration
- ✅ Guest mode
- ✅ Audio analysis (pitch + timing)
- ✅ Session history with search
- ✅ Session details view
- ✅ Session notes
- ✅ Progress statistics
- ✅ Grade-based scoring (A+ to F)

### Audio Analysis
- **Pitch Detection**: pYIN (probabilistic YIN) algorithm
- **Timing Analysis**: Onset detection + dynamic time warping
- **Scoring**: Weighted combination (70% pitch, 30% timing)
- **Supported Formats**: WAV, MP3

---

## 🎨 PyQt vs Tkinter Comparison

| Feature | Tkinter (Old) | PyQt + QML (New) |
|---------|---------------|------------------|
| **Lines of Code** | 2158 lines | ~650 lines |
| **UI Definition** | Python inline | QML (declarative) |
| **Styling** | Manual per widget | CSS-like properties |
| **Hover Effects** | Manual bindings | Built-in states |
| **Animations** | Not really | Built-in transitions |
| **Components** | Copy-paste | Import .qml files |
| **Maintainability** | Low | High |

---

## 🔧 Development

### Running in Development

```bash
python3 src/main.py
```

### File Structure Guidelines

**Python (models/)**: Business logic only
- Handle data
- Call audio processing
- Expose data to QML via signals/slots

**QML (qml/)**: UI only
- Display data
- Handle user interaction
- Emit signals to Python

**Separation of concerns**: UI and logic are completely separate

---

## 📊 Audio Algorithms

### Pitch Detection (pYIN)
- Probabilistic YIN via autocorrelation
- Frequency range: 27.5-4186 Hz (full piano range)
- Sample rate: 22050 Hz
- Hop length: 512 samples

### Timing Analysis
- Onset detection via spectral flux
- Dynamic time warping (DTW) alignment
- Tolerance: 100-150ms
- Backtrack: enabled

### Scoring Formula
```
overall_score = (0.7 * pitch_score) + (0.3 * timing_score)

pitch_score = points based on cents deviation
timing_score = points based on millisecond error
```

---

## 🔌 Server Integration (Future)

Ready for Nathan's C++ key-value server:
- Network client in `src/network/client.py`
- Storage abstraction in `src/storage/local_storage.py`
- Easy migration: change backend, keep UI

---

## 📝 Data Storage

### Current (Local JSON)
```json
{
  "users": {
    "username": {
      "first_name": "...",
      "last_name": "...",
      "username": "..."
    }
  },
  "sessions": [
    {
      "session_id": "...",
      "username": "...",
      "timestamp": "...",
      "overall_score": 85.3,
      "pitch_score": 91.2,
      "timing_score": 73.1,
      "grade": "B+",
      "note": "..."
    }
  ]
}
```

### Future (Server-based)
```
Keys: user:{username}:profile
      user:{username}:sessions:{session_id}
```

---

## 🎯 Conversion Benefits

**Code Reduction**: 2158 lines → ~650 lines (70% reduction)

**Maintainability**: Separate UI from logic

**Styling**: CSS-like instead of inline Python

**Reusability**: Component-based architecture

**Performance**: Native Qt rendering

**Professional**: Industry-standard framework

---

## 👥 Team

- **Qays**: Audio analysis, client application, UI
- **Nathan**: C++ key-value server, networking

---

## 📚 Technologies

- **PyQt6**: Python bindings for Qt
- **QML**: Declarative UI language
- **librosa**: Audio analysis
- **NumPy**: Numerical computing
- **SciPy**: Scientific computing

---

## 🚧 Future Features

- Audio playback in results
- Progress charts (matplotlib integration)
- Leaderboards
- Streaks & achievements
- Multi-instrument support
- Real-time recording

---

## 📄 License

Educational project - Appalachian State University
