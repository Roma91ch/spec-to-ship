# iOS project example

Copy these keys into `.agents/project.md` and replace the values.

```
build:            xcodebuild -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,name=<device>,OS=latest' build
test command:     xcodebuild test -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,name=<device>,OS=latest'
format:           swiftformat <changed files>
minimum runtime:  <oldest supported iOS version>; also run the tests and the affected screen on a simulator of that runtime
```

Local Swift packages need their own test run: `xcodebuild` skips test targets of a local package reference, so a project with packages wraps the app plan and every package suite in one script and names that as its test command.
