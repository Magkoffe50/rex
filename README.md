# Rex config

Config for the [Rex](https://www.superlogical.com/rex/) terminal (macOS).

| File | What it is |
| --- | --- |
| `init.lua` | Loaded by the Rex server: key bindings (pane resize `ctrl+cmd+arrows` by 2%, balance `ctrl+cmd+=`, vim-style pane focus `shift+cmd+h/j/k/l`, `cmd+k` clears the terminal, session switcher moved to `ctrl+cmd+k`), modes, custom actions (`git_diff`: lazygit in a new tab, `ctrl+cmd+g`; `scroll_lines`: vim-like `ctrl+e`/`ctrl+y` line scroll, repeats while held, in every primary-screen program incl. shell and omp; full-screen apps keep the keys), hosts, resume rules. Extra bindings are listed commented out. |
| `apply-settings.sh` | Sets app settings that `init.lua` can't (font, size, themes, color scheme, cursor, option key, copy-on-select, Developer Mode + the experimental quick switcher that `cmd+p` Go to Anything needs) via `rex -C <client> do client.setting.*`. Edit the `SETTINGS` list to add more. |

## Apply

```sh
rex config check && rex config reload   # init.lua (no auto-reload)
./apply-settings.sh                     # app settings; REX_CLIENT=<label|id> to pick a client
```

`apply-settings.sh` needs a running Rex.app and `jq` (unless `REX_CLIENT` is set).

Window transparency and background blur are GUI-only (Settings > Interface);
they can't be set from `init.lua` or the CLI.
