# 🌀 CrossOver Free Trial Renewal Script

A simple Bash script to **automatically renew the 14-day free trial** of CrossOver on macOS (Apple Silicon compatible).

---

## ✨ Features

- 🔄 **Resets CrossOver’s trial period** in one command  
- 💾 **Backs up your preferences** before any change  
- 🖥️ **Works on Apple Silicon & Intel Macs**  
- 🕒 **Shows remaining trial days**  
- 🚀 **Optionally relaunches CrossOver automatically**  

---

## ⚡️ Usage

```sh
./renew-crossover-trial.sh            # Renew the trial and relaunch CrossOver
./renew-crossover-trial.sh --status   # Show current trial status
./renew-crossover-trial.sh --no-relaunch  # Renew trial without relaunching the app
```

> **Tip:** Make sure CrossOver is closed before running the script for best results.

---

## 🛠️ How does it work?

- CrossOver stores the trial start date in `~/Library/Preferences/com.codeweavers.CrossOver.plist` under the key `FirstRunDate`.
- This script **backs up** the plist, **removes** the key, and (optionally) **relaunches** CrossOver.
- On next launch, CrossOver thinks it’s a fresh install and gives you a new 14-day trial.

---

## 📦 Requirements

- macOS (tested on Apple Silicon, should work on Intel)
- CrossOver installed in `/Applications` or `~/Applications`
- Bash shell

---

## ⚠️ Disclaimer

This script is for **educational purposes only**.  
If you find CrossOver useful, please consider [buying a license](https://www.codeweavers.com/crossover) to support the developers.

---

## 📝 License

MIT License —  
Copyright (c) 2026 augustinktzz (alias de4dot)

---

> Made with ❤️ for the macOS community.
