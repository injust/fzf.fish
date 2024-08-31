# fzf can't see unexported variables, so the wrapper should treat them as if they were not set
set -e FZF_DEFAULT_OPTS
set -e FZF_DEFAULT_OPTS_FILE
set -gu FZF_DEFAULT_OPTS --no-mouse
function fzf
    env | string match "FZF_DEFAULT_OPTS=*"
end

set actual (_fzf_wrapper)
@test "sets defaults if FZF_DEFAULT_OPTS isn't exported" (string match -q -- "*--cycle*" "$actual") $status -eq 0
@test "doesn't clobber unexported FZF_DEFAULT_OPTS" "$FZF_DEFAULT_OPTS" = --no-mouse
@test "doesn't export unexported FZF_DEFAULT_OPTS" (set -qx FZF_DEFAULT_OPTS) $status -eq 1
