alias cat=bat

alias ".."="cd .."
alias lz="$XDG_CONFIG_HOME/lazygit/lazygit-router.sh"
alias nv=nvim
alias pn=pnpm
alias px=pnpx
alias pt="pnpm turbo"
alias pi="pnpm dlx @antfu/nip"
alias taze="pnpm dlx taze -r --include-locked"
alias l='eza -l'
alias tree='eza -T'
alias nvide="neovide --frame=transparent --title-hidden"
alias yz=yazi
alias avante='nvim -c "lua vim.defer_fn(function()require(\"avante.api\").zen_mode()end, 100)"'
alias gron='fastgron'
alias ungon='fastgron -u'

# gcal with monday as first columns
alias cal='gcal --starting-day=1 "$@"' 
alias timestamp='$ZDOTDIR/bin/ms-timestamp-to-readable.sh'

# Zsh has a built in log command that may take precedence when simply calling `log`
alias apple-log='/usr/bin/log'

alias jb='jj bookmark create'

# https://gist.github.com/akatrevorjay/9fc061e8371529c4007689a696d33c62
git-commits() {
	local g=(
		git log
		--graph
		--format='%C(auto)%h%d %s %C(white)%C(bold)%cr'
		--color=always
		"$@"
	)

	local fzf=(
		fzf
		--ansi
		--reverse
		--tiebreak=index
		--no-sort
		--bind=ctrl-s:toggle-sort
		--preview 'f() { set -- $(echo -- "$@" | grep -o "[a-f0-9]\{7\}"); [ $# -eq 0 ] || git show --color=always $1; }; f {}'
	)
	$g | $fzf
}

# Wrapper-specific skills are vendored under $XDG_CONFIG_HOME/<wrapper>/claude-plugin and loaded as
# session-scoped plugins only when that wrapper's env vars are present, so agents
# in other wrappers never see them.
claude() {
	local -a plugins
	[[ -n $ORCA_WORKSPACE_ID ]] && plugins+=(--plugin-dir "$XDG_CONFIG_HOME/orca/claude-plugin")
	[[ -n $REX_SESSION ]] && plugins+=(--plugin-dir "$XDG_CONFIG_HOME/rex/claude-plugin")
	command claude "${plugins[@]}" "$@"
}
alias opus="claude --model opus"
alias fable="claude --model fable"

# cmux replaces claude() with its own from a one-shot precmd hook that runs after this file
# loads, so redefine it from a later one. No fallback: if cmux renames its function, fail loudly.
if [[ -n $CMUX_WORKSPACE_ID ]]; then
	_claude_cmux_plugin() {
		add-zsh-hook -d precmd _claude_cmux_plugin
		claude() { _cmux_claude_wrapper_command --plugin-dir "$XDG_CONFIG_HOME/cmux/claude-plugin" "$@"; }
	}
	autoload -Uz add-zsh-hook
	add-zsh-hook precmd _claude_cmux_plugin
fi
