set -g fish_greeting
function fish_prompt
    echo -n -s (whoami) "@" (prompt_hostname) " " (prompt_pwd) " > "
end
