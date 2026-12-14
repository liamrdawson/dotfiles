-- Rex config, migrated from Herdr and Ghostty.

-- Herdr (~/.config/herdr/config.toml), prefix ctrl+s
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+s>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+s>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+s>c", "client.tab.new")
-- Pass the prefix through to programs that use ctrl+s themselves.
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

