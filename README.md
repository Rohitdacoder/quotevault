# QuoteVault 📖✨

QuoteVault is a minimal and user-friendly quote discovery application built using Flutter and Supabase.  
The app focuses on content-first design, stability, and clean user experience.

---

## 🚀 Features Implemented

### Authentication
- Email & password sign up and login
- Session persistence
- Logout functionality
- Password reset via email

### Quotes
- Browse curated quotes
- Category-based filtering
- Search across quote text, author, and category
- Quote of the Day (changes daily)

### Favorites
- Add/remove quotes to favorites
- Favorites persist across sessions
- Dedicated favorites screen

### Sharing
- Share quotes as text using system share sheet

### UI & UX
- Dark theme, minimal design
- Clean typography and spacing
- Responsive layout

---

## 🛠 Tech Stack
- Flutter
- Supabase (Auth + Database)
- Dart

---

## 🗄 Database Schema
- `quotes`
- `user_favorites`

---

## 🤖 AI Usage
AI tools were used responsibly to:
- Design application architecture
- Debug Supabase RLS policies
- Resolve Flutter UI and plugin issues
- Improve code quality and UX decisions

---

## 🚧 Future Improvements
- Image-based quote sharing
- Push notifications for daily quotes
- Quote collections
- Theme customization
- Home screen widget

---

## ▶️ Setup Instructions
1. Clone the repository
2. Create a Supabase project
3. Add Supabase credentials
4. Run:
```bash
flutter pub get
flutter run
