# iOS project example

Copy these keys into `.agents/project.md` and replace the values.

```
build:            xcodebuild -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,name=<device>,OS=latest' -derivedDataPath ~/DerivedData-workers/<workspace-name> build
test command:     xcodebuild test -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,name=<device>,OS=latest' -derivedDataPath ~/DerivedData-workers/<workspace-name>
format:           swiftformat <changed files>
minimum runtime:  <oldest supported iOS version>; also run the tests and the affected screen on a simulator of that runtime
worker cleanup:   rm -rf ~/DerivedData-workers/<workspace-name>; then shut down and delete only the simulators this worker created (xcrun simctl shutdown|delete <name or udid>)
```

Local Swift packages need their own test run: `xcodebuild` skips test targets of a local package reference, so a project with packages wraps the app plan and every package suite in one script and names that as its test command.

## Worker build output

`<workspace-name>` is `basename "$PWD"` of the task worktree. Every build or test a worker runs passes `-derivedDataPath ~/DerivedData-workers/<workspace-name>`: Xcode names its default folder after the project path, so each worktree would otherwise leave its own multi-gigabyte folder that is never reused. The path is outside the repo, so nothing is ignored or committed. Never write to `~/Library/Developer/Xcode/DerivedData`. A throwaway checkout outside a workspace (for example under `/tmp`) uses its own `-derivedDataPath` and removes it when done.

Worker cleanup, run by `finish-task`: remove `~/DerivedData-workers/<workspace-name>`, then shut down and delete only the simulators this worker created, never another simulator.

`scripts/prune-derived-data` (installed at `.agents/packs/ios/scripts/`) is the weekly safety net for crashed workers: it removes entries of `~/DerivedData-workers` not modified for 7 days (`--days N`, `--dry-run` to preview). A launchd plist ships next to it; the install steps are in the script header, and `install.sh` never loads the job.
