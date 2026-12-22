# Changelog

Releases of ensconce. The newest is on top; kiwi.manifest's VERSION, the
version in ensconce.sh and the app's `__version__` are the same as its
heading (tests/check-version.sh).

## 2.7.2 — 2026-12-22

- **Pictures** in Kiwi Apps, on the app's page. Those in the documentation are
  new, in dark mode.

## 2.7.1 — 2026-12-22

The same as 2.7.0, which has no page on GitHub: `pyproject.toml` still named
the version before it, and the release check refused it.
`tests/check-version.sh` compares that file as well now.

## 2.7.0 — 2026-12-22

**A restore says what happened, and a failed SSH step loses nothing.**

- **SSH:** when `~/.ssh/config` could not be moved or linked (a full or
  read-only disk), the step went on and left a dangling link. The config now
  stays what it was, and the step fails.
- **A step that failed is not "done".** The run goes on with the steps after
  it, names the failed ones at the end and ends with an error; `--status` and
  the app show them, and the next run tries them again. Before, they were
  marked as done, and the app said "Restored 5 parts". A run that stops for a
  reboot ends with exit code 3.
- `--dry-run` and `--only` no longer use up the note that setup goes on after
  a reboot, and a dry run writes none.
- **Export This Computer First** exports the parts that are about to change,
  whatever the last export had chosen.
- **An export that is still being synced** is recognised: every export lists
  its files with their sizes, and Restore stays off until all are there.
- **Use as Setup Config** keeps the old config until the new one is in place,
  and backs up a config without a `settings.sh` too.
- **kiwi apps** come back as they were: pinned to the same version, only the
  part (user or system) that was installed, and kiwi-updater in timer mode if
  it was. An app from no catalog is named with its address, not installed. An
  export in which kiwi did not answer fails instead of saying "no apps".
- The Restore dialog says **Components** and **Preview**.
- Releases are signed. kiwi checks every later release against the same key.

## 2.6.1 — 2026-11-20

- **The update to 2.6.0 failed while installing the app:** `install.sh`
  copied the app into `~/.local/share/ensconce/python/` before creating that
  folder. kiwi kept the old version and retries the update. The command
  itself was already updated and works.
- **`tests/install.sh`** installs, updates (also over a failed update) and
  uninstalls into a throwaway home, with and without the app. CI runs it.

## 2.6.0 — 2026-11-20

- **Ensconce, the app.** `ensconce-gui` is a GTK 4 window for exporting and
  restoring setups. It lists the exports in one folder, grouped by the
  computer that made them, and shows what is in each. Restore applies the
  parts you pick, and can export this computer first. Put the folder in
  Nextcloud, and every computer sees the others' exports. Built on the
  kiwi-template kit 0.1.3: header, menu, About, Preferences, icon chooser,
  window size and the job strip with the filling kiwi are the same as in
  the other Kiwi apps.
- **The app never runs a file from an export.** Of `settings.sh` it takes
  only the settings ensconce knows, as text, and writes them anew. "Use as
  Setup Config" does the same, after copying your current config to
  `~/.local/state/ensconce/`.
- **Fonts.** The new `fonts` part exports your own fonts from
  `~/.local/share/fonts` and `~/.fonts`, and the `fonts` step installs the
  missing ones. Fonts are only exported when asked for (`--parts fonts`, or
  the switch in the app): they can be hundreds of MB.
- **Font settings left over from before GNOME 48.** A setting that names
  Cantarell or Source Code Pro wins over GNOME's new Adwaita fonts on an
  updated Bluefin. The `fonts` step, and the `dconf` step after it applies
  your settings, offer to reset such settings; `--export` writes them as
  comments, so they no longer spread to new computers. The app has **Reset
  Old Font Settings…** in its menu.
- **`--export --parts dconf,flatpaks,…`** exports only those parts.
  `settings.sh` is always written. Every export now also gets
  `ensconce-export.info`: the computer, the date, the version, the image and
  the parts.
- **`--yes`** asks nothing: each question takes its default answer.
- **`--only` leaves the other steps' progress alone.** It used to mark every
  step it left out as done, and the next full run then skipped them.
  A run with `--only` also no longer offers to clear the progress at the end.
- **`--dry-run` no longer marks steps as done.** A real run after it ran
  them as if they had been applied already.
- **`--status` with no step done yet** printed an arithmetic error instead
  of "Progress: 0/15".
- **`--init` into a folder that exists but holds no config** copied the
  examples into a `config.example/` folder inside it. It now fills the
  folder itself, and asks before overwriting only when there is a
  `settings.sh`.
- **Each step starts with a `==> Step 2/5: name` line**, which the app counts.
- **No colour codes without a terminal** (or with `NO_COLOR` set).
- **sudo without a terminal asks through `SUDO_ASKPASS`** when it is set.
  The app sets it to its password dialog, `ensconce-askpass`.
- **The re-run under `systemd-inhibit` goes through bash**, so a checkout
  whose files lost their exec bit still starts. Where logind can't be
  reached (a container), ensconce runs without the sleep block instead of
  stopping.
