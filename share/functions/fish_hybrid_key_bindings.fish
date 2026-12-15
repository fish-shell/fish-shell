function fish_hybrid_key_bindings --description "Vi-style bindings that inherit emacs-style bindings in all modes"
    bind --erase --all --preset # clear earlier bindings, if any

    if test "$fish_key_bindings" != fish_hybrid_key_bindings
        # Allow the user to set the variable universally
        set -q fish_key_bindings
        or set -g fish_key_bindings
        set -l has_reload_handler
        if functions -q __fish_reload_key_bindings
            set has_reload_handler 1
        end
        # This triggers the handler, which calls us again and ensures the user_key_bindings
        # are executed.
        set fish_key_bindings fish_hybrid_key_bindings
        if set -q has_reload_handler
            return
        end
        set -g __fish_active_key_bindings fish_hybrid_key_bindings
    end

    for mode in default insert visual
        fish_default_key_bindings -M $mode
    end
    fish_vi_key_bindings --no-erase

    if not functions -q __fish_reload_key_bindings
        and functions --query fish_user_key_bindings
        fish_user_key_bindings
    end
end
