current_directory = File.dirname(File.expand_path(__FILE__))

dot_files = %w{ackrc gitconfig gitignore irbrc gemrc
               git-worktree.zsh zshrc tool-versions}

dot_files.each do |dot|
  `ln -nfs #{current_directory}/#{dot} ~/.#{dot}`
end

`mkdir -p ~/.config/nvim/lua`

# Linked file by file, not directory by directory: `ln -nfs` given an existing
# real directory writes the link inside it instead of replacing it.
%w{init.vim lua/lsp-config.lua RUBY_LSP_KEYBINDINGS.md}.each do |f|
  `ln -nfs #{current_directory}/nvim/#{f} ~/.config/nvim/#{f}`
end

# Only the statusline, hooks and CLAUDE.md (below) are linked: Claude Code
# rewrites settings.json itself, so that stays a per-machine copy of
# claude/settings.json.example.
`mkdir -p ~/.claude/hooks`
`ln -nfs #{current_directory}/claude/statusline.sh ~/.claude/statusline.sh`
`ln -nfs #{current_directory}/claude/hooks/comment_checker.rb ~/.claude/hooks/comment_checker.rb`

# One set of agent instructions, read by Claude Code, Codex and Antigravity.
%w{~/.claude/CLAUDE.md ~/.codex/AGENTS.md ~/.gemini/GEMINI.md}.each do |target|
  `mkdir -p #{File.dirname(target)}`
  `ln -nfs #{current_directory}/agents/AGENTS.md #{target}`
end
