source (status dirname)/_resources/mock.fish

mock commandline \* ""

# Instead of opening fzf, simulate hitting the raw mode key twice: first to toggle on, then to toggle off.
# After each hit, append the resulting prompt to $prompts.
function fzf
    set -g prompts

    # extract the command that the key executes to output the new prompt
    set bind_regex '^--bind=ctrl-alt-a:toggle-raw\+transform-prompt\((.*)\)$'
    set prompt_cmd (string match -rg -- $bind_regex $argv)

    # like fzf, export the current prompt to the command
    set -lx FZF_PROMPT (string match -rg -- '^--prompt=(.*)' $argv)
    set -g original_prompt $FZF_PROMPT

    # like fzf, export FZF_RAW only while raw mode is on; 0 means that the highlighted item doesn't match the query
    set -lx FZF_RAW 0
    set FZF_PROMPT (eval $prompt_cmd)
    set -a prompts $FZF_PROMPT

    set -e FZF_RAW
    set -a prompts (eval $prompt_cmd)
end

for search in _fzf_search_git_log _fzf_search_history
    $search
    @test "$search: toggling raw mode on is reflected in the prompt" "$prompts[1]" = "[raw] $original_prompt"
    @test "$search: toggling raw mode off restores the prompt" "$prompts[2]" = "$original_prompt"
end
