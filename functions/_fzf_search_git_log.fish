function _fzf_search_git_log --description="Search the output of git log and preview commits. Replace the current token with the selected commit hash."
    if not git rev-parse --git-dir >/dev/null 2>&1
        __fish_echo echo '_fzf_search_git_log: Not in a git repository.' >&2
    else
        if not set -q fzf_git_log_format
            # %h gives you the abbreviated commit hash, which is useful for saving screen space, but we might expand it later below
            set -f fzf_git_log_format '%C(auto)%h %C(blue)%<(16)%ah %C(auto)%d %s  %C(dim)[%an]%C(reset)'
        end

        set -f preview_cmd 'git show --color=always --stat --patch {1}'
        if set -q fzf_diff_highlighter
            set preview_cmd "$preview_cmd | $fzf_diff_highlighter"
        end

        set -f selected_log_lines (
            git log --no-show-signature --color=always --format=format:$fzf_git_log_format --date=short |
            _fzf_wrapper --ansi \
                --multi \
                --scheme=history \
                --prompt="[Git Log] ❯" \
                --preview=$preview_cmd \
                --query=(commandline --current-token) \
                $fzf_git_log_opts
        )
        if test $status -eq 0
            set -f commit_hashes
            for line in $selected_log_lines
                set -f commit_hash (string split --fields=1 " " $line)
                # Expand abbreviated commit hash unless Git's `log.abbrevCommit` is true
                git config get --type=bool log.abbrevCommit | string match -q --entire true
                or set commit_hash (git rev-parse $commit_hash)
                set -a commit_hashes $commit_hash
            end
            commandline --current-token --replace (string join ' ' $commit_hashes)
        end

        commandline -f repaint
    end
end
