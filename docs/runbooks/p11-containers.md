# Runbook: P11 Web Container (Podman + systemd)

The trial web service is an Apache container named `web`, run by Podman and managed by systemd as `web.service`. It serves port `8080`.

Run every command as the user who owns the service (`hemayet`), **without sudo**. The container is rootless, so `sudo podman ps` will not show it.

- Definition: `~/.config/containers/systemd/web.container` (source: `containers/web.container`)
- Image: `registry.access.redhat.com/ubi9/httpd-24:1`
- Content: `~/web-content`, mounted read-only at `/var/www/html`

## Check health

    systemctl --user status web.service --no-pager
    podman ps
    curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/

Expected: `active (running)` and `200`.

## Read logs

    journalctl --user -u web.service -n 50 --no-pager
    journalctl --user -u web.service -f
    podman logs --tail 50 web

## Start, stop, restart

    systemctl --user start web.service
    systemctl --user stop web.service
    systemctl --user restart web.service

Do not run `systemctl --user enable web.service`. The `[Install]` section of the Quadlet file enables it, and linger (`loginctl show-user $USER -p Linger` shows `Linger=yes`) starts it at boot.

## Update the image

    IMG=registry.access.redhat.com/ubi9/httpd-24:1
    OLD=$(podman inspect web --format '{{.Image}}')
    podman tag "$OLD" localhost/web-rollback:previous
    podman pull "$IMG"
    systemctl --user restart web.service
    curl -s -o /dev/null -w "%{http_code}\n" http://localhost:8080/

To roll back, point the tag at the saved image and restart:

    podman tag localhost/web-rollback:previous "$IMG"
    systemctl --user restart web.service

## Change the Quadlet file

Edit `containers/web.container` through a pull request, then:

    cp containers/web.container ~/.config/containers/systemd/
    systemctl --user daemon-reload
    systemctl --user restart web.service

## Common problems

- `Unit web.service not found`: check the file location, then run `/usr/libexec/podman/quadlet -dryrun -user`.
- HTTP `403`: `~/web-content/index.html` is missing or unreadable.
- Port in use: find the owner with `ss -ltnp | grep 8080`.
- Not running after reboot: run `sudo loginctl enable-linger $USER`.
