function _set_java_ubuntu
    set -l jvms (update-java-alternatives --list | awk '{print $1}')
    if not set -q jvms[1]
        echo "No JDKs registered with update-java-alternatives." >&2
        return 1
    end

    set -l selected (printf '%s\n' $jvms | fzf)
    set -q selected[1]; or return 1

    sudo update-java-alternatives --set "$selected"
end

function _set_java_arch
    set -l jvms (archlinux-java status | awk '/^[[:space:]]/ {print $1}')
    if not set -q jvms[1]
        echo "No Java environments found by archlinux-java." >&2
        return 1
    end

    set -l selected (printf '%s\n' $jvms | fzf)
    set -q selected[1]; or return 1

    sudo archlinux-java set "$selected"
end

function set-java -d "Set the active Java on Ubuntu or Arch Linux"
    if not test -r /etc/os-release
        echo "Cannot read /etc/os-release to detect the distribution." >&2
        return 1
    end

    if string match -qr '^ID="?ubuntu"?$' < /etc/os-release
        _set_java_ubuntu; or return $status
    else if string match -qr '^ID="?arch"?$' < /etc/os-release
        _set_java_arch; or return $status
    else
        echo "set-java supports Ubuntu and Arch Linux." >&2
        return 1
    end

    java -version
end
