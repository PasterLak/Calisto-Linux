if status is-interactive
    set -g fish_greeting
    starship init fish | source
    alias ls 'lsd'
    alias ll 'lsd -l'
    alias la 'lsd -la'
    alias cat 'bat --style=plain --paging=never'
    if not set -q CALISTO_FETCHED
        set -gx CALISTO_FETCHED 1
        fastfetch
    end
end
