-- Rex config, migrated from tmux, Herdr, Ghostty and kitty.

-- tmux (~/.config/tmux/tmux.conf), prefix ctrl+b
rex.bind("ctrl+b>shift+\\", "pane.split", { direction = "right" }) -- tmux.conf:37
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })         -- tmux.conf:38
rex.bind("ctrl+b>c", "client.tab.new")                             -- tmux.conf:39
rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })         -- tmux.conf:42
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })         -- tmux.conf:43
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })           -- tmux.conf:44
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })        -- tmux.conf:45
rex.bind("ctrl+b>shift+c", "client.tab.new")                       -- tmux.conf:49
rex.bind("ctrl+b>r", "client.config.reload")                       -- tmux.conf:68
-- Press the prefix twice to send ctrl+b to the program in the pane.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

