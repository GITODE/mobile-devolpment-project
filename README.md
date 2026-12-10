# Trade
Flutter starter for the MIU Mobile Development course. Course deadline is December 25, 2026.

## First setup
From the extracted `trade` directory on a machine with Flutter and Android Studio:

```powershell
flutter doctor
flutter create --platforms=android --project-name trade .
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

Run the platform-generation step once, then commit the generated Android project. Teammates who clone the resulting repo start at `flutter pub get`. The Flutter tool may create default project files. Review `git diff` and keep this starter's `lib/main.dart`, `test/widget_test.dart`, and README.

## Team workflow
1. Open your Jira issue and move it to In Progress.
2. Create a branch from updated main, for example `feature/KAN-13-listings`.
3. Make and test the change. Include the issue ID in the commit and PR title.
4. Open a PR into main and add its link to Jira. After review, merge, verify, and mark Done.

Project setup is KAN-5. The starter has navigation placeholders. Supabase, sign-in, listing data, matching and proposals are implementation work in Jira. Keep database service-role credentials out of Flutter and Git.

## Publish the first commit
Create an empty private GitHub repository named `trade` under your team account. Run these from the project folder and replace the example URL with the actual repository URL:

```powershell
git init -b main
git add .
git commit -m "KAN-5 Start Trade Flutter app"
git remote add origin https://github.com/YOUR-TEAM/trade.git
git push -u origin main
```

Then add the three developers as collaborators. If `flutter create` initialized Git, use `git branch -M main` instead of the first command.
