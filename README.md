# ⚡ Random Dev Quote

A double-sided productivity showcase consisting of a **Python Command Line Interface (CLI)** packagable for PyPI and a **Flutter Web/Mobile Frontend** designed with MVVM architecture. The application is powered by a curated database of 365 developer quotes, features scheduled notifications, custom category filters, and automatic deployment to GitHub Pages.

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.7+-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Google Fonts](https://img.shields.io/badge/UI/UX-Outfit_&_Inter-5E5CE6?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

🚀 **Live Web App Demo:** [https://JAIN2309.github.io/random_dev_quote/](https://JAIN2309.github.io/random_dev_quote/)

</div>

---

## 📑 Table of Contents
- [✨ Key Features](#-key-features)
- [📂 Project Architecture](#-project-architecture)
- [🛠 Python CLI Setup & Usage](#-python-cli-setup--usage)
- [💻 Flutter Web/Mobile Setup](#-flutter-webmobile-setup)
- [🔄 Automated Deployment](#-automated-deployment)
- [📄 License](#-license)

---

## ✨ Key Features

### 🐍 Python CLI Tool (PyPI Ready)
- **Stylized Border Output:** Prints beautiful box-wrapped quotes to the terminal using `colorama` ANSI escapes.
- **Robust Argument Parsing:** Options to filter by categories, display unique categories, output raw JSON, or get a quote by specific day (1-365).
- **Console-Safe Unicode:** Standard output stream automatically reconfigures to UTF-8 on Windows command lines to avoid encoding errors.

### 📱 Flutter Web/Mobile App (MVVM)
- **MVVM Architecture:** Strict separation between `Quote` data structures, `QuoteViewModel` state coordinators, and the presentation Views.
- **365-Day DB:** Built-in offline quotes JSON database containing developer wisdom, debugging tips, jokes, and motivation.
- **Daily 8:00 AM Notifications:** Schedule and receive local notifications. On Web platforms, gracefully logs scheduled times with beautiful custom alerts.
- **Linear-Inspired Theme Engine:** Pristine light and premium dark themes built with Outfit & Inter typography.
- **Interactive Quotes Browser:** Search field, fast category filters, randomized quotes generator, and one-click copy to clipboard.

---

## 📂 Project Architecture

```
random_dev_quote/
├── shared/
│   └── quotes.json             # 365 JSON database (Shared resource)
├── cli/
│   ├── src/
│   │   └── random_dev_quote/   # Python module files
│   │       ├── data/
│   │       │   └── quotes.json # Bundled DB
│   │       ├── cli.py          # Execution entrypoint & terminal styling
│   │       └── quotes_loader.py# File loader and logic helper
│   └── pyproject.toml          # PyPI configuration
├── frontend/
│   ├── assets/
│   │   └── quotes.json         # Copied Flutter app assets
│   ├── lib/
│   │   ├── models/             # Data Models
│   │   ├── services/           # Notifications helper
│   │   ├── theme/              # Custom Styles & Theme data
│   │   ├── viewmodels/         # ChangeNotifier State Controllers (MVVM)
│   │   ├── views/              # Home and Settings View screens
│   │   └── main.dart           # App entrypoint & routing
│   └── pubspec.yaml            # Flutter configuration
├── deploy.ps1                  # PowerShell automated deploy script
└── README.md                   # Project documentation
```

### MVVM Pattern Layout
```mermaid
graph LR
    subgraph View ["Views (UI)"]
        HV["HomeView"]
        SV["SettingsView"]
    end
    subgraph ViewModel ["ViewModel (State)"]
        VM["QuoteViewModel"]
    end
    subgraph Model ["Model (Data)"]
        M["Quote Model"]
        JSON["quotes.json"]
    end

    HV -->|User events| VM
    SV -->|Toggle settings| VM
    VM -->|Data binding / Notify| HV
    VM -->|Data binding / Notify| SV
    VM -->|Requests data| M
    M -->|Parses| JSON
```

---

## 🛠 Python CLI Setup & Usage

### 1. Installation
Install the tool locally using the package configuration file:
```bash
# Navigate to the CLI directory
cd cli

# Install in editable development mode
pip install -e .
```

### 2. Usage Examples

*   **Print a random dev quote:**
    ```bash
    devquote
    ```
*   **Get the quote for a specific day of the year (1-365):**
    ```bash
    devquote --day 256
    ```
*   **Filter quotes by category:**
    ```bash
    devquote --category Debugging
    ```
*   **List all categories:**
    ```bash
    devquote --categories
    ```
*   **Output in raw JSON format (useful for piping/scripting):**
    ```bash
    devquote --json
    ```

---

## 💻 Flutter Web/Mobile Setup

### 1. Install Dependencies
Run from the `frontend/` directory to resolve package constraints:
```bash
cd frontend
flutter pub get
```

### 2. Run Locally
Run the Flutter development server (can run as Web browser app, Android emulator, iOS simulator, or desktop client):
```bash
flutter run
```

---

## 🔄 Automated Deployment

We have included a PowerShell deployment script, `deploy.ps1`, which automates repository hosting and pages hosting setup.

Run the script from the project root:
```powershell
./deploy.ps1
```

The script performs the following actions:
1.  Initializes git in the project root if missing and commits changes.
2.  Creates the public repository `random_dev_quote` on your GitHub account (`JAIN2309`) using the Personal Access Token (PAT).
3.  Pushes all source files to the remote `main` branch.
4.  Builds the Flutter Web production package: `flutter build web --base-href=/random_dev_quote/`.
5.  Deploys the static web files directly to the `gh-pages` branch for immediate live serving at `https://JAIN2309.github.io/random_dev_quote/`.

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
