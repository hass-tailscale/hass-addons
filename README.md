# Home Assistant Apps: @tsujamin's repository

This repository contains additional apps (formerly known as add-ons) for your Home Assistant.
These apps are primarily used only by the author; as such, your individual mileage may vary.

## Installation

### Quick Installation

[![Open your Home Assistant instance and show the add app repository dialog with a specific repository URL pre-filled.][supervisor-badge]](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fhass-tailscale%2Fhass-addons)

---

### Manual Installation

1. In Home Assistant, go to **Settings** > **Apps** > **Install app**.
2. Open the three-dot menu in the top right corner and select **Repositories**.
3. Select **Add**, enter `https://github.com/hass-tailscale/hass-addons`, and select **Add** again.

See the [Tailscale app documentation](https://github.com/hass-tailscale/hass-addons/blob/main/tailscale/DOCS.md) for how to install and set it up.

## Repository Apps

- **[Tailscale](https://github.com/hass-tailscale/hass-addons/blob/main/tailscale/README.md)**: A Tailscale app for Home Assistant, allowing you to connect your Home Assistant instance to your Tailscale network.

### Which Tailscale app should I use?

There is also a [community Tailscale app](https://github.com/hassio-addons/app-tailscale). Both connect Home Assistant to your Tailscale network.

Choose this app if you want:

- **Auth key sign-in**: set it up from the Configuration tab, with no browser login.
- **Fewer permissions**: the only Home Assistant folder it can access is `/ssl`, not your configuration, backups, or media.
- **No host network changes by default**: it doesn't add a network interface or change routes and firewall rules unless you turn off `userspace_networking`.
- **Tailscale SSH and certificate files**: get a shell in the app, or save HTTPS certificates to `/ssl` for other services.

Choose the community app if you want:

- **Serve or Funnel**: share Home Assistant over HTTPS on your Tailscale network or the public internet.
- **Taildrop or Taildrive**: send or share files over Tailscale.
- **Outbound connections by default**: Home Assistant can reach other Tailscale devices without changing a setting. In this app, set `userspace_networking` to `false` for that.

## Updates

A scheduled GitHub Actions workflow checks for new stable Tailscale releases and commits a version bump when one is published. Home Assistant then offers the update, and the app is built on your device when you install it.

[supervisor-badge]: https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg
