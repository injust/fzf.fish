source (status dirname)/_resources/mock.fish

mock commandline \* ""

# instead of opening fzf, record the binding it would use for the toggle key, which is the last one passed to it
function fzf
    set -g binding (string match -- "--bind=ctrl-a:*" $argv)[-1]
end

set fzf_directory_opts --bind=ctrl-a:select-all
_fzf_search_directory
@test "fzf_directory_opts can override the toggle key" "$binding" = --bind=ctrl-a:select-all
