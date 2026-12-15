# Reproducing an iOS bug

- Take the reporter's exact iOS version and build channel, and reproduce on that major version.
- Run the regression test on the oldest supported runtime as well as the newest: a bug can pass on the newest simulator and fail on an older one (a persistence predicate the newest runtime accepts and the older one rejects ships as an empty screen).
- For a bug reported from a pre-release device build, confirm on the device with its console log before calling it unreproducible.
